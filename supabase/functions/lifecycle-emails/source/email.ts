// lifecycle-emails copy and HTML (FG-09/10/11). ALL USER-FACING WORDS BELOW ARE STACY'S DRAFTS (STACY-FG-PRIORITY-CRITERIA
// section 5) AND ARE "NEEDS JIM WORDING / Stacy clearance needed" until Jim approves them. Nothing here has been sent.
// No scores, joint names or mood words in subject or preheader. No tracking pixels. No click-tracked links. No em dashes.
import type { Due, Kind } from "./logic.ts";
import { SCORE_LABEL } from "./score.ts";
import { footerHtml, footerText, PREFS_FOOTER_TEXT } from "./footer.ts";

/** P1-08: the one Base lifecycle sender, used for every email kind a Base user gets. Sport-pack brands keep their own senders. */
export const ROMRX_SENDER = { from: "ROMRx <hello@romrx.io>", replyTo: "hello@romrx.io" } as const;
export interface Brand { key: "bjj" | "bodybuilding" | "base"; name: string; from: string; replyTo: string; appBase: string; settingsPath: string; }
export const BRANDS: Record<string, Brand> = {
  bjj: { key: "bjj", name: "ROMRxBJJ", from: "Jim Scott <jim@romrxbjj.com>", replyTo: "jim@romrxbjj.com", appBase: "https://romrxbjj.com", settingsPath: "/dashboard/settings" },
  bodybuilding: { key: "bodybuilding", name: "ROMRxBodybuilding", from: "Jim Scott <jim@romrxbodybuilding.com>", replyTo: "jim@romrxbodybuilding.com", appBase: "https://romrxbodybuilding.com", settingsPath: "/dashboard/settings" },
  // Base sender (P1-08): ROMRX_SENDER, per Stacy's cleared P1-08 and P1-16 words (From: ROMRx <hello@romrx.io>, Reply-To: hello@romrx.io).
  base: { key: "base", name: "ROMRx", from: ROMRX_SENDER.from, replyTo: ROMRX_SENDER.replyTo, appBase: "https://romrx.io/app", settingsPath: "/dashboard/settings" },
};
export function brandFor(sport: string | null | undefined): Brand {
  if (sport === "bodybuilding") return BRANDS.bodybuilding;
  if (sport === "bjj") return BRANDS.bjj;
  return BRANDS.base;
}

type StaticKind = "retest" | "protocol" | "digest";
export const COPY: Record<StaticKind, { subject: string; preheader: string; lines: (d: Due) => string[]; button: string; path: string; why: string; off: string }> = {
  retest: {
    subject: "Time for your ROMRx retest",
    preheader: "Your 6-week retest is ready when you are.", // v15 (Grant 2026-11-30 3:26 PM ET): was "Your 6-week check-in is ready when you are."
    lines: () => ["It has been about six weeks since your last ROMRx assessment. Your retest is ready whenever you are."],
    button: "Start my retest", path: "/onboarding/assessment",
    // v15: names the live Settings toggle ("Check reminders" = retest_reminders). Was "...Retest reminders is on in your settings." / "Turn off retest reminders".
    why: "You're getting this because Check reminders is on in your ROMRx settings.", off: "Turn off check reminders",
  },
  protocol: {
    subject: "Today is a protocol day",
    preheader: "Your ROMRx session is ready.",
    lines: () => ["Today is a protocol day on your ROMRx plan."],
    button: "Open today's session", path: "/dashboard/my-protocol",
    why: "You are getting this because Email reminders is on in your settings.", off: "Turn off protocol reminders",
  },
  digest: {
    subject: "Your ROMRx week",
    preheader: "Your week in ROMRx.",
    lines: (d) => {
      const x = d.digest!;
      // The number is the apps' /100 score and the label is the one the app shows (score.ts, one place). Delta is against the PREVIOUS assessment. NEEDS JIM WORDING (off).
      const trend = x.delta === null ? "" : x.delta > 0 ? `, up ${x.delta} since your previous assessment` : x.delta < 0 ? `, down ${Math.abs(x.delta)} since your previous assessment` : ", unchanged since your previous assessment";
      // P1-15: Stacy CLEAR (ruling 8ce215ca). Words byte-identical to the current previews.
      const extra: string[] = [];
      if (typeof x.sessions_this_week === "number") extra.push(`Sessions this week: ${x.sessions_this_week}.`);
      // Next-check words come from nextCheck() in logic.ts (one source, one label) via d.next_check_line.
      if (d.next_check_line) extra.push(d.next_check_line);
      return ["Here is your ROMRx week.", `${SCORE_LABEL[brandFor(d.active_sport).key]}: ${x.score}${trend}.`, `Current streak: ${x.streak} ${x.streak === 1 ? "day" : "days"}.`, ...extra];
    },
    button: "Open ROMRx", path: "/dashboard",
    why: "You are getting this because Weekly progress digest is on in your settings.", off: "Turn off the weekly digest",
  },
};
export const ALL_OFF_TEXT = "Turn off all ROMRx emails except account and billing notices"; // NEEDS JIM WORDING (Stacy checklist item, 7704(a)(3)(B))

const esc = (s: string) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");

export const QUICK_CHECK_PATH = "/dashboard/quick-check"; // must match Jules P1-06 route

export interface CopySpec {
  subject: string; preheader: string; lines: string[]; button: string; path: string;
  why: string; off: string; afterButton?: string[]; sentTo: boolean;
}

/** Stacy P1-16 final words, used exactly. Jim wording yes still required before any send.
 *  Stacy P1-08 day 7 / day 14 A+B words, used exactly. */
export function copyFor(d: Due, brand?: Brand): CopySpec {
  if (d.kind === "check7") {
    const retest = d.retest_date ? `Your full retest is still at 6 weeks, on ${d.retest_date}.` : "Your full retest is still at 6 weeks.";
    return {
      subject: "Your ROMRx quick check is ready",
      preheader: "See your day 1 results next to today's.",
      lines: [
        "It has been a week since your ROMRx assessment. Your quick check is ready.",
        "It re-measures 1 or 2 of your focus areas and shows them next to your day 1 results.",
        retest,
      ],
      button: "Start my quick check", path: QUICK_CHECK_PATH,
      why: "You're getting this because Check reminders is on in your ROMRx settings.",
      off: "Turn off check reminders", sentTo: true,
    };
  }
  if (d.kind === "check14" && d.quick_check_done) {
    const next = d.next_check_date ? `Your next check: ${d.next_check_date}` : null;
    return {
      subject: "Two weeks of ROMRx",
      preheader: "Your next check date is set.",
      lines: [
        "You did your quick check. Nice work.",
        ...(next ? [next] : []),
        "Until then, your plan is ready each day in the app.",
      ],
      button: "Open today's session", path: "/dashboard/my-protocol",
      why: "You're getting this because Check reminders is on in your ROMRx settings.",
      off: "Turn off check reminders", sentTo: true,
    };
  }
  if (d.kind === "check14") {
    const retest = d.retest_date ? `Your full retest is on ${d.retest_date}.` : "Your full retest is still at 6 weeks.";
    return {
      subject: "Your quick check is waiting",
      preheader: "Two weeks in. See where you are now.",
      lines: [
        "It has been two weeks since your ROMRx assessment. Your quick check is ready when you are.",
        "It shows your day 1 results next to today's for 1 or 2 of your focus areas.",
        retest,
      ],
      button: "Start my quick check", path: QUICK_CHECK_PATH,
      why: "You're getting this because Check reminders is on in your ROMRx settings.",
      off: "Turn off check reminders", sentTo: true,
    };
  }
  if (d.kind === "lapsed") {
    // v15: buildEmail renders lapsed with buildLapsedV15 (Grant rewrites v1). This spec mirrors its words for callers of copyFor.
    void brand;
    return {
      subject: LAPSED_V15.subject, preheader: LAPSED_V15.preheader, lines: [...LAPSED_V15.lines],
      button: LAPSED_V15.button, path: LAPSED_V15.path, why: "", off: PREFS_FOOTER_TEXT, sentTo: false,
    };
  }
  const c = COPY[d.kind as StaticKind];
  return { subject: c.subject, preheader: c.preheader, lines: c.lines(d), button: c.button, path: c.path, why: c.why, off: c.off, sentTo: false };
}

export interface Built { subject: string; html: string; text: string; headers: Record<string, string>; }

/** v15 lapsed email (Grant rewrites v1, /workspace/research/auto-emails/grant-rewrites-v1.md sha256 ef8908f8..., EMAIL 2), word for word.
 *  No settings line, no next-check line. Footer (Jim 3:43 PM / Grant 3:48 PM ET): footer.ts, one link with the lapsed-scope token, then the postal line.
 *  Links use the brand's own site (base romrx.io/app, bjj romrxbjj.com, bodybuilding romrxbodybuilding.com). NOT SENT until Jim approves. */
export const LAPSED_V15 = {
  subject: "Your ROMRx plan is still here",
  preheader: "Your spot is saved. Jump back in today.",
  lines: ["Good news: your plan saved your spot. Today's session is ready and waiting, and today is a great day to jump back in."],
  button: "Open today's session", path: "/dashboard/my-protocol",
  signoff: ["We're cheering you on.", "The ROMRx team"],
} as const;
export function buildLapsedV15(d: Due, brand: Brand, links: { offKind: string; offAll: string; oneClick: string }, postalLine: string): Built {
  const c = LAPSED_V15;
  const open = `${brand.appBase}${c.path}`;
  const hello = `Hi ${d.first_name},`;
  const P = (h: string) => `    <p style="font-size:14px;color:#1a2e2e;line-height:1.7;margin:0 0 12px;">${h}</p>`;
  const html = `<!DOCTYPE html><html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"></head>
<body style="margin:0;padding:0;background:#f8fcfc;font-family:Inter,system-ui,sans-serif;">
<div style="display:none;max-height:0;overflow:hidden;">${esc(c.preheader)}</div>
<div style="max-width:600px;margin:0 auto;padding:32px 24px;">
  <div style="margin-bottom:24px;"><span style="font-family:Georgia,serif;font-size:22px;font-weight:700;color:#1a2e2e;">${esc(brand.name)}</span></div>
  <div style="background:#fff;border-radius:12px;border:1px solid #cde0e0;padding:32px;">
${P(esc(hello))}
${c.lines.map((l) => P(esc(l))).join("\n")}
    <a href="${esc(open)}" style="display:inline-block;background:#1a2e2e;color:#fff;text-decoration:none;padding:12px 24px;border-radius:10px;font-size:13px;font-weight:600;margin:8px 0 16px;">${esc(c.button)}</a>
${P(c.signoff.map(esc).join("<br />"))}
  </div>
  ${footerHtml(links.offKind, postalLine)}
</div></body></html>`;
  const text = [hello, "", ...c.lines, "", `${c.button}: ${open}`, "", ...c.signoff, "", ...footerText(links.offKind, postalLine)].join("\n");
  return { subject: c.subject, html, text, headers: { "List-Unsubscribe": `<${links.oneClick}>`, "List-Unsubscribe-Post": "List-Unsubscribe=One-Click" } };
}

export function buildEmail(d: Due, brand: Brand, links: { offKind: string; offAll: string; oneClick: string }, postalLine: string): Built {
  if (d.kind === "lapsed") return buildLapsedV15(d, brand, links, postalLine); // v15 words (Grant rewrites v1, EMAIL 2)
  const c = copyFor(d, brand);
  // v15 (Jim 3:43 PM / Grant 3:48 PM ET): the retest gets the one short footer (footer.ts). Other kinds keep the v14 footer.
  const shortFooter = d.kind === "retest";
  const open = `${brand.appBase}${c.path}`;
  const hello = `Hi ${esc(d.first_name)},`;
  const after = (c.afterButton ?? []).map((l) => `    <p style="font-size:12px;color:#5a7070;margin-top:16px;line-height:1.6;">${esc(l)}</p>`).join("\n");
  const sentTo = c.sentTo ? `This message was sent to ${d.email}.` : "";
  const html = `<!DOCTYPE html><html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"></head>
<body style="margin:0;padding:0;background:#f8fcfc;font-family:Inter,system-ui,sans-serif;">
<div style="display:none;max-height:0;overflow:hidden;">${esc(c.preheader)}</div>
<div style="max-width:600px;margin:0 auto;padding:32px 24px;">
  <div style="margin-bottom:24px;"><span style="font-family:Georgia,serif;font-size:22px;font-weight:700;color:#1a2e2e;">${esc(brand.name)}</span></div>
  <div style="background:#fff;border-radius:12px;border:1px solid #cde0e0;padding:32px;">
    <p style="font-size:14px;color:#1a2e2e;line-height:1.7;margin:0 0 12px;">${hello}</p>
${c.lines.map((l) => `    <p style="font-size:14px;color:#1a2e2e;line-height:1.7;margin:0 0 12px;">${esc(l)}</p>`).join("\n")}
    <a href="${esc(open)}" style="display:inline-block;background:#1a2e2e;color:#fff;text-decoration:none;padding:12px 24px;border-radius:10px;font-size:13px;font-weight:600;margin-top:8px;">${esc(c.button)}</a>${after ? "\n" + after : ""}
${shortFooter ? "  </div>\n  " + footerHtml(links.offKind, postalLine) : `    <p style="font-size:12px;color:#5a7070;margin-top:24px;line-height:1.6;">${esc(c.why)} <a href="${esc(links.offKind)}" style="color:#008080;">${esc(c.off)}</a></p>
    <p style="font-size:12px;color:#5a7070;line-height:1.6;"><a href="${esc(links.offAll)}" style="color:#008080;">${esc(ALL_OFF_TEXT)}</a></p>
  </div>
  <p style="font-size:11px;color:#5a7070;text-align:center;margin-top:20px;">${esc(postalLine)}<br /><a href="mailto:${esc(brand.replyTo)}" style="color:#008080;">${esc(brand.replyTo)}</a>${c.sentTo ? `<br />${esc(sentTo)}` : ""}</p>`}
</div></body></html>`;
  const textParts = [hello.replace(/&amp;/g, "&"), "", ...c.lines, "", `${c.button}: ${open}`];
  if (c.afterButton?.length) textParts.push("", ...c.afterButton);
  if (shortFooter) textParts.push("", ...footerText(links.offKind, postalLine));
  else {
    textParts.push("", `${c.why} ${c.off}: ${links.offKind}`, `${ALL_OFF_TEXT}: ${links.offAll}`, "", postalLine);
    if (c.sentTo) textParts.push(brand.replyTo, sentTo);
  }
  const text = textParts.join("\n");
  return {
    subject: c.subject, html, text,
    // RFC 8058 one-click: the header URL takes a POST only (a GET to it redirects to the confirm page and applies nothing). Signed scoped token only, no email address.
    headers: { "List-Unsubscribe": `<${links.oneClick}>`, "List-Unsubscribe-Post": "List-Unsubscribe=One-Click" },
  };
}
