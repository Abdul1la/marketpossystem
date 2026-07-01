import { NextRequest, NextResponse } from "next/server";
import { createHash, randomBytes, randomUUID } from "node:crypto";
import { prisma } from "@/lib/db";

export async function POST(req: NextRequest) {
  const body = await req.json().catch(() => null);
  const code = body?.pairing_code as string | undefined;
  if (!code) {
    return NextResponse.json({ error: "pairing_code required" }, { status: 400 });
  }

  const pairing = await prisma.pairingCode.findUnique({ where: { code } });
  if (!pairing || pairing.usedAt || pairing.expiresAt < new Date()) {
    return NextResponse.json({ error: "invalid or expired pairing code" }, { status: 400 });
  }

  const deviceId = randomUUID();
  const token = randomBytes(24).toString("base64url");
  const tokenHash = createHash("sha256").update(token).digest("hex");

  await prisma.device.create({
    data: { id: deviceId, marketId: pairing.marketId, tokenHash, name: "POS till" },
  });
  await prisma.pairingCode.update({ where: { code }, data: { usedAt: new Date() } });

  return NextResponse.json({
    market_id: pairing.marketId,
    device_id: deviceId,
    device_token: token,
  });
}
