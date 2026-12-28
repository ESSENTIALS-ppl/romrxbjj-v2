// Run: deno test --allow-read supabase/functions/stripe-webhook/test/yoga_webhook.test.ts
// Yoga staged 2026-12-27: webhook grants pending_sport yoga like bjj / bodybuilding, and yoga never gets the BJJ brand.
import { assert, assertEquals } from "jsr:@std/assert@1";
const src = Deno.readTextFileSync(new URL("../index.ts", import.meta.url));

Deno.test("pending_sport accepts yoga in both Base grant paths", () => {
  assertEquals(src.split("isPackSport(meta.pending_sport)").length - 1, 2);
  assert(!src.includes('meta.pending_sport === "bjj" || meta.pending_sport === "bodybuilding"'));
  assert(src.includes('const PACK_SPORTS: readonly string[] = ["bjj", "bodybuilding", "yoga"];'));
});

Deno.test("yoga brand is ROMRx +Yoga with reply-to hello@romrx.io, never the BJJ fallback", () => {
  const i = src.indexOf("const BRAND_YOGA: Brand = {");
  assert(i > 0);
  const block = src.slice(i, src.indexOf("};", i));
  assert(block.includes('name: "ROMRx +Yoga"'));
  assert(block.includes('replyTo: "hello@romrx.io"'));
  assert(!/bjj/i.test(block));
  assert(!block.includes("my-body"));
  assert(src.includes('if (sport === "yoga") return BRAND_YOGA;'));
  // Existing routing unchanged.
  assert(src.includes('if (sport === "bodybuilding") return BRANDS.bodybuilding;'));
});

Deno.test("no em dash added in webhook yoga block", () => {
  const i = src.indexOf("// Yoga staged 2026-12-27");
  const j = src.indexOf("function brandFor", i);
  assert(!src.slice(i, j).includes("\u2014"));
});
