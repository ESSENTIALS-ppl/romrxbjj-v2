// Kai features v4 (sha256 2989142d...) word for word (Grant, Nov 30 2026 3:26 PM ET). No network.
import { assert, assertEquals, assertStringIncludes } from "jsr:@std/assert@1";
import { buildEmail, COPY, COPY_SOURCE, VARIANTS } from "../source/email.ts";
import { POSTAL_LINE } from "../_shared/email_footer.ts";
import { updatesLinks } from "../_shared/updates_optout.ts";
import { type Deps, handle, SEND_CONFIRM, type Recipient } from "../source/handler.ts";

const MD = new URL("../copy/kai-features-update-email-v4.md", import.meta.url);
const hex = async (b: Uint8Array) => [...new Uint8Array(await crypto.subtle.digest("SHA-256", b as BufferSource))].map((x) => x.toString(16).padStart(2, "0")).join("");

Deno.test("the committed Kai v4 file is the exact file (sha256 2989142d...)", async () => {
  assertEquals(await hex(await Deno.readFile(MD)), COPY_SOURCE.sha256);
  assertEquals(COPY_SOURCE.sha256, "2989142dde485321a976d9e40bf27410cf99799d6b4006d2d75215e453812a80");
});

Deno.test("copy_v4.ts equals the .md word for word (subject, preview, 3 bodies, footer)", async () => {
  const s = await Deno.readTextFile(MD);
  assertEquals(COPY.subject, s.match(/^Subject \(all\): (.+)$/m)![1]);
  assertEquals(COPY.preview, s.match(/^Preview \(all\): (.+)$/m)![1]);
  for (const v of VARIANTS) assertEquals(COPY.bodies[v], s.match(new RegExp(`<!-- BODY START ${v} -->\\n([\\s\\S]*?)\\n<!-- BODY END ${v} -->`))![1], v);
  assertEquals([...COPY.footer], s.split("## Footer (all variants)\n")[1].split("\n---")[0].replace(/^\n+|\n+$/g, "").split("\n"));
  assertEquals(COPY.subject, "New in ROMRx: reminders that find you");
  assertEquals(COPY.preview, "Pick a time in Settings so your plan days and retests don't slip by.");
});

const TOKEN = "eyJ1IjoiYSIsInMiOiJ1cGRhdGVzIn0.c2ln";
Deno.test("each variant: text = Kai body (first name filled) + Kai footer with the token link; html carries every line", () => {
  for (const v of VARIANTS) {
    const b = buildEmail(v, "Alex Rider", updatesLinks(TOKEN), POSTAL_LINE);
    const want = COPY.bodies[v].replace("{first_name}", "Alex") + "\n\n" + COPY.footer.join("\n").replace("{token}", TOKEN);
    assertEquals(b.text, want, v);
    assertStringIncludes(b.html, `href="https://romrx.io/app/unsubscribe?t=${TOKEN}"`);
    assertStringIncludes(b.html, `href="https://romrx.io/app/dashboard/settings"`);
    assertStringIncludes(b.html, `href="https://romrx.io/legal"`);
    assertStringIncludes(b.html, POSTAL_LINE);
    assertEquals(b.headers["List-Unsubscribe"], `<https://cqzvqzwwevnflinxgnpp.supabase.co/functions/v1/unsubscribe?t=${TOKEN}&b=base>`);
    assertEquals(b.headers["List-Unsubscribe-Post"], "List-Unsubscribe=One-Click");
    const plain = b.html.replace(/<[^>]+>/g, "").replace(/&#39;|&apos;/g, "'").replace(/&amp;/g, "&");
    for (const line of want.split("\n").filter(Boolean)) assertStringIncludes(plain, line.replace(/^- /, ""), `${v}: ${line}`);
    assert(!/[\u2013\u2014]/.test(b.html + b.text) && !/coach/i.test(b.html + b.text) && !b.text.includes("{"), v);
  }
});

Deno.test("trailing comma and period stay outside links; mailto for hello@", () => {
  const b = buildEmail("U2", null, updatesLinks(TOKEN), POSTAL_LINE);
  assertStringIncludes(b.html, `<a href="https://romrx.io/app/dashboard/settings" style="color:#008080;">https://romrx.io/app/dashboard/settings</a>, or email <a href="mailto:hello@romrx.io"`);
  assertStringIncludes(b.text, "Hi there,");
});

Deno.test("handler: picks the variant per person, reports counts by variant, skips no_variant", async () => {
  const id = (n: number) => `${String(n).padStart(8, "a")}-1111-4111-8111-111111111111`;
  const rec = (n: number, variant: string | null): Recipient => ({ user_id: id(n), email: "user@example.com", full_name: "Alex", marketing_opt_out: false, updates_opt_out: false, variant });
  const sent: Array<{ text: string }> = [];
  const d: Deps = {
    env: (k) => ({ FEATURES_UPDATE_SEND: "on", UNSUBSCRIBE_HMAC_SECRET: "s".repeat(40) } as Record<string, string>)[k],
    cronOk: () => Promise.resolve(true), load: () => Promise.resolve([rec(1, "U1"), rec(2, "U2"), rec(3, "U3"), rec(4, null), rec(5, "U9")]),
    isTest: () => Promise.resolve(false), deletionRequested: () => Promise.resolve(false), claim: () => Promise.resolve(true), release: () => Promise.resolve(),
    send: (p) => { sent.push(p); return Promise.resolve(true); }, sleep: () => Promise.resolve(),
  };
  const dry = await (await handle(new Request("https://x.test/f", { method: "POST", body: "{}" }), d)).json();
  assertEquals(dry.by_variant, { U1: 1, U2: 1, U3: 1 }); assertEquals(dry.skipped, { no_variant: 2 }); assertEquals(dry.blockers, ["no_send_body"]);
  const r = await (await handle(new Request("https://x.test/f", { method: "POST", body: JSON.stringify({ send: SEND_CONFIRM }) }), d)).json();
  assertEquals(r.results, { sent: 3, already: 0, failed: 0 });
  assertStringIncludes(sent[0].text, "The most useful one"); assertStringIncludes(sent[1].text, "charged to your card on March 1, 2027"); assertStringIncludes(sent[2].text, "A free assessment");
});
