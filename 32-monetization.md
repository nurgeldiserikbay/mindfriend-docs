# 32. Monetization and entitlement contract
Draft product decision: no advertising, no sale of behavioral data, no engagement-based monetization. Free tier includes all five basic programs, daily tasks, local history, basic progress, manual reminders, safety resources, override, export/delete. Proposed premium: optional cloud sync, additional reviewed nonclinical content, extended aggregate reports and optional AI. No safety or essential task paywall.
## Entitlement states
unknown, free, active, grace, expired, revoked. Store verification is authoritative; client caches signed entitlement with expiry. Unknown/offline preserves free functions and locally available data. Expiry stops new premium operations, never deletes data or locks export. Cloud retention after expiry requires explicit policy and notice; no silent purge. Restore purchase available without duplicate charge. Refund/revocation updates entitlement without punishment.
## Purchase flow
Show localized price, billing period, renewal terms, trial end if applicable, cancellation route and feature list before store purchase. Explicit user gesture only. No upsell during distress, SOS, task failure or safety hold. No countdown pressure or misleading discounts. Android store billing compliance review required; price and trial not decided.
## Server rules
Verify purchase token with store, bind to one account with explicit conflict resolution, deduplicate webhook events, reconcile out-of-order updates using authoritative store state. Never log purchase token. Billing events do not alter enrollment or restrictions. Account deletion explains separate store cancellation and does not claim to cancel unless confirmed.
## Tests
BILL01 free offline; BILL02 expired premium preserves safety; BILL03 restore duplicate; BILL04 refund; BILL05 out-of-order webhook; BILL06 account conflict; BILL07 no upsell during SOS; BILL08 export after expiry; BILL09 deletion vs store cancellation; BILL10 unknown entitlement; BILL11 price localization; BILL12 no ad SDK.
## Open decisions
Pricing, trial, exact premium scope, cloud retention, store policy and legal review. No payment implementation.
