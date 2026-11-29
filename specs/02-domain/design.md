# Stage 02 Design: Domain

**Status:** Approved · **Updated:** 2026-11-29 · **Implements:** [requirements.md](requirements.md) · **Follows:** [project design](../00-project/design.md)

## 1. Overview

Everything is a value type or a pure function in `Domain/`. Invalid values can't be built: titles, day counts and invite codes check themselves when created, so later code doesn't check again.

```
raw input ──► ChoreTitle · DayCount · InviteCode      (valid or not created)
                    │
                    ▼
              Chore · House · Member · Completion
                    │
   now, calendar ──►├─► DueDateCalculator ──► Date
   current member ─►├─► ChoreStatus
   period ─────────►└─► Scoreboard ──► points, history
```

## 2. Files

```
HouseReminders/HouseReminders/Domain/
  AppCalendar.swift         the Gregorian, Monday-first calendar
  ChoreTitle.swift          trimmed, 1–60 characters
  Frequency.swift           Frequency, DayCount
  InviteCode.swift
  House.swift               House, member limit, default name
  Member.swift              Member, MemberColor
  Chore.swift
  Completion.swift
  DueDateCalculator.swift
  ChoreStatus.swift
  Scoreboard.swift          ScorePeriod, Scoreboard
  HouseError.swift
  SuggestedChores.swift
HouseReminders/HouseRemindersTests/
  one test file per rule file, plus TestDates.swift (fixed dates and zones)
```

`ErrorCodes` and `SignInFailure` from stage 01 don't change.

## 3. Conventions (S02-R1)

- Every file imports only Foundation, or nothing.
- Every type is `nonisolated`, `Equatable` and `Sendable`. Fields are `let`, except the `Chore` fields that change over its life, so a new state is a changed copy.
- No type reads the clock, the device calendar or randomness by itself. Callers pass `now`, a `Calendar` and a random generator.

## 4. Types (S02-R2, S02-R3, S02-R4)

```swift
enum AppCalendar {
    static func gregorian(timeZone: TimeZone) -> Calendar   // firstWeekday = 2 (Monday)
}

struct ChoreTitle {
    static let maxLength = 60
    let text: String
    enum Invalid: Error { case empty, tooLong; var message: String }
    init(_ raw: String) throws(Invalid)
}

struct DayCount { static let range = 1...365; let value: Int; init?(_ value: Int) }

enum Frequency {
    case daily, weekly, everyNDays(DayCount)
    var intervalDays: Int            // 1, 7, N
}

struct House {
    static let memberLimit = 2
    static let defaultName = "Nossa casa"
    let id: String, name: String, inviteCode: InviteCode, memberIds: [String]
    var isFull: Bool
}

enum MemberColor: String, CaseIterable { case blue, green, orange, pink, purple, teal }
struct Member     { let id: String, name: String, color: MemberColor }

struct Chore {
    let id: String
    var title: ChoreTitle, frequency: Frequency, dueDate: Date
    var claimedBy: String?, claimedAt: Date?, lastCompletedAt: Date?
    let createdBy: String, createdAt: Date
}

struct Completion { let id, choreId, choreTitle, memberId: String; let completedAt: Date }
```

- **Title length** counts what the member sees (Swift `Character`s), so an emoji family is 1.
- **Empty title:** a title is empty when nothing is left after trimming, or when every Unicode scalar left is whitespace, control or default-ignorable (`isDefaultIgnorableCodePoint`). Unicode counts a few characters that show nothing as regular ones, so they are listed by hand: the Braille blank (U+2800), U+FFF9–U+FFFC, the Egyptian hieroglyph blanks (U+13441, U+13442) and the null notehead (U+1D159). They are rejected only when the title has nothing else. Trimming alone would accept a title that looks blank.
- **Messages:** `empty` → "Digite um nome para a tarefa." · `tooLong` → "Use no máximo 60 caracteres."
- `Completion.choreTitle` is a plain `String`: it is history, so it isn't checked again if the title rules change.

## 5. Due date (S02-R5)

```swift
struct DueDateCalculator {
    let calendar: Calendar
    func dueDateForNewChore(now: Date) -> Date
    func dueDate(afterCompletionAt: Date, frequency: Frequency) -> Date
    func dueDate(afterChangingTo: Frequency, lastCompletedAt: Date?, now: Date) -> Date
}
```

All three end in `startOfDay`. The second is `startOfDay(startOfDay(completion) + N calendar days)`: the outer `startOfDay` is what makes days without midnight right.

**Checked with a prototype:** every day from 2000 to 2035 with N = 1, 2, 7, 30 and 365, in São Paulo, Havana, Beirut, Asunción, London and UTC, with no mismatch. The only wrong results were in Samoa, when counting across 30 December 2011, a day that zone skipped entirely. That is accepted (S02-D5).

**Time zones:** a due date is an instant, fixed by the phone that completes the chore. If the two phones are in different time zones, the other one sees the chore become available at that same instant, not at its own midnight.

## 6. Status (S02-R6)

```swift
enum ChoreStatus {
    case mine
    case partner(memberId: String)
    case available
    case upcoming(dueDate: Date)
    init(of chore: Chore, for memberId: String, now: Date)
    var isClaimable: Bool            // available, upcoming
}
```

`claimedBy` is checked before the due date, so a claim always wins (S02-R6.2). The status carries the partner's id instead of a whole `Member`: the status is then right even if that member's profile hasn't loaded yet.

## 7. Scoreboard (S02-R7)

```swift
enum ScorePeriod: CaseIterable { case week, month, allTime; static let initial = ScorePeriod.week }

struct Scoreboard {
    let history: [Completion]        // newest first
    let points: [String: Int]        // member id: points, every member present
    init(completions: [Completion], memberIds: [String], period: ScorePeriod, now: Date, calendar: Calendar)
}
```

- A completion counts when `start <= completedAt < end`. `DateInterval.contains` isn't used, because it includes `end`.
- The week start is set to Monday inside `Scoreboard`, whatever calendar it receives.
- Same-instant completions are ordered by `id`, so the list never reshuffles.
- A completion by someone who isn't in `memberIds` stays in the history and gives no one points.

## 8. Invite code (S02-R8)

```swift
struct InviteCode {
    static let length = 6
    let text: String
    init?(typed: String)
    static func generate(using generator: inout some RandomNumberGenerator) -> InviteCode
}
```

The app passes `SystemRandomNumberGenerator`, which is cryptographically secure on iOS. There are 31⁶ ≈ 887 million codes. Uniqueness is checked when the house is created (stage 03).

## 9. Errors and suggestions (S02-R9, S02-R10)

- `HouseError`: `invalidCode`, `houseFull`, `alreadyTaken`, `notYours`, `offline`, `unknown`, each with the message from the project design §11.
- `SuggestedChores.all`: the seven suggestions, in order, as title and frequency.

## 10. Tests (S02-R11)

| File | Covers |
|---|---|
| `AppCalendarTests` | Gregorian, Monday first, given time zone |
| `ChoreTitleTests` | Trimming, 1 / 60 / 61 characters, emoji and accents, blank and invisible titles, messages |
| `FrequencyTests` | 0, 1, 365, 366; interval of each kind; kinds stay distinct |
| `ModelTests` | House name and limit, the six stored color names, the title copy in a completion |
| `DueDateCalculatorTests` | New, on time, late, early, edited, never completed; month end, leap day, both daylight saving changes, a day without midnight, midnight itself |
| `ChoreStatusTests` | Every row of the status table, claimed and overdue, due exactly now, claimable or not |
| `ScoreboardTests` | Each period's first and last instants, Sunday and Monday, year change, Sunday-first input calendar, zero points, unknown member, same-instant order |
| `InviteCodeTests` | Length, alphabet, trimming, uppercasing, rejected codes, a fixed generator gives a fixed code |
| `HouseErrorTests` | Every exact message |
| `SuggestedChoresTests` | Exact titles, frequencies and order |

- Dates are built from fixed components in São Paulo, London and UTC. Nothing uses `Date()`, `Calendar.current` or `TimeZone.current`.
- **The tests must be able to fail.** Each important rule is broken on purpose once (for example, removing the outer `startOfDay`, or including `end`) to confirm a test catches it, then restored.
- **Purity check:** a search of `Domain/` finds no Firebase, SwiftUI or UIKit import, and no `Date()`, `.now`, `.current` or `SystemRandomNumberGenerator`.
- The suite also runs once with the simulator in another region, calendar and time zone.

## 11. Delivery (S02-R12)

Branch `stage/02-domain`, one commit per task, and a pull request to `main` listing every criterion and how it was verified, with neutral wording (S01-R8).

## 12. Decisions

| # | Decision | Why |
|---|---|---|
| S02-D1 | Types that check themselves (`ChoreTitle`, `DayCount`, `InviteCode`) | A rule lives in one place and can't be forgotten by a screen or the database code |
| S02-D2 | Pass in time, calendar and randomness | Tests don't depend on when or where they run |
| S02-D3 | `ChoreStatus.partner` carries an id | Works before the partner's profile loads |
| S02-D4 | Claim, release and complete are not domain functions yet | They are database transactions with permission checks (stages 03 and 05) |
| S02-D5 | Accept Samoa's skipped day in 2011 | Only affects dates in the past, in one country |

## Open questions

None.

## Change log

- 2026-11-29: first version.
- 2026-11-29: design approved.
- 2026-11-29: empty titles also cover the blank characters Unicode counts as regular ones.
