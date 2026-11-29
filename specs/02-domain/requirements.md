# Stage 02 Requirements: Domain

**Status:** Approved · **Updated:** 2026-11-29 · **Refines:** R1.2, R1.7, R1.9, R2.2, R2.5–R2.9, R3.6–R3.8, R5.1–R5.5, NFR2, NFR6 ([project requirements](../00-project/requirements.md))

## Goal

Put every rule that has a right answer into pure Swift, fully unit-tested, before any screen or database uses it. Nothing visible in the app changes in this stage.

## Current state (2026-11-29)

- Stage 01 is merged. `Domain/` holds `ErrorCodes` and `SignInFailure`; unit tests use Swift Testing.
- The app target isolates types to the main actor by default, so domain types opt out with `nonisolated`.
- Unit test runs use a fake auth service and never sign in to the real Firebase project.

## Requirements

### S02-R1. Pure domain

**Story:** As a developer, I want the rules free of Firebase and SwiftUI, so they can be tested quickly and without a network.

- **S02-R1.1** The domain code SHALL NOT import Firebase, SwiftUI or UIKit, and SHALL NOT use the network or storage.
- **S02-R1.2** Domain types SHALL be immutable-by-default values that are `Equatable` and `Sendable` and not tied to the main actor.
- **S02-R1.3** Rules that depend on the current time, the calendar, the time zone or randomness SHALL receive them as inputs, so tests control them.
- **S02-R1.4** Date rules SHALL use the Gregorian calendar in the device's time zone, whatever calendar the device is set to.

### S02-R2. Types

- **S02-R2.1** The domain SHALL define `House`, `Member`, `MemberColor`, `Frequency`, `Chore` and `Completion` with the fields in the project design §4.
- **S02-R2.2** A new house SHALL be named "Nossa casa" (R1.9).
- **S02-R2.3** `MemberColor` SHALL offer six colors: blue, green, orange, pink, purple and teal, stored by name.
- **S02-R2.4** A completion SHALL keep a copy of the chore's title at the time it was completed (R2.5).
- **S02-R2.5** The member limit of a house SHALL be defined once, as 2 (R1.7).

### S02-R3. Frequency (R2.2)

- **S02-R3.1** The supported frequencies SHALL be daily (1 day), weekly (7 days) and every N days (N days).
- **S02-R3.2** IF N is lower than 1 or higher than 365, THEN an every-N-days frequency SHALL NOT be created.
- **S02-R3.3** A frequency SHALL keep its kind: "every 1 day" and "every 7 days" SHALL NOT turn into daily and weekly.

### S02-R4. Chore title (R2.9)

- **S02-R4.1** Spaces and line breaks around a title SHALL be removed.
- **S02-R4.2** IF the resulting title is empty or has only characters that show nothing (such as spaces, invisible characters or the Braille blank), THEN it SHALL be rejected with "Digite um nome para a tarefa."
- **S02-R4.3** IF the resulting title has more than 60 characters, as the member sees them (an emoji or accented letter counts as one), THEN it SHALL be rejected with "Use no máximo 60 caracteres."
- **S02-R4.4** Two chores MAY have the same title.

### S02-R5. Due date (R2.7, R2.8, R3.6, R3.7)

- **S02-R5.1** WHEN a chore is created, its due date SHALL be the start of that day.
- **S02-R5.2** WHEN a chore is completed, its due date SHALL be the start of the day that comes the frequency's number of calendar days after the completion day, whether it was on time, late or early.
- **S02-R5.3** WHEN a frequency is edited, the due date SHALL be the start of the day that comes the new number of calendar days after the last completion day, or the start of today if the chore was never completed.
- **S02-R5.4** Days SHALL be added as calendar days, not as 24-hour blocks, so results are right across month ends, leap days and daylight saving changes, including days that have no midnight (a chore completed on one SHALL still be due at the start of its due day).

### S02-R6. Chore status (R3.7, R3.8, R4.1, R4.2)

- **S02-R6.1** Given a chore, the current member and the current time, the status SHALL be exactly one of:

  | Condition (first match wins) | Status |
  |---|---|
  | Claimed by the current member | mine |
  | Claimed by anyone else | partner |
  | Unclaimed, due now or earlier | available |
  | Unclaimed, due later | upcoming, with its due date |

- **S02-R6.2** A claimed chore SHALL keep its status whatever its due date (R3.8).
- **S02-R6.3** Only available and upcoming chores SHALL be claimable.

### S02-R7. Scoreboard (R5.1–R5.5)

- **S02-R7.1** The periods SHALL be the current week (default), the current month and all time.
- **S02-R7.2** A week SHALL start on Monday at the start of the day, whatever the device's region.
- **S02-R7.3** A period SHALL include its first instant and exclude the first instant of the next period, so a completion never counts in two weeks or two months.
- **S02-R7.4** Each member's points SHALL be the number of their completions in the period, and every member of the house SHALL appear, even with 0.
- **S02-R7.5** The history SHALL list the period's completions newest first, with a fixed order for completions at the same instant.

### S02-R8. Invite code (R1.2)

- **S02-R8.1** A generated code SHALL have 6 characters from `ABCDEFGHJKMNPQRSTUVWXYZ23456789`, chosen by a secure random source in the app.
- **S02-R8.2** A typed code SHALL have its surrounding spaces and line breaks removed and be uppercased before it is checked.
- **S02-R8.3** IF a typed code doesn't have exactly 6 characters of that alphabet, THEN it SHALL be recognized as invalid without a database lookup.

### S02-R9. House errors

- **S02-R9.1** `HouseError` SHALL have the cases and exact pt-BR messages in the project design §11.

### S02-R10. Suggested chores (R2.6)

- **S02-R10.1** The suggestions SHALL be, in this order:

  | Title | Frequency |
  |---|---|
  | Lavar a louça | daily |
  | Varrer a casa | weekly |
  | Passear com o cachorro de manhã | daily |
  | Passear com o cachorro à noite | daily |
  | Limpar banheiro | weekly |
  | Arrumar a cama | daily |
  | Lavar roupas | weekly |

- **S02-R10.2** Every suggestion SHALL pass the title rules (S02-R4).

### S02-R11. Build and tests (NFR6)

- **S02-R11.1** Each rule in S02-R3 to S02-R10 SHALL have unit tests.
- **S02-R11.2** Date tests SHALL use fixed dates and time zones, and pass on any machine, date and region. They SHALL include a time zone with daylight saving changes and one day without midnight.
- **S02-R11.3** The unit tests SHALL pass, and the app SHALL build in Debug and Release with no warnings in our code.

### S02-R12. Delivery

- **S02-R12.1** The work SHALL be done on branch `stage/02-domain` and delivered as a pull request to `main`, listing every criterion and how it was verified.

## Out of scope

- Reading or writing Firestore, and checking who may do what (stages 03, 05 and 08).
- Screens, pt-BR names for frequencies and periods, and turning a member color into a color on screen.
- Renaming a house (later version).

## Open questions

None.

## Change log

- 2026-11-29: first version, with the owner's decisions on dog-walk titles, suggested frequencies, title rules and house name.
- 2026-11-29: requirements approved.
- 2026-11-29: S02-R4.2 also rejects titles made only of invisible characters, found while designing.
- 2026-11-29: S02-R4.2 covers every character that shows nothing, including the Braille blank (owner: "a title must not be empty").
