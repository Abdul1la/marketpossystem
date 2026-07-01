import { requireOwnerMarket } from "@/lib/auth";
import { prisma } from "@/lib/db";
import { iqd } from "@/lib/format";

export const dynamic = "force-dynamic";

export default async function ProductsPage() {
  const { market } = await requireOwnerMarket();
  const marketId = market.id;

  const [products, categories] = await Promise.all([
    prisma.product.findMany({
      where: { marketId, isDeleted: false },
      orderBy: { name: "asc" },
    }),
    prisma.category.findMany({ where: { marketId } }),
  ]);
  const catById = new Map(categories.map((c) => [c.clientId, c.name]));

  return (
    <>
      <p className="greeting">Inventory</p>
      <h1 className="page-h">Products</h1>
      <div className="card">
        <div className="card-h">
          <h2>Stock</h2>
          <span className="count">{products.length} active</span>
        </div>
        {products.length === 0 ? (
          <div className="empty">No products yet.</div>
        ) : (
          products.map((p) => {
            const low = p.currentQty <= p.minQty;
            const cat = p.categoryClientId != null ? catById.get(p.categoryClientId) : null;
            return (
              <div className="row" key={p.id}>
                <div className="thumb">{p.name.charAt(0).toUpperCase()}</div>
                <div className="lead">
                  <b>{p.name}</b>
                  <small>{cat ?? "Uncategorized"} · {p.currentQty} in stock</small>
                </div>
                <div className="spacer" />
                {low ? <span className="badge low">LOW</span> : <span className="badge ok">OK</span>}
                <div className="amt">{iqd(p.salePrice)}</div>
              </div>
            );
          })
        )}
      </div>
    </>
  );
}
