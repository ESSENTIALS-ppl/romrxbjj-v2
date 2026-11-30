// Run: node supabase/functions/ai-chat/test/base_directions_20261130.test.mjs
// Nov 30 2026 (Jim 5:11 PM ET via Grant): ROMBot reads the new Base directions; the BJJ text stays unchanged.
// ROMBot's exercise lookup is rombot_context.protocol (handler: `.from("rombot_context")` -> C(ctx, sport) -> formatProtocol).
// The UNAPPLIED migration supabase/unapplied/20261130230000_base_exercise_directions.sql points that view at the Base
// copy for Base assessments only, so the edge function code needs NO change. This test feeds the view output, read
// from a local PG 17 copy before and after the migration (fixtures/base-directions-rombot-context-20261130.json), through
// the LIVE prompt builder (v108-pin-20261130/handler.js = live ai-chat v109 code, sha256 21af75b8) and checks the exact
// lines ROMBot is given. No chat is sent; no account is touched.
import assert from "node:assert/strict";
import crypto from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { pathToFileURL } from "node:url";

globalThis.Deno = { env: { get: () => undefined } };
const here = new URL(".", import.meta.url);
const pin = fs.readFileSync(new URL("v108-pin-20261130/handler.js", here), "utf8");
assert.equal(crypto.createHash("sha256").update(pin).digest("hex").slice(0, 8), "21af75b8", "pin is the live v108 handler");
const stubs = "const isCrisisMessage=()=>false,isMoodQuestion=()=>false,loadMoodForAi=async()=>null,moodPromptBlock=()=>'',composeMoodReply=()=>'',stripMoodHistory=(x)=>x,isMoodTipRequest=()=>false,tipRequestReply=()=>'',MOOD_CONSENT_OFF_REPLY='',MOOD_NO_DATA_REPLY='',MOOD_ERROR_REPLY='',MOOD_PROVIDER_REPLY='';const mobilityScoreForAssessment=()=>null,mobilityRawScoreForAssessment=()=>null,bodyScoreChange=()=>null,gateAssessment=(a)=>a,gateJointScores=(x)=>x,setHipFlexScoredAtMs=()=>{};const N=()=>({});\n";
const tmp = path.join(os.tmpdir(), `handler_base_directions_${process.pid}.mjs`);
fs.writeFileSync(tmp, stubs + pin.replace(/^import .*$/gm, ""));
const h = await import(pathToFileURL(tmp).href);
fs.unlinkSync(tmp);

const fx = JSON.parse(fs.readFileSync(new URL("fixtures/base-directions-rombot-context-20261130.json", here), "utf8"));
const staging = JSON.parse(fs.readFileSync(new URL("../../../staging/exercise-directions-20261130/base-directions-staging-20261130-v2.json", here), "utf8"));
const ov = new Map(staging.rows.filter((r) => r.text_override).map((r) => [r.exercise_id, r]));
const ctx = (protocol) => ({ full_name: "Test", protocol, worst_joints: [], joint_scores: [], saved_game_plans: [] });
const sha = (s) => crypto.createHash("sha256").update(s).digest("hex");
let n = 0;
const t = (name, fn) => { fn(); n++; console.log("ok", name); };

const baseBefore = h.CBase(ctx(fx.base_before)), baseAfter = h.CBase(ctx(fx.base_after));
const bjjBefore = h.CSport(ctx(fx.bjj_before), "bjj"), bjjAfter = h.CSport(ctx(fx.bjj_after), "bjj");

t("BJJ: protocol input identical before and after (same shared text)", () => {
  assert.equal(JSON.stringify(fx.bjj_before), JSON.stringify(fx.bjj_after));
});
t("BJJ: the whole sport prompt is byte-identical (sha256 equal)", () => {
  assert.equal(sha(bjjBefore), sha(bjjAfter));
});
t("BJJ: still the shared (old) cue text", () => {
  const mck = fx.bjj_after.find((r) => r.exercise.startsWith("McKenzie"));
  assert.ok(bjjAfter.includes(mck.cue));
  assert.ok(!bjjAfter.includes("1. Lie face down with your hands under your shoulders."));
});
t("Base: every protocol move carries the Base copy where one exists, shared text otherwise", () => {
  fx.base_after.forEach((r, i) => {
    const o = ov.get(fx.moves[i]);
    if (o) {
      assert.equal(r.cue, o.coaching_cue.replace(/\s*[\u2014\u2013]\s*/g, ", "), fx.moves[i]);
      assert.equal(r.reps, o.reps == null ? null : o.reps.replace(/\s*[\u2014\u2013]\s*/g, ", "), fx.moves[i]);
      assert.equal(r.sets, o.sets, fx.moves[i]);
    } else {
      assert.equal(JSON.stringify(r), JSON.stringify(fx.base_before[i]), `fallback ${fx.moves[i]}`);
    }
  });
});
t("Base: the prompt ROMBot gets has the new text (exact lines)", () => {
  assert.ok(baseAfter.includes("1. Lie face down with your hands under your shoulders.\n2. Keep your hips and legs relaxed on the floor.\n3. Press your chest up with your arms, then lower slowly."));
  assert.ok(baseAfter.includes("Purpose: A slow side tilt of the head against a light band."));
  assert.ok(baseAfter.includes("3. Turn your body a little forward or back to reach different angles."));
  assert.ok(!baseAfter.includes("10 reps per session daily (every 2 hrs if rehabbing)"));
  assert.notEqual(sha(baseBefore), sha(baseAfter));
});
t("Base: dose rule unchanged (rep lines say 3 sets of 10, timed lines keep their time)", () => {
  // Live v96d rule (Jim, ledger L997): rep lines always read "3 sets of 10", so the McKenzie dose words never reach ROMBot.
  assert.match(baseBefore, /McKenzie Press-Up \(Prone Press-Up\) - 3 sets of 10 \(/);
  assert.match(baseAfter, /McKenzie Press-Up \(Prone Press-Up\) - 3 sets of 10 \(/);
  assert.ok(!baseAfter.includes("can repeat every 2 hours"));
  assert.match(baseAfter, /TFL\/Lateral Hip Foam Roll - 60-90 sec each side \(/);
});
const lines = (s) => s.split("\n");
if (process.env.ROMBOT_PREVIEW_OUT) {
  const names = fx.base_after.map((r) => r.exercise);
  const md = ["# ROMBot exercise text, before and after (Base and BJJ), from the live v108 prompt builder", ""];
  const sec = (title, before, after) => { md.push(`## ${title}`, "", "BEFORE:", "```", before, "```", "AFTER:", "```", after, "```", ""); };
  const fmtBefore = h.CBase(ctx(fx.base_before)), fmtAfter = baseAfter;
  const grab = (prompt) => { const L = lines(prompt); const s = L.findIndex((l) => names.some((nm) => l.includes(`: ${nm} - `))); let e = L.findIndex((l, k) => k > s && /^Dose rule:/.test(l)); if (e < 0) e = L.findIndex((l, k) => k > s && l === "" && L[k + 1] !== undefined && /^[A-Z][^.]*:/.test(L[k + 1]) && !/^(Purpose|Steps|Stop|General)/.test(L[k + 1])); return L.slice(s, e < 0 ? undefined : e).join("\n").trimEnd(); };
  sec("Base user (assessment sport = general)", grab(fmtBefore), grab(fmtAfter));
  sec("BJJ user (assessment sport = bjj): identical", grab(bjjBefore), grab(bjjAfter));
  md.push(`sha256 BJJ prompt before ${sha(bjjBefore)}`, `sha256 BJJ prompt after  ${sha(bjjAfter)}`, `sha256 Base prompt before ${sha(fmtBefore)}`, `sha256 Base prompt after  ${sha(fmtAfter)}`, "");
  fs.writeFileSync(process.env.ROMBOT_PREVIEW_OUT, md.join("\n"));
}
console.log(`${n}/${n} passed`);
