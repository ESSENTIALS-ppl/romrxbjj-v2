// features-update-email copy and HTML (Nov 30 2026). BUILD ONLY. Nothing has been sent.
// ALL WORDS BELOW ARE PLACEHOLDERS pending Kai's draft, Vera's text check and Jim's yes. COPY_READY stays false until then,
// and the handler refuses to send while it is false. Same layout, sender, footer and one-click headers as lifecycle-emails (Base brand).
// No scores, no tracking pixels, no click-tracked links, no em dashes.
export const ROMRX_SENDER = { from: "ROMRx <hello@romrx.io>", replyTo: "hello@romrx.io" } as const;
export const APP_BASE = "https://romrx.io/app";

/** Flip to true ONLY in the commit that carries Jim's approved text. */
export const COPY_READY = false;
export const COPY = {
  subject: "{{SUBJECT: pending Kai draft}}",
  preheader: "{{PREHEADER: pending Kai draft}}",
  lines: ["{{BODY LINE 1: pending Kai draft}}", "{{BODY LINE 2: pending Kai draft}}"],
  button: "Open ROMRx",
  path: "/dashboard/my-protocol",
  why: "{{WHY LINE: You're getting this because you have a ROMRx account. NEEDS STACY}}",
  off: "{{OFF LINK: Unsubscribe from update emails. NEEDS STACY}}",
  offNote: "{{OFF NOTE: This does not turn off your reminders. NEEDS STACY; true only with the updates scope}}",
} as const;

export const esc = (s: string) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
export function firstName(full: string | null | undefined): string {
  const f = (full ?? "").trim().split(/\s+/)[0] ?? "";
  return f.length > 0 && f.length <= 40 ? f : "there";
}

export interface Built { subject: string; html: string; text: string; headers: Record<string, string>; }
/** links.off = visible footer link (romrx.io confirm page with ?t=); links.oneClick = unsubscribe function URL for List-Unsubscribe. */
export function buildEmail(fullName: string | null, links: { off: string; oneClick: string; headers: Record<string, string> }, postalLine: string, copy = COPY): Built {
  const open = `${APP_BASE}${copy.path}`;
  const hello = `Hi ${esc(firstName(fullName))},`;
  const html = `<!DOCTYPE html><html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"></head>
<body style="margin:0;padding:0;background:#f8fcfc;font-family:Inter,system-ui,sans-serif;">
<div style="display:none;max-height:0;overflow:hidden;">${esc(copy.preheader)}</div>
<div style="max-width:600px;margin:0 auto;padding:32px 24px;">
  <div style="margin-bottom:24px;"><span style="font-family:Georgia,serif;font-size:22px;font-weight:700;color:#1a2e2e;">ROMRx</span></div>
  <div style="background:#fff;border-radius:12px;border:1px solid #cde0e0;padding:32px;">
    <p style="font-size:14px;color:#1a2e2e;line-height:1.7;margin:0 0 12px;">${hello}</p>
${copy.lines.map((l) => `    <p style="font-size:14px;color:#1a2e2e;line-height:1.7;margin:0 0 12px;">${esc(l)}</p>`).join("\n")}
    <a href="${esc(open)}" style="display:inline-block;background:#1a2e2e;color:#fff;text-decoration:none;padding:12px 24px;border-radius:10px;font-size:13px;font-weight:600;margin-top:8px;">${esc(copy.button)}</a>
    <p style="font-size:12px;color:#5a7070;margin-top:24px;line-height:1.6;">${esc(copy.why)} <a href="${esc(links.off)}" style="color:#008080;">${esc(copy.off)}</a> ${esc(copy.offNote)}</p>
  </div>
  <p style="font-size:11px;color:#5a7070;text-align:center;margin-top:20px;">${esc(postalLine)}<br /><a href="mailto:${esc(ROMRX_SENDER.replyTo)}" style="color:#008080;">${esc(ROMRX_SENDER.replyTo)}</a></p>
</div></body></html>`;
  const text = [hello.replace(/&amp;/g, "&"), "", ...copy.lines, "", `${copy.button}: ${open}`, "", `${copy.why} ${copy.off}: ${links.off}`, copy.offNote, "", postalLine, ROMRX_SENDER.replyTo].join("\n");
  return {
    subject: copy.subject, html, text,
    // RFC 8058 one-click, exactly as lifecycle-emails: the header URL takes a POST only; signed scoped token, no email address.
    headers: { ...links.headers },
  };
}
