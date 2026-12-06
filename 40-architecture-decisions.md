# 40. Architecture decision register
Status: proposed baseline for owner approval, not evidence of implementation.
| ID | Decision | Alternative / rationale | Verification |
|---|---|---|---|
| ADR-01 | Android-first Flutter, native Kotlin adapter | Native-only increases duplicate UI effort | device spike, 14 |
| ADR-02 | Local-first, guest without account | Cloud-first prevents offline/private use | 28, AUTH, L |
| ADR-03 | Optional NestJS/PostgreSQL sync | Mandatory cloud increases data exposure | 05,26 |
| ADR-04 | Separate admin identity and database | Shared identity expands privilege blast radius | 37, AA |
| ADR-05 | WebAuthn admin, cookie and CSRF | Bearer in browser storage increases exposure | admin OpenAPI, AA |
| ADR-06 | Deterministic program engine | LLM-driven state is nondeterministic | 23, ENG |
| ADR-07 | Immutable versioned approved cards | Mutable content breaks reproducibility | 24, SQL |
| ADR-08 | One primary enrollment including paused | Concurrent programs increase scheduling conflicts | 20, SQL fixture |
| ADR-09 | Append-only task events and atomic projection | Mutable status alone loses correction history | 38, IT |
| ADR-10 | Device-local voluntary restrictions, fail-open | Remote enforcement introduces abuse risk | 25, R |
| ADR-11 | Separate consent for sync, diary and AI | Bundled consent violates user control | 16, SEC |
| ADR-12 | No ads, free safety and core programs | Engagement-driven monetization conflicts with purpose | 32, BILL |
| ADR-13 | Adult-only nonclinical MVP | Clinical/child programs require additional review | 01,06 |
| ADR-14 | Signed content manifests and revocation | Unsigned remote content risks tampering | 17,29 |
| ADR-15 | Optional constrained AI, no direct mutation | Autonomous AI cannot safely change plans | 13 |
| ADR-16 | RU/KK/EN reviewed locales | Unreviewed machine translation risks safety errors | 24,35 |
| ADR-17 | PostgreSQL owner RLS plus application authorization | Single layer insufficient | 33,37 |
| ADR-18 | Explicit staged guest import | Automatic migration violates consent | 38 |
| ADR-19 | No provider/region selection until legal review | Premature hosting decision risks residency breach | 16,34 |
| ADR-20 | CI validates contracts before implementation | Manual review alone misses structural defects | docs-contracts.yml |
| ADR-21 | Explicit danger signal = dedicated "unsafe now" action (U15) or opt-in check-in question; opening SOS is not a signal | Hold on any SOS open deters help-seeking; inference from data is unsafe | 54 SIG |
| ADR-22 | Local hold authority is workspace `safety_control`; enrollment fields are projection; activation pauses nonterminal enrollment | Two sources of truth diverge; hold must exist without a program | 54 HOLD-09–12 |
| ADR-23 | Weekly review uses only `perceived_burden` and `wellbeing_change` (0–4) with fixed mapping | Undefined inputs make adaptation nondeterministic | 52, 54 WR |
| ADR-24 | Local encrypted SQLite via `package:sqlite3` + SQLite3MultipleCiphers; 256-bit key in Android Keystore / iOS Keychain (`flutter_secure_storage`), excluded from backup | sqflite_sqlcipher (untestable on host), sqlcipher_flutter_libs (EOL) | 26, 28; proposed, device spike pending |
| ADR-25 | Pure Dart core (`lib/core`): engine, scheduler, progress free of Flutter, unit-tested on host | Logic inside widgets | 23, 44; proposed |
| ADR-26 | No third-party state management in MVP: ChangeNotifier + InheritedNotifier | riverpod / bloc | proposed; revisit when sync arrives |
| ADR-27 | Material widgets from `package:material_ui` (Flutter 3.50) | deprecated `flutter/material.dart` path | proposed |
| ADR-28 | Journal and task artifacts encrypted per field (AES-256-GCM, separate keystore key, AAD binds row id/kind/occurrence/key version); lost key locks the journal, never resets it | Database-level encryption only | 22, 26, 28, 33; proposed |
| ADR-29 | Journal sync is end-to-end encrypted: a random 256-bit account journal key, wrapped (AES-256-GCM) by a key derived from the user's passphrase with Argon2id; the server stores only the envelope and ciphertext and can never read the journal. A forgotten passphrase locks the cloud copy (new key version on reset); local entries stay. Owner decision 2026-12-03 | Server-held key (server could decrypt); device-to-device QR transfer (cloud copy lost without an old device) | 16, 26, 33, 46, 50; accepted by owner 2026-12-03 |
| ADR-30 | Content signing keys (INF07): a public keyring with statuses active/next/retired/revoked; production signs catalog releases offline (`CONTENT_SIGNING_MODE=detached`): the admin service stores the unsigned body, the key holder signs the exact bytes with the offline tool and uploads the signature, which must verify with the active key. Revoked key ids travel in every release (`revokedKeyIds`); the cloud import and the app refuse any later release signed with them, whatever its sequence. Apps pin the active and the `next` key. Known limit: a client that accepted an attacker's release with a very high sequence needs an app update to reset its catalog state | Private key in the server environment (refused in production); cloud KMS (waits for provider/region, ADR-19) | 17, 33 SEC07, 34 INF07; admin #7, back #14, front #21; runbook admin `api/docs/inf07-content-keys.md`; proposed; key custody decided by owner 2026-12-06: the production private key is an encrypted offline file (PKCS#8, passphrase not on disk) kept by the owner, with an encrypted backup copy stored separately |
| ADR-31 | The safety resource directory (A10, doc 55 rows) is published through the admin workflow (editor; clinical plus per-locale review on the exact hash; independent publisher with step-up) and travels inside the signed catalog release as `safetyDirectory`, under the same signature, sequence and expiry, instead of a second signed package. The app keeps the bundled package until production keys are pinned | Separate `safety_resources` package with its own signing and rollback state (twice the signing ceremony and state) | 29 A10/ADM11, 31, 55; admin #8, back #16, front #22; proposed |

## Change control
Each decision needs owner, date, accepted commit, alternatives and impact on requirements, API, SQL, UX, privacy and tests. Superseding decisions must reference previous IDs; no silent replacement. Clinical, legal, device/store and security reviews remain independent gates. Do not treat proposed limits, session durations or commercial terms as approved.
