# Market POS System

An offline-first point-of-sale + warehouse system for a market/grocery business,
with an online owner dashboard.

- **POS app** (Flutter) — runs the till: sales, products, vegetables, categories,
  suppliers, purchases, receipts, sales history, users, alerts, settings.
  Bilingual **English / Arabic (RTL)**, currency **IQD**. Works fully offline on
  local SQLite, then syncs to the server when online.
- **Owner dashboard** (Next.js + Prisma) — online, read-only. The owner views
  revenue, receipts, products and stock from any device (mobile-friendly).

## Architecture (offline-first, one till per market)

```
POS (Flutter, SQLite)  ──push when online──▶  Server (Next.js + Prisma + MySQL)
                                                  ├─ /api/v1/auth/pair
                                                  ├─ /api/v1/sync/push
                                                  └─ Owner dashboard (read-only)
```

Every local mutation is appended to a `SyncOutbox`; a background `SyncService`
pushes events in order, idempotently keyed by `(market_id, client_id)`. See
[docs/online-sync-technical-plan.md](docs/online-sync-technical-plan.md).

## Repo layout

| Path | What |
|---|---|
| `lib/` | Flutter POS app (feature-first) |
| `test/` | Flutter tests (incl. sync engine) |
| `tool/` | Dev helpers: `mock_sync_server.dart`, `sync_smoke.dart` |
| `server/` | Next.js owner dashboard + sync API |
| `docs/` | Technical plan |

## Run the POS app

```bash
flutter pub get
flutter run            # pick a device (macOS/iOS/Android)
flutter test
```

## Run the owner dashboard

```bash
cd server
npm install
cp .env.example .env          # SQLite by default
npx prisma db push            # create local dev.db
npm run dev                   # http://localhost:3000
```

Demo login: `owner@demo.com` / `demo1234`. Pairing code for a till: `DEMO1234`.

### Production (Spaceship MySQL)

1. Create a MySQL database, import `server/prisma/mysql_schema.sql` (+ optional
   `server/prisma/seed.sql`).
2. Set `DATABASE_URL` to the MySQL URL and change the datasource `provider` to
   `"mysql"` in `server/prisma/schema.prisma`, then `npx prisma generate && npm run build`.

> Demo-grade items to harden before real use: bcrypt passwords, signed sessions,
> secure device-token storage, rate limiting.
