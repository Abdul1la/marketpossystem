# Online Sync — Technical Plan

> Status: **Draft v1 · Phase 2 implemented** · Last updated: 2026-06-23
>
> **Implementation log**
> - **P3 (client) — COMPLETE; only the server remains.** App wiring done:
>   `SyncService` is constructed/started/disposed in `AppController`, flushes on write via
>   `LocalDatabase.onOutboxChanged` → `kick()`, surfaces a live status chip
>   ([sync_status_chip.dart](../lib/features/shared/presentation/widgets/sync_status_chip.dart))
>   in the shell top bar, and exposes a pairing dialog + Connect/Disconnect tile in Settings
>   ([cloud_sync_section.dart](../lib/features/settings/presentation/cloud_sync_section.dart)).
>   Verified end-to-end against a **real local HTTP server** via
>   [tool/sync_smoke.dart](../tool/sync_smoke.dart) (`dart run`, passes) and a standalone
>   manual server [tool/mock_sync_server.dart](../tool/mock_sync_server.dart). Full suite: 19
>   tests pass. **The client is feature-complete and just waits for the real server.**
> - **P3 (client push engine) — done.** `SyncApiClient`
>   transport ([sync_api_client.dart](../lib/features/shared/services/sync_api_client.dart))
>   with `/auth/pair` + `/sync/push` and typed exceptions; `SyncService.flush()` drains the
>   outbox in ordered batches → advances the cursor → prunes, with exponential-backoff retry,
>   401→unpair, and offline no-op; `pair()` + first-pair backfill (`seedOutboxBackfill`);
>   `server_base_url` added to `SyncState`. Verified by
>   [sync_engine_test.dart](../test/sync_engine_test.dart) (7 tests, fake server via MockClient).
>   **Remaining for P3:** the actual Next.js `/sync/push` endpoint (needs P1), plus wiring
>   `SyncService` into the app — pairing screen in Settings + status chip + `kick()` on write.
> - **P2 (client sync metadata) — done.** SQLite migrated to v4 with `SyncOutbox` +
>   `SyncState` ([local_database.dart](../lib/features/shared/data/local_database.dart));
>   every mutator enqueues its event atomically; `MockStore` stock writes are now targeted
>   (one event per affected product); `SyncService` skeleton added
>   ([sync_service.dart](../lib/features/shared/services/sync_service.dart)) with the HTTP
>   push left as a Phase-3 TODO; verified by [sync_outbox_test.dart](../test/sync_outbox_test.dart)
>   (7 tests). `SyncService` is **not yet wired into the running app** — that happens in P3
>   with the status chip (avoids a pending-timer hang in widget tests).
> Scope: Turn the offline-only `market_pos_system` POS into an offline-first POS that
> syncs to a server, plus an online read-only owner dashboard.

---

## 1. Architecture decisions (locked)

| Decision | Choice | Consequence |
|---|---|---|
| Devices per market | **One till per market** | No multi-device conflict resolution. Sync = one-way replication (till → server). |
| Sync direction (v1) | **Push only** (till → server) | Server is a mirror + dashboard read source. Pull is deferred to "restore" (phase 5). |
| Write timing | **Local-first always** | A sale writes to SQLite instantly; the network is never in the sale's critical path, online or offline. |
| ID strategy | **Keep existing integer PKs** | Server stores `(market_id, client_id)`; uniqueness is per-market, so no UUID migration. |
| Server stack | **Next.js + TypeScript, Prisma, MySQL** | One app = sync API + dashboard. Runs on Spaceship (Node.js supported). |
| Dashboard | **Online-only, read-only** | No offline/caching on the web. Standard SSR app reading MySQL. |
| Change tracking | **Outbox / change-log table** | Captures inserts, updates, AND hard deletes; replayable and ordered. Fits the existing chokepoint. |

### Why an outbox instead of dirty-flags

The current code does **hard deletes** for categories, suppliers, users, alerts, and (when unreferenced) products. A row-level `is_dirty` flag can't represent a deleted row — the row is gone. An **append-only outbox** records each mutation as an event (`UPSERT` or `DELETE`) the moment it happens, so deletes propagate naturally and events replay in order. It also maps 1:1 onto the existing `LocalDatabase` methods.

---

## 2. Data model: sync units

Mutations are tracked at the **aggregate root** level. Headers with line items are one atomic document (matching how `upsertSale` / `upsertPurchase` already delete+reinsert their items in a transaction).

| Outbox `entity` | Local tables covered | Shape | Mutability |
|---|---|---|---|
| `category` | Categories | flat | mutable |
| `product` | Products | flat | mutable (stock changes often) |
| `user` | Users | flat | mutable |
| `supplier` | Suppliers | flat | mutable |
| `settings` | Settings (id=1) | flat (singleton) | mutable |
| `alert` | Alerts | flat | mutable |
| `sale` | Sales + SaleItems | document (header+items) | append-only* |
| `sale_return` | SaleReturns + SaleReturnItems | document | append-only |
| `purchase` | Purchases + PurchaseItems | document | mutable (status can flip to CANCELED) |

\* Sales are effectively append-only except a `VOIDED` status flip — still just an UPSERT of the same document.

**Out of scope for v1:** `image_path` points to a local file on the till; product images are not uploaded to the server in v1 (dashboard shows a placeholder). Image upload is a later add-on.

**Note on `Sales.total_final`:** `upsertSale` does not currently write `total_final` (defaults to 0). The server/dashboard will **derive** gross/net from `SaleItems` minus `SaleReturnItems`, not trust `total_final`.

---

## 3. Client (Flutter) changes

### 3.1 New local table — `SyncOutbox` (SQLite, schema v3 → v4)

```sql
CREATE TABLE IF NOT EXISTS SyncOutbox (
  seq          INTEGER PRIMARY KEY AUTOINCREMENT, -- monotonic ordering key
  entity       TEXT    NOT NULL,                  -- 'product' | 'sale' | ...
  op           TEXT    NOT NULL,                  -- 'UPSERT' | 'DELETE'
  client_id    INTEGER NOT NULL,                  -- local PK of the aggregate root
  payload      TEXT,                              -- JSON snapshot (null for DELETE)
  occurred_at  TEXT    NOT NULL DEFAULT (datetime('now')),
  synced       INTEGER NOT NULL DEFAULT 0         -- 0 = pending, 1 = acked by server
);
CREATE INDEX IF NOT EXISTS idx_outbox_pending ON SyncOutbox(synced, seq);
```

A second tiny table holds device identity / sync state:

```sql
CREATE TABLE IF NOT EXISTS SyncState (
  id              INTEGER PRIMARY KEY CHECK (id = 1),
  market_id       INTEGER,        -- assigned by server at pairing
  device_id       TEXT,           -- assigned by server at pairing (uuid)
  device_token    TEXT,           -- bearer token for the sync API (stored encrypted; see §6)
  last_acked_seq  INTEGER NOT NULL DEFAULT 0,
  last_sync_at    TEXT
);
```

### 3.2 Migration (`onUpgrade` v4)

Add to `LocalDatabase`:
- `version: 4` and an `onUpgrade` branch `if (oldVersion < 4) { _createSyncTables(db); }`.
- `_createSyncTables` creates the two tables above. (Pure additive migration — no existing tables touched. Safe.)

### 3.3 Outbox writes at the chokepoint

Every `LocalDatabase` mutator gains an outbox append **inside the same transaction** as the row write, so a row and its event commit atomically. Concretely:

| Method | Outbox event |
|---|---|
| `upsertCategory` | `UPSERT category` (payload = the row map already built) |
| `upsertProduct` / `replaceProducts` | `UPSERT product` per product |
| `softDeleteProduct(id)` | `UPSERT product` (payload reflects `is_deleted=1`) |
| `deleteProduct(id)` | `DELETE product` |
| `upsertUser` / `deleteUser` | `UPSERT user` / `DELETE user` |
| `upsertSupplier` / `deleteSupplier` | `UPSERT supplier` / `DELETE supplier` |
| `deleteCategory` | `DELETE category` |
| `upsertSale` | `UPSERT sale` (payload = header + items) |
| `upsertSaleReturn` | `UPSERT sale_return` |
| `upsertPurchase` / `cancelPurchase` | `UPSERT purchase` |
| `upsertSettings` | `UPSERT settings` |
| `upsertAlert` / `resolveAlert` | `UPSERT alert` |

Implementation approach: introduce a private helper
`_enqueue(DatabaseExecutor txn, String entity, String op, int clientId, Map? payload)`
and convert the simple `db.insert(...)` mutators to small transactions that write the row **and** the outbox row. The methods already returning `Future<void>` keep their signatures.

**Refactor to reduce outbox noise — targeted stock writes.** Today `_persistProducts()` calls `replaceProducts(products)` (ALL products) after every sale/return/purchase, which would enqueue one event per product per sale. Change the stock-changing paths in `MockStore` (`createSale`, `voidSale`, `returnSaleItems`, `upsertPurchase`, `cancelPurchase`) to persist **only the products whose qty changed** via `upsertProduct`. This is a clean, contained refactor and makes the outbox proportional to real changes.

### 3.4 New `SyncService` (Dart)

A `ChangeNotifier` (so the UI can show sync status) with:

- **Triggers:** (a) `connectivity_plus` stream → online; (b) a periodic `Timer` (e.g. every 30 s) as a safety net; (c) a "kick" called right after any write.
- **`flush()`** — the core loop (see §5). Guarded by a mutex so only one flush runs at a time.
- **State exposed:** `isOnline`, `isSyncing`, `pendingCount`, `lastSyncAt`, `lastError` — for a small status chip in the app shell (the screenshot already shows a "وضع عمل محلي / local mode" chip we can repurpose).

New packages: `connectivity_plus`, `http` (or `dio`), `crypto` (already transitively available). No change to existing state management — `SyncService` is constructed in `AppController.bootstrap()` alongside the store.

### 3.5 Pairing UI

A new section in **Settings** (admin only): "Connect to cloud". Owner pastes the **pairing code** generated on the dashboard → app calls `POST /auth/pair` → stores `market_id`, `device_id`, `device_token` in `SyncState` → first full flush uploads the entire existing dataset (the outbox is seeded with an `UPSERT` for every current row on first pair; see §5.4).

---

## 4. Server (Next.js + Prisma + MySQL)

### 4.1 Tenancy & identity tables

```sql
-- Owner accounts (dashboard login)
CREATE TABLE owners (
  id            BIGINT AUTO_INCREMENT PRIMARY KEY,
  email         VARCHAR(190) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,            -- bcrypt
  full_name     VARCHAR(190),
  created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE markets (
  id         BIGINT AUTO_INCREMENT PRIMARY KEY,
  owner_id   BIGINT NOT NULL,
  name       VARCHAR(190) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (owner_id) REFERENCES owners(id)
);

-- A till bound to a market
CREATE TABLE devices (
  id           CHAR(36) PRIMARY KEY,              -- uuid
  market_id    BIGINT NOT NULL,
  name         VARCHAR(190),
  token_hash   VARCHAR(255) NOT NULL,             -- sha-256 of bearer token
  paired_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_seen_at DATETIME,
  FOREIGN KEY (market_id) REFERENCES markets(id)
);

-- One-time pairing codes (owner generates on dashboard)
CREATE TABLE pairing_codes (
  code       CHAR(8) PRIMARY KEY,                 -- short, human-typable
  market_id  BIGINT NOT NULL,
  expires_at DATETIME NOT NULL,
  used_at    DATETIME,
  FOREIGN KEY (market_id) REFERENCES markets(id)
);

-- Idempotency / replay-dedupe for pushed events
CREATE TABLE sync_events (
  market_id BIGINT NOT NULL,
  device_id CHAR(36) NOT NULL,
  seq       BIGINT NOT NULL,                      -- the client's SyncOutbox.seq
  applied_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (market_id, device_id, seq)
);
```

### 4.2 Mirrored business tables

Every business table mirrors the SQLite schema, **plus** `market_id`, `client_id`, and server bookkeeping. Pattern (shown for products; the rest follow identically):

```sql
CREATE TABLE products (
  id             BIGINT AUTO_INCREMENT PRIMARY KEY,  -- server PK
  market_id      BIGINT NOT NULL,
  client_id      BIGINT NOT NULL,                    -- the till's local Products.id
  name           VARCHAR(255) NOT NULL,
  barcode        VARCHAR(64),
  purchase_price DECIMAL(14,3) NOT NULL DEFAULT 0,
  sale_price     DECIMAL(14,3) NOT NULL DEFAULT 0,
  current_qty    DECIMAL(14,3) NOT NULL DEFAULT 0,
  category_client_id BIGINT,                         -- FK by client_id within market
  expiry_date    DATETIME,
  min_qty        DECIMAL(14,3) NOT NULL DEFAULT 0,
  is_active      TINYINT(1) NOT NULL DEFAULT 1,
  is_deleted     TINYINT(1) NOT NULL DEFAULT 0,
  created_at     DATETIME,
  updated_at     DATETIME,
  server_updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_products_market_client (market_id, client_id),
  KEY idx_products_market (market_id),
  FOREIGN KEY (market_id) REFERENCES markets(id)
);
```

Mirrored tables: `categories`, `products`, `users`, `suppliers`, `settings`, `alerts`,
`sales`, `sale_items`, `sale_returns`, `sale_return_items`, `purchases`, `purchase_items`.

Key conventions:
- **Foreign keys between business rows are by `client_id` within the same `market_id`** (e.g. `sale_items.product_client_id`), because the till speaks in its own local ids. The server never rewrites ids.
- Child tables (`sale_items`, etc.) carry `market_id` + a parent `client_id` so a `sale` document upsert can `DELETE WHERE parent_client_id=? AND market_id=?` then reinsert — mirroring the client transaction.
- Money as `DECIMAL(14,3)` (IQD is integer-ish but decimals are safe and exact). Qty as `DECIMAL(14,3)` for kg.
- `users.password_hash` is **stored but never returned by any API** (see §6). The dashboard never needs it.

> Prisma note: these map 1:1 to Prisma models; `@@unique([marketId, clientId])` + `@@index([marketId])`. Prisma migrate generates the MySQL DDL.

---

## 5. Sync algorithm

### 5.1 Event envelope (client → server)

```jsonc
// POST /api/v1/sync/push
// Headers: Authorization: Bearer <device_token>
{
  "device_id": "8f3a...-uuid",
  "events": [
    {
      "seq": 1043,
      "entity": "sale",
      "op": "UPSERT",
      "client_id": 87,
      "occurred_at": "2026-06-20T19:45:11.000Z",
      "payload": {
        "invoice_no": "S-1718909111000",
        "sale_datetime": "2026-06-20T19:45:11.000Z",
        "payment_method": "Cash",
        "created_by_user_id": 3,
        "status": "PAID",
        "notes": "",
        "void_reason": "",
        "items": [
          { "product_id": 12, "qty": 1.5, "unit_price": 1000, "line_total": 1500 }
        ]
      }
    },
    { "seq": 1044, "entity": "product", "op": "UPSERT", "client_id": 12,
      "occurred_at": "2026-06-20T19:45:11.000Z",
      "payload": { "name": "Orange", "current_qty": 8.5, "sale_price": 1000, "...": "..." } }
  ]
}
```

### 5.2 Response (server → client)

```jsonc
// 200 OK
{ "accepted_through_seq": 1044, "server_time": "2026-06-20T19:45:12.100Z" }
// 401 → token invalid/revoked  → client clears pairing, prompts re-pair
// 409 → market mismatch        → client stops, surfaces error
// 422 → malformed event        → server reports first bad seq; client logs, skips? (see §5.5)
```

### 5.3 Client flush loop (`SyncService.flush`)

```
if not paired OR offline OR already syncing: return
acquire flush mutex
loop:
  batch = SELECT * FROM SyncOutbox WHERE synced=0 ORDER BY seq LIMIT 200
  if batch empty: break
  coalesce(batch)            # keep only the latest event per (entity, client_id, op-class)
  resp = POST /sync/push { device_id, events: batch }
  if resp.ok:
     UPDATE SyncOutbox SET synced=1 WHERE seq <= resp.accepted_through_seq
     UPDATE SyncState SET last_acked_seq=resp.accepted_through_seq, last_sync_at=now
  else:
     backoff(exponential, capped); break
release mutex
periodically: DELETE FROM SyncOutbox WHERE synced=1 AND seq < last_acked_seq - keep_margin
```

- **At-least-once delivery.** Network failure after the server applied but before the client recorded the ack → events resend; server dedupes via `sync_events (market_id, device_id, seq)`.
- **Ordering.** Strictly by `seq`. A `product` qty event always lands after the `sale` that caused it (or vice-versa) — final state is identical because upserts are last-writer.
- **Coalescing** is a bandwidth optimization only; correctness holds without it.

### 5.4 Server apply (per event, in a transaction)

```
verify device token → market_id
for event in events (ordered by seq):
  if exists sync_events(market_id, device_id, seq): continue   # already applied
  switch entity/op:
    UPSERT flat   → INSERT ... ON DUPLICATE KEY UPDATE   (key: market_id, client_id)
    UPSERT doc    → upsert header; DELETE children WHERE parent_client_id & market_id; INSERT children
    DELETE        → soft-delete or hard-delete row by (market_id, client_id)
  INSERT sync_events(market_id, device_id, seq)
respond { accepted_through_seq = max(seq) }
```

### 5.5 First-pair backfill

On successful pairing, the client seeds the outbox with an `UPSERT` for **every existing row** (one pass over each table), then runs the normal flush. This uploads the till's entire current state. Large first batch is fine (chunked at 200/event by the loop).

### 5.6 Error handling decisions (to confirm)
- A single malformed event should not block the queue forever. Proposed: server applies all valid events in the batch, returns `accepted_through_seq` = highest contiguous applied seq; a poison event is logged server-side and surfaced in the client's `lastError`. (Open question Q4.)

---

## 6. Auth & security

- **Transport:** HTTPS only (Spaceship provides TLS).
- **Till auth:** opaque random `device_token` (32 bytes, base64). Server stores only `sha-256(token)` in `devices.token_hash`. Token sent as `Authorization: Bearer`. Revocable by deleting the device row.
- **Token at rest on device:** store in `flutter_secure_storage` (Keychain/Keystore), not plain SQLite. (Plan lists it in `SyncState` for clarity; implementation puts the token in secure storage and keeps only a reference/flag in SQLite.)
- **Dashboard auth:** owner email + password, **bcrypt**-hashed; session via httpOnly JWT cookie. All dashboard queries are scoped `WHERE market_id IN (owner's markets)`.
- **Pairing codes:** 8 chars, single-use, short TTL (e.g. 15 min).
- **⚠️ Existing issue to fix:** the app currently stores cashier passwords in **plaintext** (`password_hash: 'admin123'`). For v1, `password_hash` is synced but never exposed by any endpoint. **Recommendation (separate task):** hash cashier passwords on the till. Tracked as a follow-up, not a blocker for sync.
- **Rate limiting** on `/auth/pair` and `/sync/push`.

---

## 7. API surface (v1)

| Method | Path | Auth | Purpose |
|---|---|---|---|
| `POST` | `/api/v1/auth/pair` | pairing code | Bind a till to a market; returns device token. |
| `POST` | `/api/v1/sync/push` | device bearer | Upload outbox events (the workhorse). |
| `GET`  | `/api/v1/health` | none | Liveness. |
| `POST` | `/api/v1/owner/login` | email+password | Dashboard session. |
| `POST` | `/api/v1/owner/logout` | session | End session. |
| `POST` | `/api/v1/owner/pairing-code` | session | Generate a pairing code for a market. |
| `GET`  | `/api/v1/sync/pull` | device bearer | *(phase 5)* Restore a wiped till. |

Dashboard **pages** (SSR, read directly via Prisma, no public JSON API needed):
`/login`, `/` (overview KPIs), `/sales` (+ `/sales/[invoice]` receipt view), `/products`, `/inventory` (stock + low-stock), `/alerts`, `/settings`.

---

## 8. Owner dashboard (read-only)

Derived metrics (all scoped to `market_id`, computed in SQL):
- **Daily/Monthly revenue:** `SUM(sale_items.line_total)` for `PAID` sales − `SUM(sale_return_items.line_total)`, grouped by day/month.
- **Invoices count, average basket** = net ÷ invoice count.
- **Receipts list + detail:** join sales → items → product names; show returns effect. Mirrors the app's existing "receipts" screens.
- **Products & stock:** current_qty, min_qty, low-stock flag (`current_qty <= min_qty`), expiry warnings.
- **Alerts:** unresolved low-stock / expiry rows.

No writes. If the browser is offline, the dashboard simply fails to load data and shows an offline notice — by design.

---

## 9. Milestones

| Phase | Deliverable | Done when |
|---|---|---|
| **P1 — Server foundation** | Next.js app on Spaceship, MySQL via Prisma, owner auth, pairing endpoint, all mirrored tables. | Owner can sign up, log in, generate a pairing code. |
| **P2 — Client sync metadata** ✅ **DONE** | SQLite v4 migration, `SyncOutbox` + `SyncState`, outbox writes at chokepoint, targeted stock writes, connectivity detection. | Every mutation enqueues an outbox event; verified by tests. |
| **P3 — Push sync engine** 🟢 **client complete** | `SyncService`, `/sync/push`, idempotent apply, pairing UI, first-pair backfill, status chip. | A till's data appears in MySQL and stays in sync; survives offline → online. *(Entire client done & verified vs a real local server: engine, transport, pairing dialog, backfill, status chip, flush-on-write. Only the production server endpoint remains — that's P1.)* |
| **P4 — Dashboard** | Read-only pages: overview, sales/receipts, products/inventory, alerts. | Owner sees live market data on the web. |
| **P5 — Restore (later)** | `/sync/pull` + client import for a wiped/replaced till. | A re-installed till repopulates from server. |

P2 can start in parallel with P1 (no server dependency). After **P3**, data is safely in the cloud — P4 is "just reads".

---

## 10. Resolved decisions

All open questions are now decided (2026-06-20):

- **Q1 — RESOLVED: one market per owner.** The `markets.owner_id` FK still allows the relation, but the app enforces exactly one market per owner in v1. Dashboard queries assume a single `market_id` per logged-in owner.
- **Q2 — RESOLVED: cashier Users DO sync.** Every `sale`/`sale_return`/`purchase` references a user id; syncing Users keeps all `created_by` / `processed_by` references resolvable on the server with no special-casing (the robust path). `password_hash` is stored server-side but **never returned by any endpoint**.
- **Q3 — RESOLVED: defer product images.** v1 dashboard shows a placeholder; image upload is a later add-on. `image_path` is not synced in v1.
- **Q4 — RESOLVED: skip-and-log poison events.** The server applies all valid events in a batch and returns the highest contiguous applied `seq`; a malformed event is logged server-side and surfaced in the client's `lastError`, never blocking the queue.
- **Q5 — RESOLVED: flush-on-write debounced ~3 s + 30 s safety timer.** Plus an immediate flush attempt on the connectivity→online transition.

---

## 11. What this plan deliberately avoids

- No UUID migration (one-till makes integer PKs safe).
- No conflict resolution / CRDTs (single writer per market).
- No realtime/websockets (dashboard reads on page load; "live" is not a requirement).
- No offline support on the web dashboard.
- No change to the app's existing UI, state management, or business logic beyond the targeted-stock-write refactor.
```
