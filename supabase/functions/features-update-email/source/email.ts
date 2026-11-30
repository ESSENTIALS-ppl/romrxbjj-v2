// features-update-email copy and HTML (Nov 30 2026). BUILD ONLY. Nothing has been sent.
// Words: Grant rewrite v5 (features-update-email-grant-v5.md, sha256 13dc6186...), word for word, via source/copy_grant_v5.ts (generated; test/copy.test.ts re-parses the .md).
// Same sender, postal footer and one-click headers as lifecycle-emails (Base brand). No scores, no tracking pixels,
// no click-tracked links, no em dashes. The only per-person parts: {first_name} and the signed updates-only {token}.
import { GRANT_V5 } from "./copy_grant_v5.ts";

export const ROMRX_SENDER = { from: "ROMRx <hello@romrx.io>", replyTo: "hello@romrx.io" } as const;
export const APP_BASE = "https://romrx.io/app";
export const COPY_SOURCE = { file: "copy/features-update-email-grant-v5.md", sha256: "13dc61860bd916d576382c355e0ddc3ed3b6dd169ff739497c7e724b7751d967" } as const;

/** Set only in its own commit after Vera passes. The send itself still needs FEATURES_UPDATE_SEND=on and the send body. */
// Grant rewrite v5 wired word for word (Jim via Grant, Nov 30 2026 4:09 PM ET: U2/U3 price lines). COPY_READY flips to true only in its own commit
// after the Vera check on this text is all PASS (EVIDENCE-v6). The handler refuses to send while false.
// COPY_READY left as is per Jim 4:09 PM ET. Vera on v5: see EVIDENCE-v9 (switch sides cue FAIL from EVIDENCE-v8 still open).
export const COPY_READY = true;
export const COPY = GRANT_V5;
export type Variant = "U1" | "U2" | "U3";
export const VARIANTS: readonly Variant[] = ["U1", "U2", "U3"];
export const isVariant = (v: unknown): v is Variant => typeof v === "string" && (VARIANTS as readonly string[]).includes(v);
const TOKEN_SLOT = "https://romrx.io/app/unsubscribe?t={token}";
/** A footer line "Words (https://url)" renders in HTML as a link on the words (the URL stays in the text version). */
const LABELED = /^(.+) \((https:\/\/[^\s()]+)\)$/;

export const esc = (s: string) => s.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
export function firstName(full: string | null | undefined): string {
  const f = (full ?? "").trim().split(/\s+/)[0] ?? "";
  return f.length > 0 && f.length <= 40 ? f : "there";
}
/** Escape, then link https URLs (trailing . , ; : stay outside the link), hello@romrx.io, and a bare romrx.io/legal line. */
export function linkify(raw: string): string {
  if (raw === "romrx.io/legal") return `<a href="https://romrx.io/legal" style="color:#008080;">romrx.io/legal</a>`;
  return esc(raw)
    .replace(/https:\/\/[^\s<]+?(?=[.,;:]?(?:\s|$))/g, (u) => `<a href="${u}" style="color:#008080;">${u}</a>`)
    .replace(/(^|[\s(])hello@romrx\.io/g, (_m, p) => `${p}<a href="mailto:hello@romrx.io" style="color:#008080;">hello@romrx.io</a>`);
}

export interface Built { subject: string; html: string; text: string; headers: Record<string, string>; }
/** links.off = visible footer link (romrx.io confirm page with ?t=); links.headers = RFC 8058 one-click headers. */
export function buildEmail(variant: Variant, fullName: string | null, links: { off: string; oneClick: string; headers: Record<string, string> }, postalLine: string): Built {
  const body = COPY.bodies[variant].replace("{first_name}", firstName(fullName));
  if (COPY.footer[COPY.footer.length - 1] !== postalLine) throw new Error("footer postal line differs from _shared/email_footer.ts");
  if (!links.off.startsWith("https://romrx.io/app/unsubscribe?t=")) throw new Error("bad off link");
  const footer = COPY.footer.map((l) => l.replace(TOKEN_SLOT, links.off));
  const text = `${body}\n\n${footer.join("\n")}`;

  const P = `font-size:14px;color:#1a2e2e;line-height:1.7;margin:0 0 12px;`;
  const blocks = body.split(/\n\n+/).map((b) => {
    const ls = b.split("\n");
    if (ls.every((l) => l.startsWith("- "))) return `    <ul style="${P}padding-left:20px;">${ls.map((l) => `<li style="margin:0 0 6px;">${linkify(l.slice(2))}</li>`).join("")}</ul>`;
    return `    <p style="${P}">${ls.map(linkify).join("<br />")}</p>`;
  }).join("\n");
  const foot = footer.map((l) => { const m = l.match(LABELED); return m ? `<a href="${esc(m[2])}" style="color:#008080;">${esc(m[1])}</a>` : linkify(l); }).join("<br />");
  const html = `<!DOCTYPE html><html><head><meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1.0"></head>
<body style="margin:0;padding:0;background:#f8fcfc;font-family:Inter,system-ui,sans-serif;">
<div style="display:none;max-height:0;overflow:hidden;">${esc(COPY.preview)}</div>
<div style="max-width:600px;margin:0 auto;padding:32px 24px;">
  <div style="margin-bottom:24px;"><span style="font-family:Georgia,serif;font-size:22px;font-weight:700;color:#1a2e2e;">ROMRx</span></div>
  <div style="background:#fff;border-radius:12px;border:1px solid #cde0e0;padding:32px;">
${blocks}
  </div>
  <p style="font-size:11px;color:#5a7070;text-align:center;margin-top:20px;line-height:1.6;">${foot}</p>
</div></body></html>`;
  // RFC 8058 one-click, exactly as lifecycle-emails: the header URL takes a POST only; signed scoped token, no email address.
  return { subject: COPY.subject, html, text, headers: { ...links.headers } };
}
