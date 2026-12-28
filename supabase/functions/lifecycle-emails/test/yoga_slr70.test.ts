// Run: deno test --allow-read supabase/functions/lifecycle-emails/test/yoga_slr70.test.ts
// Decision 1 permanent lock (Jim, Dec 27 2026): hip flexion is always the Straight-Leg Raise, target 70 deg, never 120.
import { assertEquals } from "jsr:@std/assert@1";
import { JOINT_SCORE_TARGETS, HIP_FLEX_UNSCORED_FALLBACK } from "../../_shared/mobility/mobilityBands.ts";

Deno.test("lifecycle-emails scores hip flexion at the Straight-Leg Raise target 70", () => {
  assertEquals(JOINT_SCORE_TARGETS.hip_flex, 70);
  assertEquals(HIP_FLEX_UNSCORED_FALLBACK, false);
});

Deno.test("other lifecycle targets are unchanged", () => {
  assertEquals(JOINT_SCORE_TARGETS.hip_er, 23);
  assertEquals(JOINT_SCORE_TARGETS.hip_ir, 24);
  assertEquals(JOINT_SCORE_TARGETS.hip_abd, 40);
  assertEquals(JOINT_SCORE_TARGETS.shoulder_er, 85);
  assertEquals(JOINT_SCORE_TARGETS.shoulder_flex, 141);
  assertEquals(JOINT_SCORE_TARGETS.ankle_df, 6.1);
});
