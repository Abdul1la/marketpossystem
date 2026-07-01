import { cookies } from "next/headers";
import { redirect } from "next/navigation";
import { prisma } from "./db";

const COOKIE = "owner_session";

// Demo-grade session: a signed-ish cookie holding the owner id. Production
// should use a real session/JWT with httpOnly + secure + bcrypt passwords.
export async function setSession(ownerId: number) {
  const jar = await cookies();
  jar.set(COOKIE, String(ownerId), {
    httpOnly: true,
    sameSite: "lax",
    path: "/",
    maxAge: 60 * 60 * 24 * 7,
  });
}

export async function clearSession() {
  const jar = await cookies();
  jar.delete(COOKIE);
}

export async function currentOwnerId(): Promise<number | null> {
  const jar = await cookies();
  const raw = jar.get(COOKIE)?.value;
  if (!raw) return null;
  const id = Number(raw);
  return Number.isFinite(id) ? id : null;
}

/** For protected pages: returns the owner + their market, or redirects to /login. */
export async function requireOwnerMarket() {
  const ownerId = await currentOwnerId();
  if (ownerId == null) redirect("/login");
  const owner = await prisma.owner.findUnique({ where: { id: ownerId } });
  if (!owner) redirect("/login");
  const market = await prisma.market.findFirst({ where: { ownerId } });
  if (!market) redirect("/login");
  return { owner, market };
}
