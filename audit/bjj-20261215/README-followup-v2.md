# +BJJ audit follow-up (APE-31, 2026-12-15) backend notes, v2

DRAFT. Nothing in this folder is deployed. No edge function was deployed, no secret or setting changed, no email sent.

1. U35 submit-assessment-locked-phrase-v1.patch (unchanged from 39d558b, sha256 4341fac08a8c815a4f5c...). Base results email line "your Top 3 Priority Joints" becomes "your stiffest, most uneven joints, the ones that need the most work". No date change in the patch (the live v54 beta line already says March 1, 2027).
   Rendered locally with Deno (no network, empty env), screenshots in the audit evidence folder followup-v1/email.
2. U38 send-s1-3-masters-email-emdash-v1.patch (new). Testimonial attribution "(em dash) ROMRxBJJ user" becomes "ROMRxBJJ user". Patch against the live source copy. Not deployed; this is a pack email and its cron is not active.
