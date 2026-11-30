// Grant rewrite v5 (sha256 13dc6186...) word for word (Jim via Grant, Nov 30 2026 4:09 PM ET). No network.
import { assert, assertEquals, assertStringIncludes } from "jsr:@std/assert@1";
import { buildEmail, COPY, COPY_SOURCE, VARIANTS } from "../source/email.ts";
import { POSTAL_LINE } from "../_shared/email_footer.ts";
import { updatesLinks } from "../_shared/updates_optout.ts";
import { type Deps, handle, SEND_CONFIRM, type Recipient } from "../source/handler.ts";

const MD = new URL("../copy/features-update-email-grant-v5.md", import.meta.url);
const hex = async (b: Uint8Array) => [...new Uint8Array(await crypto.subtle.digest("SHA-256", b as BufferSource))].map((x) => x.toString(16).padStart(2, "0")).join("");

Deno.test("the committed Grant v5 file is the exact file (sha256 13dc6186...)", async () => {
  assertEquals(await hex(await Deno.readFile(MD)), COPY_SOURCE.sha256);
  assertEquals(COPY_SOURCE.sha256, "13dc61860bd916d576382c355e0ddc3ed3b6dd169ff739497c7e724b7751d967");
});

Deno.test("copy_grant_v5.ts equals the .md word for word (subject, preview, 3 bodies, footer)", async () => {
  const s = await Deno.readTextFile(MD);
  assertEquals(COPY.subject, s.match(/^Subject \(all\): (.+)$/m)![1]);
  assertEquals(COPY.preview, s.match(/^Preview \(all\): (.+)$/m)![1]);
  for (const v of VARIANTS) assertEquals(COPY.bodies[v], s.match(new RegExp(`<!-- BODY START ${v} -->\\n([\\s\\S]*?)\\n<!-- BODY END ${v} -->`))![1], v);
  assertEquals([...COPY.footer], s.split("## Footer (all variants)\n")[1].split("\n---")[0].replace(/^\n+|\n+$/g, "").split("\n"));
  assertEquals(COPY.subject, "New in ROMRx: reminders that find you");
  assertEquals(COPY.preview, "Plus a fresh look at your progress in My Body.");
});

const TOKEN = "eyJ1IjoiYSIsInMiOiJ1cGRhdGVzIn0.c2ln";
Deno.test("each variant: text = Kai body (first name filled) + Kai footer with the token link; html carries every line", () => {
  for (const v of VARIANTS) {
    const b = buildEmail(v, "Alex Rider", updatesLinks(TOKEN), POSTAL_LINE);
    const want = COPY.bodies[v].replace("{first_name}", "Alex") + "\n\n" + COPY.footer.join("\n").replace("{token}", TOKEN);
    assertEquals(b.text, want, v);
    assertStringIncludes(b.html, `<a href="https://romrx.io/app/unsubscribe?t=${TOKEN}" style="color:#008080;">Unsubscribe or adjust email settings here</a>`);
    assertStringIncludes(b.html, `href="https://romrx.io/app/dashboard/settings"`);
    assertStringIncludes(b.html, POSTAL_LINE);
    assertEquals(b.headers["List-Unsubscribe"], `<https://cqzvqzwwevnflinxgnpp.supabase.co/functions/v1/unsubscribe?t=${TOKEN}&b=base>`);
    assertEquals(b.headers["List-Unsubscribe-Post"], "List-Unsubscribe=One-Click");
    const plain = b.html.replace(/<[^>]+>/g, "").replace(/&#39;|&apos;/g, "'").replace(/&amp;/g, "&");
    for (const line of want.split("\n").filter(Boolean)) assertStringIncludes(plain, line.replace(/^- /, "").replace(/ \(https:\/\/[^)]+\)$/, ""), `${v}: ${line}`);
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
    send: (p) => { sent.push(p); return Promise.resolve(true); }, sleep: () => Promise.resolve(), copyReadyForTest: true,
  };
  const dry = await (await handle(new Request("https://x.test/f", { method: "POST", body: "{}" }), d)).json();
  assertEquals(dry.by_variant, { U1: 1, U2: 1, U3: 1 }); assertEquals(dry.skipped, { no_variant: 2 }); assertEquals(dry.blockers, ["no_send_body"]);
  const r = await (await handle(new Request("https://x.test/f", { method: "POST", body: JSON.stringify({ send: SEND_CONFIRM }) }), d)).json();
  assertEquals(r.results, { sent: 3, already: 0, failed: 0 });
  assertStringIncludes(sent[0].text, "We've been busy!"); assertStringIncludes(sent[1].text, "Then $60, billed annually starting March 1, 2027, until you cancel."); assertStringIncludes(sent[2].text, "Your free assessment gave you your results.");
});

Deno.test("Grant 3:44 and 3:48 PM ET fixes are in, word for word", () => {
  const PH = "- Phone notifications: plan day and retest nudges, right on your phone. On iPhone, add ROMRx to your home screen first.";
  const LIVE = "ROMRx Base is free until March 1, 2027, our beta launch trial period. Then $60, billed annually starting March 1, 2027, until you cancel.";
  const CANCEL = " Cancel online anytime in Settings at https://romrx.io/app/dashboard/settings, or email hello@romrx.io.";
  const CTA = "Turn on plan day emails: https://romrx.io/app/dashboard/settings";
  for (const v of ["U1", "U2"] as const) { assertStringIncludes(COPY.bodies[v], PH); assertStringIncludes(COPY.bodies[v], CTA); assert(!COPY.bodies[v].includes("https://romrx.io/app\n") && !/romrx\.io\/app(\s|$)/.test(COPY.bodies[v]), v); }
  assertStringIncludes(COPY.bodies.U2, `${LIVE}${CANCEL}\n\n${CTA}`);
  assertEquals(COPY.bodies.U2, COPY.bodies.U1.replace(CTA, `${LIVE}${CANCEL}\n\n${CTA}`));
  assertStringIncludes(COPY.bodies.U3, `You add a card when you unlock ROMRx Base. ${LIVE}${CANCEL}`);
  assertEquals([...COPY.footer], ["Unsubscribe or adjust email settings here (https://romrx.io/app/unsubscribe?t={token})", POSTAL_LINE]);
  for (const v of VARIANTS) assert(!/already on|the same nudges|to the card you add/.test(COPY.bodies[v]), v);
});

Deno.test("3:48 PM ET footer: identical in U1/U2/U3, whole phrase is the updates-only link, then the postal line; one-click headers kept", () => {
  const foots = VARIANTS.map((v) => {
    const b = buildEmail(v, "Alex", updatesLinks(TOKEN), POSTAL_LINE);
    assertEquals(b.headers["List-Unsubscribe-Post"], "List-Unsubscribe=One-Click");
    assertStringIncludes(b.headers["List-Unsubscribe"], `unsubscribe?t=${TOKEN}&b=base`);
    assert(b.text.endsWith(`\n\nUnsubscribe or adjust email settings here (https://romrx.io/app/unsubscribe?t=${TOKEN})\n${POSTAL_LINE}`), v);
    return b.html.slice(b.html.indexOf('<p style="font-size:11px'));
  });
  assertEquals(new Set(foots).size, 1);
  assertStringIncludes(foots[0], `<a href="https://romrx.io/app/unsubscribe?t=${TOKEN}" style="color:#008080;">Unsubscribe or adjust email settings here</a><br />${POSTAL_LINE}</p>`);
});

Deno.test("Jim 4:09 PM ET: U2 and U3 price lines word for word in text and HTML; U1 has no price line; no 'every year after'", () => {
  const U2 = "ROMRx Base is free until March 1, 2027, our beta launch trial period. Then $60, billed annually starting March 1, 2027, until you cancel. Cancel online anytime in Settings at https://romrx.io/app/dashboard/settings, or email hello@romrx.io.";
  const U3 = "You add a card when you unlock ROMRx Base. " + U2;
  assertStringIncludes(COPY.bodies.U2, `\n\n${U2}\n\n`);
  assertStringIncludes(COPY.bodies.U3, `\n\n${U3}\n\n`);
  assert(!COPY.bodies.U1.includes("$60") && !COPY.bodies.U1.includes("billed"));
  for (const v of ["U2", "U3"] as const) {
    const b = buildEmail(v, "Alex", updatesLinks(TOKEN), POSTAL_LINE);
    assertStringIncludes(b.text, v === "U2" ? U2 : U3);
    const plain = b.html.replace(/<[^>]+>/g, "").replace(/&#39;|&apos;/g, "'").replace(/&amp;/g, "&");
    assertStringIncludes(plain, v === "U2" ? U2 : U3);
  }
  for (const v of VARIANTS) {
    const b = buildEmail(v, "Alex", updatesLinks(TOKEN), POSTAL_LINE);
    assert(!/every year after|a year, charged/i.test(COPY.bodies[v] + b.text + b.html), v);
  }
});
