import { NextRequest, NextResponse } from "next/server";
import { createHash } from "node:crypto";
import { prisma } from "@/lib/db";
import { applyEvents, type SyncEventDTO } from "@/lib/sync";

export async function POST(req: NextRequest) {
  const auth = req.headers.get("authorization") ?? "";
  const token = auth.startsWith("Bearer ") ? auth.slice(7) : "";
  if (!token) {
    return NextResponse.json({ error: "missing token" }, { status: 401 });
  }
  const tokenHash = createHash("sha256").update(token).digest("hex");
  const device = await prisma.device.findFirst({ where: { tokenHash } });
  if (!device) {
    return NextResponse.json({ error: "device not recognized" }, { status: 401 });
  }

  const body = await req.json().catch(() => null);
  const events = (body?.events as SyncEventDTO[] | undefined) ?? [];

  const acceptedThroughSeq = await applyEvents(device.marketId, device.id, events);
  await prisma.device.update({
    where: { id: device.id },
    data: { lastSeenAt: new Date() },
  });

  return NextResponse.json({
    accepted_through_seq: acceptedThroughSeq,
    server_time: new Date().toISOString(),
  });
}
