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
