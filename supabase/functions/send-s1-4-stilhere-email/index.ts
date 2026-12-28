import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";
import { POSTAL_LINE } from "../_shared/email_footer.ts";
import { signUnsubToken } from "../_shared/unsub_token.ts";

const RESEND_API_KEY = Deno.env.get("RESEND_API_KEY")!;
const SUPABASE_URL = Deno.env.get("SUPABASE_URL")!;
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY")!;
const UNSUBSCRIBE_HMAC_SECRET = Deno.env.get("UNSUBSCRIBE_HMAC_SECRET");

// 2026-09-29 caller auth: only pg_cron (public.cron_call_edge) may trigger sends.
// x-cron-secret is checked against Vault cron_webhook_secret via RPC
// public.verify_webhook_secret (service_role only, returns boolean). Fails closed.
async function cronCallerOk(req: Request): Promise<boolean> {
  const got = (req.headers.get("x-cron-secret") ?? "").trim();
  if (got.length < 32) return false;
  try {
    const r = await fetch(`${SUPABASE_URL}/rest/v1/rpc/verify_webhook_secret`, {
      method: "POST",
      headers: { apikey: SUPABASE_SERVICE_ROLE_KEY, Authorization: `Bearer ${SUPABASE_SERVICE_ROLE_KEY}`, "Content-Type": "application/json" },
      body: JSON.stringify({ p_name: "cron_webhook_secret", p_candidate: got }),
    });
    return r.ok && (await r.json()) === true;
  } catch (_e) {
    return false;
  }
}

serve(async (_req) => {
  if (!(await cronCallerOk(_req))) return new Response("forbidden", { status: 403 });
  try {
    const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY);

    // Day 5 window: 119-121 hours after signup
    const now = new Date();
    const windowStart = new Date(now.getTime() - 121 * 60 * 60 * 1000).toISOString();
    const windowEnd = new Date(now.getTime() - 119 * 60 * 60 * 1000).toISOString();

    const { data: users, error: usersError } = await supabase
      .from("users")
      .select("id, email, full_name, created_at, active_sport")
      .eq("active_sport", "bjj")
      .gte("created_at", windowStart)
      .lte("created_at", windowEnd);

    if (usersError) {
      console.error("Error fetching users:", usersError);
      return new Response(JSON.stringify({ error: usersError.message }), { status: 500 });
    }

    if (!users || users.length === 0) {
      console.log("No users in Day 5 window");
      return new Response(JSON.stringify({ sent: 0 }), { status: 200 });
    }

    const { data: assessed, error: assessedError } = await supabase
      .from("assessments")
      .select("user_id")
      .in("user_id", users.map((u: any) => u.id));

    if (assessedError) {
      console.error("Error fetching assessments:", assessedError);
      return new Response(JSON.stringify({ error: assessedError.message }), { status: 500 });
    }

    const assessedIds = new Set((assessed ?? []).map((a: any) => a.user_id));
    const eligibleUsers = users.filter((u: any) => !assessedIds.has(u.id));

    console.log(`Day 5 window — Total: ${users.length}, Assessed: ${assessedIds.size}, Eligible: ${eligibleUsers.length}`);

    let sent = 0;
    const errors: any[] = [];

    for (const user of eligibleUsers) {
      const firstName = (user.full_name ?? "").split(" ")[0] || "there";
      const email = user.email;
        const { data: profile } = await supabase
          .from('profiles')
          .select('marketing_opt_out')
          .eq('email', user.email)
          .single()
        if (profile?.marketing_opt_out) {
          continue
        }
      // Signed opt-out link (Dec 16 2026). Fail closed: no signing secret, no email without a working unsubscribe link.
      const unsubT = await signUnsubToken(UNSUBSCRIBE_HMAC_SECRET, user.id, "all");
      if (!unsubT) { errors.push({ email, error: "unsubscribe_signing_unavailable" }); continue; }

      const htmlBody = `
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Still here for you, ${firstName}</title>
</head>
<body style="margin:0;padding:0;background-color:#f4f4f4;font-family:Arial,Helvetica,sans-serif;">
  <table width="100%" cellpadding="0" cellspacing="0" style="background-color:#f4f4f4;padding:40px 0;">
    <tr>
      <td align="center">
        <table width="600" cellpadding="0" cellspacing="0" style="background-color:#ffffff;border-radius:8px;overflow:hidden;max-width:600px;width:100%;">

          <!-- Header -->
          <tr>
            <td style="background-color:#1a1a1a;padding:32px 40px;text-align:center;">
              <h1 style="color:#ffffff;font-size:24px;margin:0;letter-spacing:2px;font-weight:700;">ROMRxBJJ</h1>
              <p style="color:#888888;font-size:12px;margin:6px 0 0 0;letter-spacing:1px;text-transform:uppercase;">Position Readiness Protocol&trade;</p>
            </td>
          </tr>

          <!-- Body -->
          <tr>
            <td style="padding:40px 40px 32px 40px;">
              <p style="font-size:16px;color:#333333;line-height:1.6;margin:0 0 16px 0;">Hey ${firstName},</p>
              <p style="font-size:16px;color:#333333;line-height:1.6;margin:0 0 28px 0;">No sales pitch today.</p>
              <p style="font-size:16px;color:#333333;line-height:1.6;margin:0 0 16px 0;">I just want to make sure you know what you have access to &mdash; right now, for free:</p>

              <!-- Checklist -->
              <table cellpadding="0" cellspacing="0" width="100%" style="margin-bottom:32px;background-color:#f8fffe;border:1px solid #d4edda;border-radius:8px;padding:24px;">
                <tr>
                  <td style="padding:0 24px 0 24px;">
                    <table cellpadding="0" cellspacing="0" width="100%">
                      <tr><td style="padding:8px 0;font-size:15px;color:#222222;line-height:1.6;"><span style="color:#28a745;font-weight:700;margin-right:10px;">&#10003;</span> Full 8-marker ROM assessment</td></tr>
                      <tr><td style="padding:8px 0;font-size:15px;color:#222222;line-height:1.6;"><span style="color:#28a745;font-weight:700;margin-right:10px;">&#10003;</span> Your Position Readiness Score</td></tr>
                      <tr><td style="padding:8px 0;font-size:15px;color:#222222;line-height:1.6;"><span style="color:#28a745;font-weight:700;margin-right:10px;">&#10003;</span> Which BJJ techniques your body is currently ready for</td></tr>
                      <tr><td style="padding:8px 0;font-size:15px;color:#222222;line-height:1.6;"><span style="color:#28a745;font-weight:700;margin-right:10px;">&#10003;</span> Where your biggest mobility gaps are</td></tr>
                    </table>
                  </td>
                </tr>
              </table>

              <p style="font-size:16px;color:#333333;line-height:1.6;margin:0 0 28px 0;">This is the foundation everything else is built on.</p>

              <!-- Personal note -->
              <table cellpadding="0" cellspacing="0" width="100%" style="margin-bottom:32px;">
                <tr>
                  <td style="background-color:#fff9f0;border-left:4px solid #f0ad4e;padding:18px 22px;border-radius:0 6px 6px 0;">
                    <p style="font-size:15px;color:#555555;line-height:1.7;margin:0;">If something&rsquo;s blocking you from starting &mdash; technical issues, time, questions &mdash; just reply to this email. I read every response.</p>
                  </td>
                </tr>
              </table>

              <p style="font-size:16px;color:#333333;line-height:1.6;margin:0 0 8px 0;">Otherwise:</p>

              <!-- CTA Button -->
              <table cellpadding="0" cellspacing="0" width="100%">
                <tr>
                  <td align="center" style="padding-bottom:36px;">
                    <a href="https://romrxbjj.com/onboarding/assessment"
                       style="display:inline-block;background-color:#c8102e;color:#ffffff;font-size:16px;font-weight:700;text-decoration:none;padding:16px 36px;border-radius:6px;letter-spacing:0.5px;">
                      &rarr; Run My Assessment
                    </a>
                  </td>
                </tr>
              </table>

              <p style="font-size:14px;color:#555555;line-height:1.6;margin:0;">&ndash; Jim</p>
            </td>
          </tr>

          <!-- Footer -->
          <tr>
            <td style="background-color:#f9f9f9;padding:24px 40px;border-top:1px solid #eeeeee;">
              <p style="font-size:12px;color:#999999;text-align:center;margin:0;line-height:1.6;">
                ${POSTAL_LINE}<br />
                You&rsquo;re receiving this because you created a ROMRxBJJ account.<br />
                <a href="mailto:jim@romrxbjj.com" style="color:#999999;">jim@romrxbjj.com</a>
              </p>
            </td>
          </tr>

        </table>
      </td>
    </tr>
  </table>
          <tr>
            <td align="center" style="padding:20px 40px 10px;">
              <p style="font-size:11px;color:#999999;text-align:center;margin:0;line-height:1.6;">This message was sent to ${email}. If you don't want to receive these emails from ROMRxBJJ in the future, please <a href="https://romrxbjj.com/unsubscribe?t=${unsubT}" style="color:#999999;">unsubscribe</a>.</p>
            </td>
          </tr>
</body>
</html>`;

      const res = await fetch("https://api.resend.com/emails", {
        method: "POST",
        headers: {
          "Authorization": `Bearer ${RESEND_API_KEY}`,
          "Content-Type": "application/json",
        },
        body: JSON.stringify({
          from: "Jim Scott <jim@romrxbjj.com>",
          reply_to: "hello@romrx.io",
          to: [email],
          subject: `Still here for you, ${firstName}`,
          html: htmlBody,
          headers: {
            "X-Entity-Ref-ID": `s1-4-stillhere-${user.id}-${Date.now()}`,
          },
          tags: [
            { name: "stage", value: "s1_registered" },
            { name: "email_id", value: "s1_4_stillhere" },
          ],
        }),
      });

      if (res.ok) {
        sent++;
        console.log(`S1-4 sent to ${email}`);
      } else {
        const errData = await res.json();
        console.error(`Failed for ${email}:`, errData);
        errors.push({ email, error: errData });
      }
    }

    return new Response(JSON.stringify({ sent, errors }), { status: 200 });

  } catch (err) {
    console.error("Unexpected error:", err);
    return new Response(JSON.stringify({ error: String(err) }), { status: 500 });
  }
});