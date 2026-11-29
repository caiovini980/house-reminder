# Stage 02 Tasks: Domain

**Status:** Approved · **Updated:** 2026-11-29 · **Implements:** [design.md](design.md)

Tasks run in order, one commit each on `stage/02-domain` (already created from `main`). All are done by Claude, except where the owner is named.

**Every code task is done only when:**

1. Its rule and its test file are in the same commit.
2. All unit tests pass, and no warning appears in our code.
3. Each rule listed under *Break* was broken on purpose, a test failed because of it, and the rule was restored.
4. The task is checked off here and recorded in the project journal.

## A. Foundations

- [x] **T1 · Calendar and fixed test dates** · S02-R1.3, S02-R1.4, S02-R11.2
  - `AppCalendar.swift`, `AppCalendarTests.swift`, `TestDates.swift`.
  - *Break:* Monday as the first weekday; the given time zone.

- [x] **T2 · Chore title** · S02-R4.1–S02-R4.4
  - `ChoreTitle.swift`, `ChoreTitleTests.swift`.
  - *Break:* trimming; the 60 limit (59 and 61); the invisible-characters rule; the blank-symbols list (removed; one missing; rejecting any title that contains one); one message.

- [x] **T3 · Frequency** · S02-R3.1–S02-R3.3
  - `Frequency.swift` (with `DayCount`), `FrequencyTests.swift`.
  - *Break:* each end of 1–365; the weekly interval.

- [x] **T4 · Invite code** · S02-R8.1–S02-R8.3
  - `InviteCode.swift`, `InviteCodeTests.swift`.
  - *Break:* the length; one look-alike letter added to the alphabet; uppercasing.

- [x] **T5 · Models** · S02-R1.2, S02-R2.1–S02-R2.5
  - `House.swift`, `Member.swift`, `Chore.swift`, `Completion.swift`, `ModelTests.swift`.
  - *Break:* the member limit; the house name; one stored color name.

## B. Rules

- [x] **T6 · Due date** · S02-R5.1–S02-R5.4
  - `DueDateCalculator.swift`, `DueDateCalculatorTests.swift`.
  - *Break:* the outer `startOfDay`; calendar days replaced by 24-hour blocks; an edited frequency counting from today instead of the last completion; the never-completed case.

- [x] **T7 · Chore status** · S02-R6.1–S02-R6.3
  - `ChoreStatus.swift`, `ChoreStatusTests.swift`.
  - *Break:* the order (due date before claim); due exactly now; a claim by an unknown member; claimable upcoming chores.

- [x] **T8 · Scoreboard** · S02-R7.1–S02-R7.5
  - `Scoreboard.swift`, `ScoreboardTests.swift`.
  - *Break:* including a period's end; excluding its start; a Sunday-first week; leaving out members with 0; the same-instant order.

## C. Texts

- [x] **T9 · House errors** · S02-R9.1
  - `HouseError.swift`, `HouseErrorTests.swift`.
  - *Break:* one message.

- [x] **T10 · Suggested chores** · S02-R10.1, S02-R10.2
  - `SuggestedChores.swift`, `SuggestedChoresTests.swift`.
  - *Break:* the order; one frequency.

## D. Verify and deliver

- [x] **T11 · Whole-stage checks** · S02-R1.1–S02-R1.4, S02-R11.1–S02-R11.3
  - Purity search from [design §10](design.md#10-tests-s02-r11).
  - Full suite with the default settings, then in a temporary simulator set to another region, calendar and time zone; the simulator is deleted afterwards.
  - Debug and Release builds, and a Debug build of a clean clone.
  - *Verify:* the searches find nothing; every test passes in both runs; no warnings in our code.

- [x] **T12 · Open the pull request** · S02-R12.1
  - Before asking to push: recheck every criterion and search the changes for `.env` values.
  - **Push only after the owner says so**, because the repository is public. Open the PR with every criterion, how it was verified, and the known limits.
  - Roadmap: stage 02 → `Done` once the owner merges it.
  - *Verify:* the PR's list matches every S02 criterion.

## Coverage

| Requirement | Tasks |
|---|---|
| S02-R1.1–R1.4 | T1, T5, T11 |
| S02-R2.1–R2.5 | T5 |
| S02-R3.1–R3.3 | T3 |
| S02-R4.1–R4.4 | T2 |
| S02-R5.1–R5.4 | T6 |
| S02-R6.1–R6.3 | T7 |
| S02-R7.1–R7.5 | T8 |
| S02-R8.1–R8.3 | T4 |
| S02-R9.1 | T9 |
| S02-R10.1–R10.2 | T10 |
| S02-R11.1–R11.3 | T1–T11 |
| S02-R12.1 | T12 |

## Change log

- 2026-11-29: first version.
- 2026-11-29: tasks approved; T1–T11 to be done in one go.
- 2026-11-29: T6 *Break* item replaced: the calculator never receives the old due date, so counting from it can't be written.
- 2026-11-29: T2 covers the blank symbols added to S02-R4.2.
