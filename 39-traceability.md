# 39. Traceability matrix (draft)
| Requirement | Normative specification | Verification |
|---|---|---|
| FR-01 guest | 27,28,38 | AUTH, L, IT |
| FR-02 onboarding | 20,30 | UX |
| FR-03 observations | 23,26 | ENG, S |
| FR-04 program | 20,21 | ENG |
| FR-05 schedule | 23,38 | ENG, IT |
| FR-06 tasks | 22,23,38 | ENG, IT |
| FR-07 exercises | 22,24 | clinical review per card |
| FR-08 restrictions | 25 | R, device spike |
| FR-09 journal | 26,28 | S, L, SEC |
| FR-10 analytics | 23 | ENG |
| FR-11 adaptation | 23 | ENG |
| FR-12 quick support | 06,30 | UX, clinical/locale review |
| FR-13 AI | 13 | safety evaluation |
| FR-14 maintenance | 20,21,23 | ENG |
| FR-15 export/delete | 16,26,38, OpenAPI | SEC, S |
| FR-16 content governance | 17,24,29,31,37 | ADM, PERM, AA |
All mappings provisional; exact test IDs and evidence links required before acceptance. CI schema checks do not establish functional correctness. PostgreSQL negative fixtures cover paused enrollment slot and cross-owner reads/writes under a non-owner role. No production role grants implied.

## Exact supplemental verification mapping
| Requirement | Exact scenario IDs | Evidence status |
|---|---|---|
| FR-01 | L01,L07,PER-01,SYNC-13 | specified only |
| FR-03 | ENG-09,ENG-10,ENG-18 | specified only |
| FR-04 | ENG-03,PER-06,PER-07 | specified only |
| FR-05 | ENG-01,ENG-02,ENG-04,ENG-05,ENG-06,ENG-15,ENG-16,PER-08,SYNC-15,SYNC-16 | specified only |
| FR-06 | ENG-07,ENG-08,ENG-17,PER-09,L02,L03 | specified only |
| FR-09 | S05,S07,L08,SYNC-10,PER-14 | specified only |
| FR-10 | ENG-07,ENG-08,ENG-09,ENG-10 | specified only |
| FR-11 | ENG-11,ENG-12,PER-02,PER-03,PER-05,PER-10,PER-13 | specified only |
| FR-12 | HOLD-01 through HOLD-08,PER-04,L11,L12 | specified only |
| FR-13 | PER-11,PER-12,HOLD-08 | specified only; AI evaluation still required |
| FR-14 | ENG-03,ENG-06,PER-07 | specified only |
| FR-15 | S04,S09,L15,PRIV-07,PRIV-09,PRIV-12 | specified only |
| FR-16 | AA01 through AA15,AF-01 through AF-15,PRIV-10,PRIV-11; content lifecycle scenarios required | specified only |
| FR-02 | UX01,UX02,UX03,UX11,UX12,UX14 | specified only |
| FR-07 | UX04,UX18,ENG-14,PER-06; individual review records P01-T01 through P05-T12 (60 cards) | specified only; card reviews pending |
| FR-08 | R01 through R16,UX07,UX08,L12 | specified only; device/store validation pending |
All 16 requirements now have explicit scenario references. This is traceability coverage, not proof of complete test coverage or passing tests. No test marked passed without run evidence.

## Reference audit 2026-11-29
All original explicit scenario IDs and inclusive ranges above were located in the eleven source specifications (23,25,26,28,30,37,44,45,46,47,48). This establishes existence only. FR-13 still needs dedicated AI evaluation cases; FR-16 authentication cases do not substitute for content lifecycle tests. FR-03 baseline-zero/coverage cases primarily verify analytics, so observation validation needs separate fixtures. FR-06 completion metrics do not substitute for transition tests. No functional execution evidence.

## Semantic gap remediation
FR-03: OBS-01–10 (23) covers input validation; metric registry specified in 52; runtime validation pending. FR-06: IT11–18 (38) covers duplicate/stale/invalid transitions, rescheduling, late completion, correction, rollback and notifications. FR-13: AI-01–12 (13) dedicated safety evaluation. FR-16: ADM01–04, ADM10–12 (29) content review, publication, rollback, expiry and revocation. All references inspected or added in this revision; execution and independent review pending.

## Executed subset — 2026-11-29
Baseline d02ab1d991492b1c159b9f347d60869a1153665d, [CI 46295886645](https://github.com/nurgeldiserikbay/mindfriend-docs/actions/runs/46295886645), success. FR-03: eight shared numeric observation fixtures plus SQLite invalid-text fixture; FR-04: PostgreSQL paused-slot uniqueness; FR-09/FR-15: limited owner isolation and privilege assertions (not end-to-end journal/export/deletion tests); FR-02/FR-12/FR-16: prototype navigation smoke checks only. Goal registry fixtures and SQLite snapshot staging constraints also passed. All application scenario IDs remain specified-only unless separately executed; these checks are supporting evidence, not full FR acceptance.

## Cross-cutting cloud acceptance coverage — 2026-11-30
| Requirement | Additional normative sources | Required scenario groups |
|---|---|---|
| FR-01 guest/cloud boundary | 27,38,46,51 | AUTH24–27, PF-17–21, PF-25–31 |
| FR-03–06, FR-09–11, FR-14 cloud reconciliation | 46,50,51 | SYNC39–50, PF-22–24, RET-04–05, DR07 |
| FR-09 private journal | 47,50,53 | RET-09, RET-27–30, DR01–07 |
| FR-15 export/deletion | 50,51,53 | PF-32–37, RET-01–30, DR01–19 |
| FR-16 content governance | 53 | DR08 plus existing ADM/AA/AF coverage |
Cross-cutting authentication, retention and recovery scenarios apply to every enabled cloud feature, not just the rows above. These are additional coverage obligations, not executed application tests. Supporting SQL and grants fixtures passed at cd1ce57f2c1f37167e008e246b375478e854870f (CI 46356698923); subsequent documentation baseline 35c6db7423dba6da558fb881f2a57763d7d7c01f passed CI 46358313584. Neither proves runtime behavior. Before each implementation slice, expand scenario groups into individual cases, record exact test paths and evidence, and resolve any missing or ambiguous IDs against their source.
