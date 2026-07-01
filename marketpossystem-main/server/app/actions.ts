"use server";

import { redirect } from "next/navigation";
import { prisma } from "@/lib/db";
import { setSession, clearSession } from "@/lib/auth";

export async function login(_prev: string | undefined, formData: FormData) {
  const email = String(formData.get("email") ?? "").trim().toLowerCase();
  const password = String(formData.get("password") ?? "");
  const owner = await prisma.owner.findUnique({ where: { email } });
  // Demo: plaintext compare. Production: bcrypt.compare.
  if (!owner || owner.password !== password) {
    return "Invalid email or password";
  }
  await setSession(owner.id);
  redirect("/");
}

export async function logout() {
  await clearSession();
  redirect("/login");
}
