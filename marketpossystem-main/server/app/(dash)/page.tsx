import { requireOwnerMarket } from "@/lib/auth";
import { prisma } from "@/lib/db";
import { iqd, dateTime } from "@/lib/format";
import {
  CalendarIcon,
  HashIcon,
  BasketIcon,
  UndoIcon,
  BoxIcon,
  AlertIcon,
} from "../_components/icons";

export const dynamic = "force-dynamic";

export default async function OverviewPage() {
  const { market } = await requireOwnerMarket();
  const marketId = market.id;

  const [sales, returns, products] = await Promise.all([
    prisma.sale.findMany({
      where: { marketId },
      include: { items: true },
      orderBy: { saleDatetime: "desc" },
    }),
    prisma.saleReturn.findMany({ where: { marketId }, include: { items: true } }),
    prisma.product.findMany({ where: { marketId, isDeleted: false } }),
  ]);

  const sum = (a: { lineTotal: number }[]) => a.reduce((x, b) => x + b.lineTotal, 0);
  const paid = sales.filter((s) => s.status === "PAID");
  const gross = paid.reduce((a, s) => a + sum(s.items), 0);
  const returned = returns.reduce((a, r) => a + sum(r.items), 0);
  const net = gross - returned;

  const startToday = new Date();
  startToday.setHours(0, 0, 0, 0);
  const todayNet = paid
    .filter((s) => s.saleDatetime >= startToday)
    .reduce((a, s) => a + sum(s.items), 0);

  const invoices = paid.length;
  const avgBasket = invoices ? net / invoices : 0;
  const lowStock = products.filter((p) => p.isActive && p.currentQty <= p.minQty);

  return (
    <>
      <p className="greeting">Welcome back 👋</p>
      <h1 className="page-h">Overview</h1>

      <div className="hero">
        <div className="cap">Net revenue · all time</div>
        <div className="big">{iqd(net)}</div>
        <div className="sub">
          <span>Today <b>{iqd(todayNet)}</b></span>
          <span>Invoices <b>{invoices}</b></span>
          <span>Returns <b>{iqd(returned)}</b></span>
        </div>
      </div>

      <div className="kpis">
        <Kpi chip="blue" icon={<CalendarIcon size={20} />} label="Today's Sales" value={iqd(todayNet)} />
        <Kpi chip="violet" icon={<HashIcon size={20} />} label="Invoices" value={String(invoices)} />
        <Kpi chip="teal" icon={<BasketIcon size={20} />} label="Avg Basket" value={iqd(avgBasket)} />
        <Kpi chip="rose" icon={<UndoIcon size={20} />} label="Returns" value={iqd(returned)} />
        <Kpi chip="slate" icon={<BoxIcon size={20} />} label="Products" value={String(products.length)} />
        <Kpi chip="amber" icon={<AlertIcon size={20} />} label="Low Stock" value={String(lowStock.length)} />
      </div>

      <div className="card">
        <div className="card-h">
          <h2>Recent Sales</h2>
          <span className="count">{paid.length} paid</span>
        </div>
        {paid.length === 0 ? (
          <div className="empty">No sales yet. Pair a till and make a sale — it appears here.</div>
        ) : (
          sales.slice(0, 8).map((s) => (
            <div className="row" key={s.id}>
              <div className="lead">
                <b>{s.invoiceNo}</b>
                <small>{dateTime(s.saleDatetime)} · {s.items.length} items · {s.paymentMethod}</small>
              </div>
              <div className="spacer" />
              <div className="amt">{iqd(sum(s.items))}</div>
              {s.status === "VOIDED" ? <span className="badge voided">VOID</span> : null}
            </div>
          ))
        )}
      </div>
    </>
  );
}

function Kpi({
  chip,
  icon,
  label,
  value,
}: {
  chip: string;
  icon: React.ReactNode;
  label: string;
  value: string;
}) {
  return (
    <div className="kpi">
      <div className={"chip " + chip}>{icon}</div>
      <div className="label">{label}</div>
      <div className="value">{value}</div>
    </div>
  );
}
