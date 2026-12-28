// Run: node supabase/functions/ai-chat/test/yoga_prompt.test.mjs
// ROMRx +Yoga ROMBot: dedicated yoga prompt, never falls back to BJJ / bodybuilding / Base, no banned wording.
import assert from "node:assert/strict";
import fs from "node:fs";
import os from "node:os";
import path from "node:path";
import { pathToFileURL } from "node:url";

globalThis.Deno = { env: { get: () => undefined } };
const raw = fs.readFileSync(new URL("../handler.js", import.meta.url), "utf8");
const src = "const N = (...a) => globalThis.__createClient(...a);\n" + raw.replace(/^import .*$/gm, "");
const tmp = path.join(os.tmpdir(), `handler_yoga_${process.pid}.mjs`);
fs.writeFileSync(tmp, src);
const h = await import(pathToFileURL(tmp).href);
fs.unlinkSync(tmp);

const BANNED = /\b(athlete|athletes|athletic|bjj|jiu[- ]?jitsu|bodybuilding|bodybuilder|fighter|fighters|lifter|lifters|injury|injuries|impingement|rehab|rehabilitation|rehabilitate)\b/i;

// 1. Detection
assert.equal(h.isYogaRequest("yoga", null, "bjj"), true, "sport yoga wins over active_sport bjj");
assert.equal(h.isYogaRequest("YOGA ", null, null), true);
assert.equal(h.isYogaRequest(undefined, "https://romrxyoga.com", "bjj"), true, "yoga origin wins over active_sport bjj");
assert.equal(h.isYogaRequest("", "https://www.romrxyoga.com", "bodybuilding"), true);
assert.equal(h.isYogaRequest(undefined, "https://romrx.io", "yoga"), true, "active_sport yoga");
assert.equal(h.isYogaRequest("bjj", "https://romrxbjj.com", "bjj"), false);
assert.equal(h.isYogaRequest("bodybuilding", "https://romrxbodybuilding.com", "general"), false);
assert.equal(h.isYogaRequest(undefined, "https://romrx.io", "general"), false);
assert.equal(h.isYogaRequest(undefined, "https://romrxyoga.com.evil.example", "bjj"), false, "origin must match exactly");

// 2. Prompt content
const ctx = {
  full_name: "Maya R",
  joint_scores: [
    { joint_key: "hip_flex", left_value: 72, right_value: 70, score: 3 },
    { joint_key: "ankle_df", left_value: 10, right_value: 9, score: 2 },
  ],
  technique_summary: { green: 3, yellow: 2, red: 1 },
};
const p = h.CYoga(ctx);
assert.match(p, /ROMRx \+Yoga/);
assert.match(p, /Name: Maya/);
assert.match(p, /hip flexion: left 72 deg, right 70 deg/);
assert.match(p, /ankle mobility: left 10 cm, right 9 cm/);
assert.match(p, /Straight-Leg Raise/);
assert.match(p, /Base target is 70 deg/);
assert.match(p, /"Not rated"/);
assert.match(p, /24-hour Zone Fuel/);
assert.match(p, /Custom Zone Sweat/);
assert.match(p, /Never give generic calorie formulas/);
assert.doesNotMatch(p, /\bAthlete\b/);
assert.doesNotMatch(p, /GREEN|YELLOW|RED/);
assert.doesNotMatch(p, /120/);
assert.doesNotMatch(p, /Harris|Mifflin|TDEE|8 glasses/i);
assert.doesNotMatch(p, /\u2014/, "no em dash");
const leak = p.match(BANNED);
assert.equal(leak, null, `banned word in yoga prompt: ${leak && leak[0]}`);
// Jim Decision 1 (locked Dec 28, 2026): +Yoga calmer labels, exactly these four.
for (const label of ['"Meets reference"', '"Close"', '"Below reference"', '"Not rated"']) {
  assert.ok(p.includes(label), 'missing yoga label ' + label);
}
// Disallowed label sets never appear in the yoga prompt.
assert.doesNotMatch(p, /\bReady\b|\bDeveloping\b|\bAt Risk\b/);
assert.doesNotMatch(p, /\bIn range\b|\bBelow range\b/i);
assert.doesNotMatch(p, /\bUnrated\b/);
// Jim Decision 2: one overall label per pose from primary measured joints; skipped primary joint is Not rated.
assert.match(p, /1 overall label, based on the pose's primary measured joints/);
assert.match(p, /skipped in the Base assessment, the pose is "Not rated" and never "Meets reference"/);
// Jim Decision 3: six advanced straight-leg poses may use up to 90 deg Straight-Leg Raise.
assert.match(p, /up to 90 deg/);
for (const pose of ['Extended Hand-to-Big-Toe', 'Full Splits', 'Heron', 'Revolved Hand-to-Big-Toe', 'Full Boat', 'Staff']) {
  assert.ok(p.includes(pose), 'missing advanced pose ' + pose);
}

const empty = h.CYoga({});
assert.match(empty, /Name: there/);
assert.match(empty, /No measurements on file yet/);
assert.equal(empty.match(BANNED), null);
assert.doesNotMatch(empty, /\bReady\b|\bDeveloping\b|\bAt Risk\b|\bIn range\b|\bBelow range\b|\bUnrated\b/i);

// 3. Routing in source: yoga never goes through CSport, coach roster, or general knowledge rows.
assert.match(raw, /h = m === "yoga" \? CYoga\(ctx\) : C\(ctx, m\);/);
assert.match(raw, /if \(T === "coach" && !yogaReq\)/);
assert.match(raw, /m === "yoga" \? y\.filter\(\(_\) => _\.sport === "yoga"\)/);
// BJJ and bodybuilding prompts unchanged in shape.
assert.match(h.CSport({ full_name: null }, "bjj"), /Athlete Profile/);

console.log("yoga_prompt.test.mjs: all assertions passed");
