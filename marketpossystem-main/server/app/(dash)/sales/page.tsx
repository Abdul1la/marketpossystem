import { requireOwnerMarket } from "@/lib/auth";
import { prisma } from "@/lib/db";
import { iqd, dateTime } from "@/lib/format";

export const dynamic = "force-dynamic";

export default async function SalesPage() {
  const { market } = await requireOwnerMarket();
  const marketId = market.id;

  const [sales, users] = await Promise.all([
    prisma.sale.findMany({
      where: { marketId },
      include: { items: true },
      orderBy: { saleDatetime: "desc" },
    }),
    prisma.syncUser.findMany({ where: { marketId } }),
  ]);
  const userById = new Map(users.map((u) => [u.clientId, u.fullName]));
  const sum = (a: { lineTotal: number }[]) => a.reduce((x, b) => x + b.lineTotal, 0);

  return (
    <>
      <p className="greeting">Receipts</p>
      <h1 className="page-h">Sales</h1>
      <div className="card">
        <div className="card-h">
          <h2>All Invoices</h2>
          <span className="count">{sales.length} total</span>
        </div>
        {sales.length === 0 ? (
          <div className="empty">No invoices yet.</div>
        ) : (
          sales.map((s) => (
            <div className="row" key={s.id}>
              <div className="lead">
                <b>{s.invoiceNo}</b>
                <small>
                  {dateTime(s.saleDatetime)} · {userById.get(s.createdByUserId) ?? `#${s.createdByUserId}`} · {s.items.length} items
                </small>
              </div>
              <div className="spacer" />
              <span className={"badge " + (s.status === "VOIDED" ? "voided" : "paid")}>{s.status}</span>
              <div className="amt">{iqd(sum(s.items))}</div>
            </div>
          ))
        )}
      </div>
    </>
  );
}
