import { PrismaClient } from "@prisma/client";

const prisma = new PrismaClient();

async function main() {
  const owner = await prisma.owner.upsert({
    where: { email: "owner@demo.com" },
    update: { password: "demo1234", fullName: "Demo Owner" },
    create: { email: "owner@demo.com", password: "demo1234", fullName: "Demo Owner" },
  });

  let market = await prisma.market.findFirst({ where: { ownerId: owner.id } });
  market ??= await prisma.market.create({
    data: { ownerId: owner.id, name: "Sunrise Market" },
  });
  const marketId = market.id;

  // A long-lived pairing code so the running till can connect right now.
  const far = new Date();
  far.setFullYear(far.getFullYear() + 1);
  await prisma.pairingCode.upsert({
    where: { code: "DEMO1234" },
    update: { marketId, expiresAt: far, usedAt: null },
    create: { code: "DEMO1234", marketId, expiresAt: far },
  });

  await prisma.setting.upsert({
    where: { marketId },
    update: {},
    create: {
      marketId,
      marketName: "Sunrise Market",
      address: "Main Road",
      phone: "555-9000",
      receiptFooter: "Visit again soon.",
    },
  });

  const cats = [
    { clientId: 1, name: "Vegetables" },
    { clientId: 2, name: "Drinks" },
    { clientId: 3, name: "Bakery" },
  ];
  for (const c of cats) {
    await prisma.category.upsert({
      where: { marketId_clientId: { marketId, clientId: c.clientId } },
      update: { name: c.name },
      create: { marketId, clientId: c.clientId, name: c.name },
    });
  }

  const products = [
    { clientId: 1, name: "Orange", categoryClientId: 1, salePrice: 1000, purchasePrice: 700, currentQty: 40, minQty: 5 },
    { clientId: 2, name: "Tomato", categoryClientId: 1, salePrice: 750, purchasePrice: 500, currentQty: 3, minQty: 5 },
    { clientId: 3, name: "Water 1.5L", categoryClientId: 2, salePrice: 500, purchasePrice: 300, currentQty: 120, minQty: 20 },
    { clientId: 4, name: "Bread", categoryClientId: 3, salePrice: 250, purchasePrice: 150, currentQty: 8, minQty: 10 },
  ];
  for (const p of products) {
    await prisma.product.upsert({
      where: { marketId_clientId: { marketId, clientId: p.clientId } },
      update: p,
      create: { marketId, ...p },
    });
  }

  const users = [
    { clientId: 1, fullName: "System Admin", username: "admin", role: "Admin" },
    { clientId: 3, fullName: "Cashier One", username: "cashier", role: "Cashier" },
  ];
  for (const u of users) {
    await prisma.syncUser.upsert({
      where: { marketId_clientId: { marketId, clientId: u.clientId } },
      update: u,
      create: { marketId, ...u },
    });
  }

  const now = Date.now();
  const sales = [
    {
      clientId: 1,
      invoiceNo: "S-1001",
      saleDatetime: new Date(now - 1000 * 60 * 60 * 26),
      paymentMethod: "Cash",
      createdByUserId: 3,
      items: [
        { productClientId: 1, qty: 3, unitPrice: 1000, lineTotal: 3000 },
        { productClientId: 3, qty: 2, unitPrice: 500, lineTotal: 1000 },
      ],
    },
    {
      clientId: 2,
      invoiceNo: "S-1002",
      saleDatetime: new Date(now - 1000 * 60 * 90),
      paymentMethod: "Cash",
      createdByUserId: 3,
      items: [
        { productClientId: 4, qty: 5, unitPrice: 250, lineTotal: 1250 },
        { productClientId: 1, qty: 1, unitPrice: 1000, lineTotal: 1000 },
      ],
    },
  ];
  for (const s of sales) {
    const { items, ...header } = s;
    const total = items.reduce((a, b) => a + b.lineTotal, 0);
    await prisma.sale.upsert({
      where: { marketId_clientId: { marketId, clientId: s.clientId } },
      update: { ...header, totalFinal: total, status: "PAID" },
      create: { marketId, ...header, totalFinal: total, status: "PAID" },
    });
    await prisma.saleItem.deleteMany({ where: { marketId, saleClientId: s.clientId } });
    await prisma.saleItem.createMany({
      data: items.map((it) => ({ marketId, saleClientId: s.clientId, ...it })),
    });
  }

  console.log(`Seeded owner=owner@demo.com market="${market.name}" (id=${marketId}) pairing=DEMO1234`);
}

main()
  .then(() => prisma.$disconnect())
  .catch(async (e) => {
    console.error(e);
    await prisma.$disconnect();
    process.exit(1);
  });
