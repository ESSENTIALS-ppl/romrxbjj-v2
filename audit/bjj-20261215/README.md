# +BJJ audit Dec 15, 2026: backend items (DRAFT, nothing deployed)

1. submit-assessment-locked-phrase-v1.patch
   - Applies to the LIVE submit-assessment v54 source, index.ts sha256 58c759f8c01fc3f6cf93a96cc1e511cbdf20e889066046cf8b0ad9674c97a259
     (the same file is in git at commit aed0c8f, folder evidence/base-engagement-20261115/PACKS-CLOSED-MESSAGE-20261124/deploy-set-D7-EMAILS-MAR1-v3/submit-assessment/).
   - Result after the patch: index.ts sha256 b8076c237daea9780b428d02c13a26cc8d7881961e7ffa8c3c72ebf09ec1a195.
   - One line: the Base "assessment done" email says "your Top 3 Priority Joints". Jim's language lock (Sep 23, 2026) replaces it with
     "your stiffest, most uneven joints, the ones that need the most work".
   - Deploy only with Jim's yes, by name only, from the live v54 tree plus this patch, with before/after function lists.
2. Live source snapshots for three functions whose deployed code was in no git ref (checked Dec 14, 2026 11:10 PM ET):
   compute-tiers-base, embed-knowledge (main had an older index.ts), rombot-conversations. Copied byte for byte from the live
   deployment through the read-only MCP get_edge_function. Repo record only; nothing is deployed from here.
   Not copied: join-waitlist and create-portal-session (their live source holds email addresses; kept out of git).
