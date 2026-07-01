"use client";

import { useActionState } from "react";
import { login } from "../actions";

export default function LoginPage() {
  const [error, formAction, pending] = useActionState(login, undefined);
  return (
    <div className="login-wrap">
      <form className="login-card" action={formAction}>
        <h1>Owner Dashboard</h1>
        <p className="sub">Sign in to view your market data.</p>
        <label htmlFor="email">Email</label>
        <input id="email" name="email" type="email" autoComplete="username" defaultValue="owner@demo.com" />
        <label htmlFor="password">Password</label>
        <input id="password" name="password" type="password" autoComplete="current-password" defaultValue="demo1234" />
        <button type="submit" disabled={pending}>
          {pending ? "Signing in…" : "Sign In"}
        </button>
        {error ? <div className="err">{error}</div> : null}
        <div className="hint">Demo owner — owner@demo.com / demo1234</div>
      </form>
    </div>
  );
}
