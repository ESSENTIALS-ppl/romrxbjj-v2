// Run: deno test --allow-read --allow-env --allow-net supabase/functions/join-waitlist/test/yoga_waitlist.test.ts
// Yoga staged 2026-12-27: join-waitlist accepts site yoga from romrxyoga.com, keeps reply-to hello@romrx.io,
// and still rejects unknown sites. Validation runs before any database or email call.
import { assert, assertEquals } from "jsr:@std/assert@1";
const src = Deno.readTextFileSync(new URL("../index.ts", import.meta.url));
// Fake local config so validation runs. No network call happens before validation rejects.
for (const k of ["WAITLIST_UNSUB_SECRET", "SUPABASE_URL", "SUPABASE_SERVICE_ROLE_KEY"]) Deno.env.set(k, "local-test-only");
const { handler, buildEmail } = await import("../index.ts");

function post(body: unknown, origin = "https://romrxyoga.com") {
  return new Request("https://example.functions.supabase.co/join-waitlist", {
    method: "POST",
    headers: { "content-type": "application/json", origin },
    body: JSON.stringify(body),
  });
}

Deno.test("yoga origin passes CORS preflight; unknown origin does not", async () => {
  const ok = await handler(new Request("https://x/join-waitlist", { method: "OPTIONS", headers: { origin: "https://romrxyoga.com" } }));
  assertEquals(ok.status, 204);
  assertEquals(ok.headers.get("access-control-allow-origin"), "https://romrxyoga.com");
  const bad = await handler(new Request("https://x/join-waitlist", { method: "OPTIONS", headers: { origin: "https://evil.example" } }));
  assertEquals(bad.status, 403);
});

Deno.test("unknown site is still rejected; yoga site passes site validation", async () => {
  const bad = await handler(post({ name: "A", email: "a@example.com", site: "pilates", role: "coach", consent: true }));
  assertEquals(bad.status, 400);
  assertEquals((await bad.json()).error, "invalid_site");
  // yoga with a bad role stops at role validation, which proves the site check accepted yoga.
  const role = await handler(post({ name: "A", email: "a@example.com", site: "yoga", role: "student", consent: true }));
  assertEquals(role.status, 400);
  assertEquals((await role.json()).error, "invalid_role");
});

Deno.test("yoga sender is ROMRx HQ and reply-to stays hello@romrx.io", () => {
  assert(src.includes('yoga: { host: "romrxyoga.com", from: "ROMRx <hello@romrx.io>" }'));
  assert(src.includes('const REPLY_TO = "hello@romrx.io";'));
  const m = buildEmail("yoga", "https://example/unsub");
  assert(!m.html.includes("\u2014") && !m.text.includes("\u2014"));
});
