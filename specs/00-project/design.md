# Project Design: HouseReminders

**Status:** Approved · **Updated:** 2026-11-22 · **Implements:** [requirements.md](requirements.md)

## 1. Architecture

```
SwiftUI Views ──► HouseStore (@Observable, @MainActor) ──► HouseRepository (protocol)
                         │                                   ├─ FirestoreHouseRepository  (app)
                         ▼                                   └─ InMemoryHouseRepository   (tests, previews)
                  Domain (pure Swift, no Firebase)
                  DueDateCalculator · ChoreStatus · Scoreboard · InviteCode
```

- **Views** only read state from `HouseStore` and call its methods. No Firebase imports in views.
- **HouseStore** is the single source of truth for the UI: current member, house, members, chores, completions, and the app phase (loading / onboarding / ready). It turns repository errors into user-facing messages.
- **HouseRepository** hides Firebase. One implementation talks to Firestore; the in-memory one powers unit tests and `#Preview`s (replacing the old `sampleDataContainer()` pattern from the template).
- **Domain** holds every rule that has a "right answer" (due dates, status, scoreboard periods, invite codes). It is pure and fully unit-tested (NFR6).

**Why this split:** the rules we care most about getting right are testable without a network, and the UI can be previewed with fake data.

## 2. Tech stack

| Concern | Choice |
|---|---|
| UI | SwiftUI, iOS 26.2+ (NFR1) |
| State | Observation (`@Observable`), Swift Concurrency (`async/await`) |
| Backend | Firebase iOS SDK via Swift Package Manager: `FirebaseAuth`, `FirebaseFirestore` (NFR3) |
| Tests | Swift Testing (`import Testing`) in `HouseRemindersTests` |
| UI text | Portuguese string literals in views (NFR2). No localization catalog in v1. |

## 3. Project structure

```
HouseReminders/HouseReminders/
  App/        HouseRemindersApp.swift, RootView.swift
  Domain/     Chore.swift, Frequency.swift, Member.swift, MemberColor.swift, House.swift,
              Completion.swift, DueDateCalculator.swift, ChoreStatus.swift,
              Scoreboard.swift, InviteCode.swift, HouseError.swift
  Data/       HouseRepository.swift, FirestoreHouseRepository.swift,
              InMemoryHouseRepository.swift, FirestoreDTOs.swift
  State/      HouseStore.swift
  Views/      Onboarding/, Today/, Mine/, Scoreboard/, Settings/, Components/
  GoogleService-Info.plist
```

The `Example/` template folder and the old `AppView.swift` are deleted. The suggested chores from the old `AppView` move to `Domain/SuggestedChores.swift`. The prototype's list, saved here before `AppView.swift` was deleted in stage 01 (UI text, so in pt-BR):

| Title | Frequency |
|---|---|
| Lavar a louça | daily |
| Varrer a casa | weekly |
| Passear com o cachorro de manhã | daily |
| Passear com o cachorro à noite | daily |
| Limpar banheiro | weekly |
| Arrumar a cama | daily |
| Lavar roupas | weekly |

The frequencies were confirmed by the owner in the stage 02 spec.

## 4. Domain model

```swift
struct House      { id: String; name: String; inviteCode: InviteCode; memberIds: [String] }
struct Member     { id: String /* Firebase uid */; name: String; color: MemberColor }
enum MemberColor  { blue, green, orange, pink, purple, teal }   // stored as its raw string
enum Frequency    { daily, weekly, everyNDays(DayCount) }       // N in 1...365 (R2.2)
struct Chore      { id; title; frequency; dueDate: Date; claimedBy: String?; claimedAt: Date?;
                    lastCompletedAt: Date?; createdBy: String; createdAt: Date }
struct Completion { id; choreId: String; choreTitle: String; memberId: String; completedAt: Date }
```

- `Frequency.intervalDays`: daily = 1, weekly = 7, everyNDays(n) = n.
- `Completion.choreTitle` is a snapshot, so history survives deleting or renaming a chore (R2.5).

## 5. Domain rules

The result of adding days is always moved to the start of that day: adding a day to a day without midnight would otherwise give 01:00.

All date math uses the Gregorian calendar and the device time zone, whatever calendar the device is set to.

**Due date** (`DueDateCalculator`)
- New chore: `dueDate = startOfDay(now)` → available immediately (R2.7).
- On complete: `dueDate = startOfDay(completedAt) + intervalDays` (R3.6, also for early completion, R3.7).
- On frequency edit: `startOfDay(lastCompletedAt) + newIntervalDays`, or `startOfDay(now)` if never completed (R2.8).

**Status** (`ChoreStatus`, derived per member, never stored)

| Condition | Status | Shown in |
|---|---|---|
| `claimedBy == me` | `.mine` | Mine tab |
| claimed by anyone else | `.partner(memberId)` | Today › "Com <nome>" |
| unclaimed, `dueDate <= now` | `.available` | Today › "Disponíveis" |
| unclaimed, `dueDate > now` | `.upcoming(dueDate)` | Today › "Próximas" |

A claimed chore keeps its status until released or completed, whatever its due date (R3.8).

**Scoreboard** (`Scoreboard`)
- Periods (R5.3): `.week` uses a calendar copy with `firstWeekday = 2` (Monday, R5.4) and `dateInterval(of: .weekOfYear, for: now)`; `.month` uses `dateInterval(of: .month, for: now)`; `.allTime` has no bounds. The end of a period is excluded (`DateInterval.contains` would include it).
- Points per member = number of completions in the period (R5.1, R5.2). Both members always appear, even with 0.
- History = completions in the period sorted by `completedAt` descending (R5.5).

**Invite code** (`InviteCode`)
- 6 characters from `ABCDEFGHJKMNPQRSTUVWXYZ23456789` (no `0/O`, `1/I/L`), uppercase. Input is trimmed and uppercased before lookup.

## 6. Firestore layout

```
inviteCodes/{code}                 { houseId }
houses/{houseId}                   { name, inviteCode, memberIds: [uid], createdAt }
houses/{houseId}/members/{uid}     { name, color, joinedAt }
houses/{houseId}/chores/{choreId}  { title, frequencyKind: "daily"|"weekly"|"everyNDays",
                                     intervalDays, dueDate, claimedBy?, claimedAt?,
                                     lastCompletedAt?, createdBy, createdAt }
houses/{houseId}/completions/{id}  { choreId, choreTitle, memberId, completedAt }
```

DTOs in `FirestoreDTOs.swift` map between these documents and the domain types, so the domain never depends on Firebase.

## 7. Operations

| Operation | How | Online needed? | Req. |
|---|---|---|---|
| Sign in | `Auth.signInAnonymously()` on first launch; Firebase keeps the session in the keychain | First time only | R1.6 |
| Find my house | Query `houses where memberIds array-contains uid`, limit 1 | Uses cache offline | R1.5 |
| Create house | Generate code; **transaction**: fail if `inviteCodes/{code}` exists (retry with a new code, max 5), then write house, member, and invite code | Yes | R1.2 |
| Join house | **Transaction**: read `inviteCodes/{code}` → `invalidCode`; read house → `houseFull` if 2 members and I'm not one; add uid to `memberIds`; write member | Yes | R1.3, R1.4, R1.7, R1.8 |
| Claim | **Transaction**: read chore; if `claimedBy != nil` → `alreadyTaken`; set `claimedBy`, `claimedAt` | Yes | R3.1, R3.2, R3.7 |
| Release | **Transaction**: verify `claimedBy == me` → else `notYours`; clear `claimedBy`, `claimedAt` | Yes | R3.3, R3.5 |
| Complete | **Transaction**: verify `claimedBy == me`; create completion (client `Date()`); clear claim; set `lastCompletedAt`, new `dueDate` | Yes | R3.4–R3.6 |
| Create / edit chore | Plain write | No (queued) | R2.1–R2.3, R2.8 |
| Delete chore | Delete the chore document; completions are untouched | No (queued) | R2.4, R2.5 |
| Rename / recolor me | Plain write to my member doc | No (queued) | R6.3 |
| Live updates | Snapshot listeners on `members`, `chores`, `completions` of my house | Uses cache offline | R4.3 |

- Completion time uses the device clock (not the server timestamp) so the day used for the due date matches what the member saw.
- Listening to all completions is fine for a couple (≈10 per day, ≈3,650 per year) and well inside the free plan's 50k reads/day. Scoreboard filtering is done on the client.

## 8. Offline behavior (NFR5)

- Firestore's local persistent cache is on (default): the app shows the last known data offline and queues plain writes.
- **Firestore transactions do not work offline.** Claim, release, complete, create house, and join house need a connection, because they are exactly the actions where the two phones can conflict (R3.2, R3.5, R1.7). Offline, these buttons show the error "Sem conexão. Tente novamente quando estiver online." instead of silently queuing an action that may later be rejected.
- Specified in NFR5 / NFR5.1.

## 9. Security rules (NFR4)

Sketch, finalized in its own stage:

```
inviteCodes/{code}:  get if signed in; create if signed in and house doesn't exist yet; no list/update/delete
houses/{houseId}:    get if signed in (ids are random and unguessable; needed to join);
                     list only with memberIds array-contains uid;
                     create if memberIds == [uid];
                     update only to add your own uid while size < 2, or by a member for other fields
houses/{houseId}/**: read/write only if uid in get(houses/{houseId}).memberIds
completions:         create only with memberId == uid; no update/delete
chores update:       claimedBy may only change null → uid or uid → null (by that uid)
```

## 10. Screens

Navigation: `RootView` switches on `HouseStore.phase`: `.loading` → spinner, `.onboarding` → `OnboardingView`, `.ready` → `TabView`.

| Screen | Tab label / title (pt-BR) | Contents | Req. |
|---|---|---|---|
| Onboarding | "Bem-vindo" | Name field, color picker, "Criar casa" / "Entrar com código"; code field with error text; after creating: shows code + suggested chores with "Adicionar" toggles | R1.1–R1.4, R1.8, R2.6 |
| Today | "Hoje" | Sections "Disponíveis", "Com <nome>", "Próximas" (with due date). Tapping an available/upcoming chore opens `confirmationDialog(presenting:)` "Deseja pegar essa tarefa?" | R3.1, R3.7, R4.1 |
| Mine | "Minhas" | My claimed chores; buttons "Concluir" and "Soltar" (also as swipe actions) | R3.3, R3.4, R4.2 |
| Scoreboard | "Placar" | Segmented picker "Semana / Mês / Total"; one card per member with color + points; history list below | R5.1–R5.5 |
| Settings | "Ajustes" | Invite code with copy/share; members list; "Meu nome e cor"; "Tarefas" → chore list (add, swipe to delete, tap to edit) | R6.1–R6.4, R2.1–R2.4 |
| Chore editor | "Nova tarefa" / "Editar tarefa" | Title, frequency picker (Diária / Semanal / A cada N dias + stepper 1–365) | R2.1–R2.3 |

Member color is used for avatar circles and the scoreboard cards (`MemberBadge`).

## 11. Errors

`HouseError` with a Portuguese `message` shown in an alert:

| Case | Message |
|---|---|
| `invalidCode` | "Código não encontrado. Confira e tente de novo." |
| `houseFull` | "Essa casa já tem 2 membros." |
| `alreadyTaken` | "Essa tarefa já foi pega." |
| `notYours` | "Essa tarefa está com outra pessoa." |
| `offline` | "Sem conexão. Tente novamente quando estiver online." |
| `unknown` | "Algo deu errado. Tente novamente." |

## 12. Testing strategy

- **Unit (Swift Testing):** `DueDateCalculator` (each frequency, early completion, edits, month/DST boundaries), `ChoreStatus`, `Scoreboard` (week starting Monday, month, all-time, zero-point member), `InviteCode` (alphabet, length, normalization).
- **Store tests:** `HouseStore` against `InMemoryHouseRepository` for claim/release/complete flows and error mapping (including `alreadyTaken`).
- **Manual end-to-end:** two simulators at once (two anonymous users): create, join, claim on one and see it on the other, conflict claim, complete, and check the scoreboard on both.

## 13. Decisions

| # | Decision | Why |
|---|---|---|
| D1 | Firebase (anonymous Auth + Firestore) | Free, real-time, works without a paid Apple account |
| D2 | Repository protocol + in-memory fake | Testable domain and previews without network |
| D3 | Derive chore status, don't store it | One source of truth (`claimedBy` + `dueDate`); no stale "available" flags |
| D4 | Conflict-prone actions use transactions and need a connection | Guarantees R3.2 / R1.7; offline queued writes could be rejected later with no feedback |
| D5 | Hard-delete chores, snapshot titles in completions | Simpler than archiving while still meeting R2.5 |
| D6 | Find the house by `memberIds` query instead of storing `houseId` locally | Survives local data loss as long as the anonymous session survives |
| D7 | Portuguese string literals, no string catalog | Single-language UI in v1 (NFR2) |

## Open questions

None.

## Change log

- 2026-11-22: first version.
- 2026-11-22: offline question resolved; NFR5 amended and NFR5.1 added.
- 2026-11-22: design approved.
- 2026-11-25: §3 now lists the prototype's suggested chores, saved before `AppView.swift` was deleted (stage 01, T2).
- 2026-11-29: §3 frequencies confirmed; §5 uses the Gregorian calendar explicitly and excludes the end of a period (stage 02 spec).
- 2026-11-29: §4 and §5 types aligned with the stage 02 design (`InviteCode`, `DayCount`, `.partner(memberId)`).
