// One footer for the live retest, the live lapsed and catch-ups C1/C2 (Jim 3:43 PM ET; Grant approved the exact words 3:48 PM ET).
// "Unsubscribe or adjust email settings here" (the link is the whole phrase), then the postal line. Nothing else.
// For now the link carries each email's own token (retest: "retest", lapsed: "lapsed", C1/C2: "updates"). When the shared
// _shared/email_prefs.ts (mintPrefsToken / prefsUrl / PREFS_FOOTER_TEXT / prefsFooterHtml) lands, swap these for it: same words.
export const PREFS_FOOTER_TEXT = "Unsubscribe or adjust email settings here";
const esc = (s: string) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
export function footerHtml(url: string, postalLine: string): string {
  return `<p style="font-size:11px;color:#5a7070;text-align:center;margin-top:20px;line-height:1.6;"><a href="${esc(url)}" style="color:#008080;">${PREFS_FOOTER_TEXT}</a><br />${esc(postalLine)}</p>`;
}
export function footerText(url: string, postalLine: string): string[] {
  return [`${PREFS_FOOTER_TEXT} (${url})`, postalLine];
}
