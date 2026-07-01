import { requireOwnerMarket } from "@/lib/auth";
import { prisma } from "@/lib/db";
import Header from "../_components/Header";
import BottomNav from "../_components/BottomNav";

export default async function DashLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const { market } = await requireOwnerMarket();
  const setting = await prisma.setting.findUnique({ where: { marketId: market.id } });
  const marketName = setting?.marketName ?? market.name;

  return (
    <div className="shell">
      <Header marketName={marketName} />
      <main className="content">{children}</main>
      <BottomNav />
    </div>
  );
}
