import { createHash } from "node:crypto";

import { NextResponse } from "next/server";
import { db } from "@/lib/pg";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

const EMAIL = /^[^\s@]{1,64}@[^\s@.]+(?:\.[^\s@.]+)+$/;
const MAX_BODY = 2048;

// Shared across instances: the counter lives in PostgreSQL, not process memory.
// Only a one-way hash of the IP is stored.
async function limited(ip: string, limit = 5): Promise<boolean> {
  const hash = createHash("sha256").update(ip).digest("hex");
  const { rows } = await db().query<{ n: string }>(
    `select count(*)::text as n from waitlist_attempts
     where ip_hash = $1 and attempted_at > now() - interval '1 minute'`,
    [hash],
  );
  if (Number(rows[0]?.n ?? 0) >= limit) return true;
  await db().query(
    "insert into waitlist_attempts (ip_hash) values ($1)",
    [hash],
  );
  return false;
}

function clientIp(req: Request): string {
  const forwarded = req.headers.get("x-forwarded-for");
  return forwarded?.split(",")[0]?.trim() || req.headers.get("x-real-ip") || "unknown";
}

function reject(code: string, status: number) {
  return NextResponse.json({ ok: false, code }, { status });
}

export async function POST(req: Request) {
  const raw = await req.text();
  if (raw.length > MAX_BODY) return reject("invalid", 400);

  let parsed: unknown;
  try {
    parsed = JSON.parse(raw);
  } catch {
    return reject("invalid", 400);
  }

  const body = (parsed ?? {}) as Record<string, unknown>;

  // Honeypot: a hidden field humans never see. Store nothing, answer normally.
  if (typeof body.website === "string" && body.website.trim() !== "") {
    return NextResponse.json({ ok: true, status: "joined" });
  }

  const email = typeof body.email === "string" ? body.email.trim().toLowerCase() : "";
  if (email.length > 254 || !EMAIL.test(email)) return reject("invalid", 400);

  // Counted after validation so a typo spree does not lock a real visitor out.
  try {
    if (await limited(clientIp(req))) return reject("rate_limited", 429);
  } catch {
    return reject("unavailable", 503);
  }

  try {
    const { rowCount } = await db().query(
      "insert into waitlist (email) values ($1) on conflict (email) do nothing",
      [email],
    );
    return NextResponse.json({ ok: true, status: rowCount ? "joined" : "already" });
  } catch (err) {
    // Log the reason server-side; never echo database detail to the client.
    console.error("waitlist insert failed", err instanceof Error ? err.message : err);
    return reject("unavailable", 503);
  }
}
