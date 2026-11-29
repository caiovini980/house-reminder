# Project Roadmap: HouseReminders

**Status:** Approved · **Updated:** 2026-11-29 · **Implements:** [design.md](design.md)

Each stage gets its own spec folder (`specs/NN-name/`) written right before it starts. A stage is done when every acceptance criterion in its spec is verified.

Status legend: `Not started` · `Spec` (writing its spec) · `In progress` · `Done`

| # | Stage | Delivers | Covers | Status |
|---|---|---|---|---|
| 01 | [Firebase setup](../01-firebase-setup/) | Remove `Example/` and old `AppView`; new folder structure; Firebase project, `GoogleService-Info.plist`, SPM packages; anonymous sign-in working on launch | NFR1, NFR3, R1.6 | Done |
| 02 | [Domain](../02-domain/) | Domain types, `DueDateCalculator`, `ChoreStatus`, `Scoreboard`, `InviteCode`, `HouseError`, suggested chores, all with unit tests | R1.9, R2.2, R2.7–R2.9, R3.6–R3.8, R5.1, R5.3–R5.4, NFR6 | In progress |
| 03 | Data and state | `HouseRepository` protocol, Firestore and in-memory implementations, `HouseStore` with listeners and store tests | R4.3, NFR5 | Not started |
| 04 | Onboarding | `RootView` phases; name + color; create house with code and suggested chores; join with code and errors | R1.1–R1.5, R1.7, R1.8, R2.6 | Not started |
| 05 | Today and Mine | Today sections, claim dialog, Mine tab with complete/release, conflict handling | R3.1–R3.5, R3.7, R4.1, R4.2 | Not started |
| 06 | Settings and chores | Invite code sharing, members, edit my name/color, chore list and editor | R2.1–R2.5, R6.1–R6.4 | Not started |
| 07 | Scoreboard | Period picker, member points, history | R5.2, R5.5 | Not started |
| 08 | Security and offline | Firestore security rules deployed; offline errors and cached data verified | NFR4, NFR5, NFR5.1 | Not started |
| 09 | Release check | Full two-simulator run against every project acceptance criterion; install on both iPhones | All | Not started |

## Requirement coverage

Every project requirement is covered by at least one stage above. Stage 09 re-checks all of them end to end.

## Change log

- 2026-11-22: first version.
- 2026-11-22: roadmap approved; stage 01 moved to Spec.
- 2026-11-25: stage 01 spec approved; stage 01 moved to In progress.
- 2026-11-29: stage 01 merged and Done; stage 02 moved to Spec.
- 2026-11-29: stage 02 spec approved; stage 02 moved to In progress.
