// Run: node supabase/functions/ai-chat/test/base_dose_20261130_v4.test.mjs (v4 text: Jim 6:01 PM ET McKenzie "10 reps", Hip IR twin line)
// Grant 5:37 PM ET Nov 30 2026, BASE ONLY: Base ROMBot states each move's dose from the Base text and says "3 sets of 10"
// only when a move has no dose. BJJ's prompt stays byte-identical.
// BEFORE = pinned live handler (v108-pin-20261130, sha256 21af75b8 = live ai-chat v109 code) fed the live rombot_context.
// AFTER  = staged handler supabase/staged/ai-chat-base-dose-20261130 fed rombot_context after the UNAPPLIED migration
//          20261130230000 (both contexts read from a local PG 17 copy: fixtures/base-directions-rombot-context-20261130-v3.json).
// No chat is sent; no account is touched; nothing is deployed.
import assert from "node:assert/strict";
import crypto from "node:crypto";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { pathToFileURL } from "node:url";

globalThis.Deno = { env: { get: () => undefined } };
const here = new URL(".", import.meta.url);
const stubs = "const isCrisisMessage=()=>false,isMoodQuestion=()=>false,loadMoodForAi=async()=>null,moodPromptBlock=()=>'',composeMoodReply=()=>'',stripMoodHistory=(x)=>x,isMoodTipRequest=()=>false,tipRequestReply=()=>'',MOOD_CONSENT_OFF_REPLY='',MOOD_NO_DATA_REPLY='',MOOD_ERROR_REPLY='',MOOD_PROVIDER_REPLY='';const mobilityScoreForAssessment=()=>null,mobilityRawScoreForAssessment=()=>null,bodyScoreChange=()=>null,gateAssessment=(a)=>a,gateJointScores=(x)=>x,setHipFlexScoredAtMs=()=>{};const N=()=>({});\n";
const sha = (s) => crypto.createHash("sha256").update(s).digest("hex");
async function load(rel, tag) {
  const src = fs.readFileSync(new URL(rel, here), "utf8");
  const tmp = path.join(os.tmpdir(), `handler_${tag}_${process.pid}.mjs`);
  fs.writeFileSync(tmp, stubs + src.replace(/^import .*$/gm, ""));
  const h = await import(pathToFileURL(tmp).href);
  fs.unlinkSync(tmp);
  return { h, sha: sha(src) };
}
const live = await load("v108-pin-20261130/handler.js", "live");
const staged = await load("../../../staged/ai-chat-base-dose-20261130/source/ai-chat/handler.js", "staged");
assert.equal(live.sha.slice(0, 8), "21af75b8", "pin is the live v108 handler");
const fx = JSON.parse(fs.readFileSync(new URL("fixtures/base-directions-rombot-context-20261130-v3.json", here), "utf8"));
const st = JSON.parse(fs.readFileSync(new URL("../../../staging/exercise-directions-20261130/base-directions-staging-20261130-v4.json", here), "utf8"));
const ov = new Map(st.rows.filter((r) => r.text_override).map((r) => [r.exercise_id, r]));
const ctx = (protocol) => ({ full_name: "Test", protocol, worst_joints: [], joint_scores: [], saved_game_plans: [] });
const nd = (s) => (s == null ? s : s.replace(/\s*[\u2014\u2013]\s*/g, ", "));
const show = (sets, reps) => (sets && reps ? `${sets} sets x ${reps}` : reps ?? "");

const bjjBefore = live.h.CSport(ctx(fx.bjj_before), "bjj");
const bjjAfter = staged.h.CSport(ctx(fx.bjj_after), "bjj");
const baseBefore = live.h.CBase(ctx(fx.base_before));
const baseAfter = staged.h.CBase(ctx(fx.base_after));
let n = 0;
const t = (name, fn) => { fn(); n++; console.log("ok", name); };

t("BJJ prompt byte-identical: live handler + live context vs staged handler + migrated context (sha256)", () => assert.equal(sha(bjjAfter), sha(bjjBefore)));
t("BJJ prompt byte-identical with the same context through either handler", () => assert.equal(staged.h.CSport(ctx(fx.bjj_before), "bjj"), bjjBefore));
t("BJJ still uses the v96d rule (rep lines '3 sets of 10')", () => assert.match(bjjAfter, /McKenzie Press-Up \(Prone Press-Up\) - 3 sets of 10 \(/));
t("Base: every move states the Base dose word for word (Base app format), or '3 sets of 10' when it has no dose", () => {
  fx.base_after.forEach((r, i) => {
    const o = ov.get(fx.moves[i]);
    const dose = o ? show(o.sets, nd(o.reps)) : show(r.sets, r.reps);
    const want = dose !== "" ? dose : "3 sets of 10";
    assert.ok(baseAfter.includes(`: ${r.exercise} - ${want} (`), `${fx.moves[i].slice(0, 8)} ${want}`);
  });
});
t("Base: sample lines (McKenzie, Doorway Pec, neck card, Hip IR, Jefferson Curl, Cat-Cow)", () => {
  assert.ok(baseAfter.includes("McKenzie Press-Up (Prone Press-Up) - 10 reps ("));
  assert.ok(baseAfter.includes("Doorway Pec Stretch - 3-5 sets x 30 sec ("));
  assert.ok(baseAfter.includes("Banded Lateral Neck Flexion - 3 sets x 10 reps each side (Purpose: A slow side tilt of the head against a light band."));
  assert.ok(baseAfter.includes("Quadruped Band-Assisted Hip IR Mobilization - 10 reps each side (Start on your hands and knees with a band at one ankle, anchored to the side. Turn your foot out against the band so your hip turns in. Return slowly.\nSwitch sides.)"));
  assert.ok(baseAfter.includes("Seated Jefferson Curl (Bodyweight) - 3 sets x 5-8 slow reps ("));
  assert.ok(baseAfter.includes("Cat-Cow (Spinal Flexion/Extension) - 10-15 reps ("));
});
t("Base v4: McKenzie (both rows) say exactly '10 reps'; no 'every 2 hours' anywhere in the Base prompt", () => {
  assert.equal((baseAfter.match(/McKenzie Press-Up \(Prone Press-Up\) - 10 reps \(/g) || []).length, fx.base_after.filter((r) => r.exercise.startsWith("McKenzie")).length);
  assert.ok(!/every 2 h/i.test(baseAfter));
});
t("Base: fallback row with no Base text states its shared dose", () => assert.ok(baseAfter.includes("Calf Foam Roll - 30-60 sec per leg (")));
t("Base: '3 sets of 10' only when a move has no dose", () => {
  const p = staged.h.CBase(ctx([{ joint: "lumbar_flex", exercise: "X", sets: 3, reps: null, cue: "c" }, { joint: "lumbar_flex", exercise: "Y", sets: null, reps: "", cue: "c" }, { joint: "hip_er", exercise: "Z", sets: null, reps: "10-15 reps", cue: "c" }]));
  assert.ok(p.includes("X - 3 sets of 10 (c)") && p.includes("Y - 3 sets of 10 (c)") && p.includes("Z - 10-15 reps (c)"));
});
t("Base: new dose rule line replaces the old one; no other prompt line changed", () => {
  assert.ok(baseAfter.includes('Dose rule: quote each movement\'s dose exactly as written in its line above, word for word, including anything after a comma (for example "2-3 sets x 30 sec" or "3 sets x up to 5 reps, hold up to 5 sec each"). Do not shorten, round or reword it.'));
  assert.ok(!baseAfter.includes('Rep-based lines stay "3 sets of 10"'));
  const same = live.h.CBase(ctx(fx.base_after)).split("\n"), now = baseAfter.split("\n");
  const diff = now.filter((l, i) => l !== same[i]);
  for (const l of diff) assert.ok(/ - .* \(/.test(l) || l.startsWith("Dose rule:"), l);
});
if (process.env.ROMBOT_PREVIEW_OUT) {
  const lines = (s) => s.split("\n");
  const names = fx.base_after.map((r) => r.exercise);
  const grab = (prompt) => { const L = lines(prompt); const s = L.findIndex((l) => names.some((nm) => l.includes(`: ${nm} - `))); let e = L.findIndex((l, k) => k > s && /^Dose rule:/.test(l)); if (e >= 0) e++; else e = L.findIndex((l, k) => k > s && l === "" && L[k + 1] !== undefined && /^[A-Z][^.]*:/.test(L[k + 1]) && !/^(Purpose|Steps|Stop|General)/.test(L[k + 1])); return L.slice(s, e < 0 ? undefined : e).join("\n").trimEnd(); };
  const md = ["# ROMBot exercise text v2: before (live) and after (staged handler + migrated context), Base and BJJ", "",
    "BEFORE = live ai-chat code (pinned v108, sha256 21af75b8) + live rombot_context. AFTER = supabase/staged/ai-chat-base-dose-20261130 + rombot_context after migration 20261130230000. Local data only; no chats sent.", ""];
  const sec = (title, b, a) => md.push(`## ${title}`, "", "BEFORE:", "```", b, "```", "AFTER:", "```", a, "```", "");
  sec("Base user (assessment sport = general)", grab(baseBefore), grab(baseAfter));
  sec("BJJ user (assessment sport = bjj): byte-identical", grab(bjjBefore), grab(bjjAfter));
  md.push(`sha256 BJJ prompt before ${sha(bjjBefore)}`, `sha256 BJJ prompt after  ${sha(bjjAfter)}`, `sha256 Base prompt before ${sha(baseBefore)}`, `sha256 Base prompt after  ${sha(baseAfter)}`, `staged handler sha256 ${staged.sha}`, "");
  fs.writeFileSync(process.env.ROMBOT_PREVIEW_OUT, md.join("\n"));
}
console.log(`${n}/${n} passed`);
