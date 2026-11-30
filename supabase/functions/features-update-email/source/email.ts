// features-update-email copy and HTML (Nov 30 2026). BUILD ONLY. Nothing has been sent.
// Words: Kai features v5 (sha256 68601042...), word for word, via source/copy_v5.ts (generated; test/copy.test.ts re-parses the .md).
// Same sender, postal footer and one-click headers as lifecycle-emails (Base brand). No scores, no tracking pixels,
// no click-tracked links, no em dashes. The only per-person parts: {first_name} and the signed updates-only {token}.
import { KAI_V5 } from "./copy_v5.ts";

export const ROMRX_SENDER = { from: "ROMRx <hello@romrx.io>", replyTo: "hello@romrx.io" } as const;
export const APP_BASE = "https://romrx.io/app";
export const COPY_SOURCE = { file: "copy/kai-features-update-email-v5.md", sha256: "686010427f5c0021a902f66bfb50e51c5ddead816a0e5a3a567be9fb0acdfe87" } as const;

/** true since the commit that carried Kai v4 (Grant, Nov 30 2026 3:26 PM ET); now Kai v5 (Grant 3:36 PM ET). The send itself still needs FEATURES_UPDATE_SEND=on and the send body. */
// Nov 30 2026 3:39 PM ET (Grant): Kai v5 is SUPERSEDED by Grant rewrites v1 (ef8908f8). v5 stays here only as the last wired text;
// COPY_READY is false again until the rewrite passes Vera and is wired word for word. The handler refuses to send while false.
export const COPY_READY = false;
export const COPY = KAI_V5;
export type Variant = "U1" | "U2" | "U3";
export const VARIANTS: readonly Variant[] = ["U1", "U2", "U3"];
export const isVariant = (v: unknown): v is Variant => typeof v === "string" && (VARIANTS as readonly string[]).includes(v);
const TOKEN_SLOT = "https://romrx.io/app/unsubscribe?t={token}";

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
  const foot = footer.map(linkify).join("<br />");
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
