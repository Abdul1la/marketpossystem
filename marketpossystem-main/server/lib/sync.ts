import { prisma } from "./db";

type Payload = Record<string, unknown>;
export interface SyncEventDTO {
  seq: number;
  entity: string;
  op: "UPSERT" | "DELETE";
  client_id: number;
  occurred_at?: string;
  payload: Payload | null;
}

const bool = (v: unknown) => v === 1 || v === true || v === "1";
const date = (v: unknown) => (v ? new Date(String(v)) : null);
const dateOr = (v: unknown, d: Date) => (v ? new Date(String(v)) : d);
const num = (v: unknown) => (typeof v === "number" ? v : Number(v ?? 0));

/** Applies one event for a market. Returns nothing; throws on a bad payload. */
async function applyEvent(marketId: number, e: SyncEventDTO) {
  const clientId = e.client_id;
  const p = (e.payload ?? {}) as Payload;
  const key = { marketId_clientId: { marketId, clientId } };

  switch (e.entity) {
    case "category":
      if (e.op === "DELETE")
        return void (await prisma.category.deleteMany({ where: { marketId, clientId } }));
      return void (await prisma.category.upsert({
        where: key,
        create: { marketId, clientId, name: String(p.name ?? ""), description: p.description as string | null, isActive: bool(p.is_active) },
        update: { name: String(p.name ?? ""), description: p.description as string | null, isActive: bool(p.is_active) },
      }));

    case "product": {
      if (e.op === "DELETE") {
        await prisma.alert.deleteMany({ where: { marketId, productClientId: clientId } });
        return void (await prisma.product.deleteMany({ where: { marketId, clientId } }));
      }
      const data = {
        name: String(p.name ?? ""),
        barcode: (p.barcode as string | null) ?? null,
        purchasePrice: num(p.purchase_price),
        salePrice: num(p.sale_price),
        currentQty: num(p.current_qty),
        categoryClientId: p.category_id == null ? null : num(p.category_id),
        expiryDate: date(p.expiry_date),
        minQty: num(p.min_qty),
        isActive: bool(p.is_active),
        isDeleted: bool(p.is_deleted),
      };
      return void (await prisma.product.upsert({ where: key, create: { marketId, clientId, ...data }, update: data }));
    }

    case "supplier":
      if (e.op === "DELETE")
        return void (await prisma.supplier.deleteMany({ where: { marketId, clientId } }));
      return void (await prisma.supplier.upsert({
        where: key,
        create: { marketId, clientId, name: String(p.name ?? ""), phone: p.phone as string | null, address: p.address as string | null, notes: p.notes as string | null, isActive: bool(p.is_active) },
        update: { name: String(p.name ?? ""), phone: p.phone as string | null, address: p.address as string | null, notes: p.notes as string | null, isActive: bool(p.is_active) },
      }));

    case "user":
      if (e.op === "DELETE")
        return void (await prisma.syncUser.deleteMany({ where: { marketId, clientId } }));
      // password_hash is intentionally NOT stored.
      return void (await prisma.syncUser.upsert({
        where: key,
        create: { marketId, clientId, fullName: String(p.full_name ?? ""), username: String(p.username ?? ""), role: String(p.role ?? ""), isActive: bool(p.is_active) },
        update: { fullName: String(p.full_name ?? ""), username: String(p.username ?? ""), role: String(p.role ?? ""), isActive: bool(p.is_active) },
      }));

    case "settings":
      return void (await prisma.setting.upsert({
        where: { marketId },
        create: { marketId, marketName: String(p.market_name ?? "Market"), address: p.address as string | null, phone: p.phone as string | null, receiptFooter: p.receipt_footer as string | null, updatedAt: dateOr(p.updated_at, new Date()) },
        update: { marketName: String(p.market_name ?? "Market"), address: p.address as string | null, phone: p.phone as string | null, receiptFooter: p.receipt_footer as string | null, updatedAt: dateOr(p.updated_at, new Date()) },
      }));

    case "alert":
      if (e.op === "DELETE")
        return void (await prisma.alert.deleteMany({ where: { marketId, clientId } }));
      return void (await prisma.alert.upsert({
        where: key,
        create: { marketId, clientId, productClientId: num(p.product_id), alertType: String(p.alert_type ?? ""), message: String(p.message ?? ""), isResolved: bool(p.is_resolved), createdAt: dateOr(p.created_at, new Date()), resolvedAt: date(p.resolved_at) },
        update: { productClientId: num(p.product_id), alertType: String(p.alert_type ?? ""), message: String(p.message ?? ""), isResolved: bool(p.is_resolved), resolvedAt: date(p.resolved_at) },
      }));

    case "sale": {
      const items = (p.items as Payload[] | undefined) ?? [];
      const header = {
        invoiceNo: String(p.invoice_no ?? ""),
        saleDatetime: dateOr(p.sale_datetime, new Date()),
        totalFinal: num(p.total_final),
        paymentMethod: String(p.payment_method ?? "Cash"),
        createdByUserId: num(p.created_by_user_id),
        status: String(p.status ?? "PAID"),
        notes: p.notes as string | null,
        voidReason: p.void_reason as string | null,
      };
      await prisma.sale.upsert({ where: key, create: { marketId, clientId, ...header }, update: header });
      await prisma.saleItem.deleteMany({ where: { marketId, saleClientId: clientId } });
      if (items.length)
        await prisma.saleItem.createMany({
          data: items.map((it) => ({ marketId, saleClientId: clientId, productClientId: num(it.product_id), qty: num(it.qty), unitPrice: num(it.unit_price), lineTotal: num(it.line_total) })),
        });
      return;
    }

    case "sale_return": {
      const items = (p.items as Payload[] | undefined) ?? [];
      const header = { saleClientId: num(p.sale_id), returnDatetime: dateOr(p.return_datetime, new Date()), reason: p.reason as string | null, processedByUserId: num(p.processed_by_user_id) };
      await prisma.saleReturn.upsert({ where: key, create: { marketId, clientId, ...header }, update: header });
      await prisma.saleReturnItem.deleteMany({ where: { marketId, saleReturnClientId: clientId } });
      if (items.length)
        await prisma.saleReturnItem.createMany({
          data: items.map((it) => ({ marketId, saleReturnClientId: clientId, productClientId: num(it.product_id), qty: num(it.qty), unitPrice: num(it.unit_price), lineTotal: num(it.line_total) })),
        });
      return;
    }

    case "purchase": {
      const items = (p.items as Payload[] | undefined) ?? [];
      const header = {
        supplierClientId: p.supplier_id == null ? null : num(p.supplier_id),
        invoiceNo: p.invoice_no as string | null,
        purchaseDatetime: dateOr(p.purchase_datetime, new Date()),
        totalAmount: num(p.total_amount),
        notes: p.notes as string | null,
        createdByUserId: p.created_by_user_id == null ? null : num(p.created_by_user_id),
        status: String(p.status ?? "POSTED"),
      };
      await prisma.purchase.upsert({ where: key, create: { marketId, clientId, ...header }, update: header });
      await prisma.purchaseItem.deleteMany({ where: { marketId, purchaseClientId: clientId } });
      if (items.length)
        await prisma.purchaseItem.createMany({
          data: items.map((it) => ({ marketId, purchaseClientId: clientId, productClientId: num(it.product_id), qty: num(it.qty), unitCost: num(it.unit_cost), lineTotal: num(it.line_total) })),
        });
      return;
    }

    default:
      // Unknown entity — ignore so an unexpected type can't block the queue.
      return;
  }
}

/**
 * Applies a batch of events for a market+device in seq order, idempotently.
 * Returns the highest contiguous seq successfully applied (plan §5.4/§5.6).
 */
export async function applyEvents(
  marketId: number,
  deviceId: string,
  events: SyncEventDTO[],
): Promise<number> {
  const ordered = [...events].sort((a, b) => a.seq - b.seq);
  let acceptedThrough = 0;
  for (const e of ordered) {
    const already = await prisma.syncEvent.findUnique({
      where: { marketId_deviceId_seq: { marketId, deviceId, seq: e.seq } },
    });
    if (already) {
      acceptedThrough = e.seq;
      continue;
    }
    try {
      await applyEvent(marketId, e);
      await prisma.syncEvent.create({ data: { marketId, deviceId, seq: e.seq } });
      acceptedThrough = e.seq;
    } catch (err) {
      console.error(`sync apply failed at seq ${e.seq} (${e.entity}/${e.op}):`, err);
      break; // stop at first failure; client retries from here
    }
  }
  return acceptedThrough;
}
