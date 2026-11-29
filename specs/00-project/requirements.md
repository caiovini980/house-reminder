# Project Requirements: HouseReminders

**Status:** Approved · **Updated:** 2026-11-29

## Vision

An iPhone app for a couple to share household chores: see what needs doing, take a chore, mark it done, and track who did what over time, fairly and transparently.

## Users

- **Member**: each of the two people in the house. There is no admin role: both have the same permissions.

## Glossary

| Term | Meaning |
|---|---|
| **House** | Shared group the members belong to. Holds the chores and the history. |
| **Chore** | A recurring thing to do (e.g. "Wash the dishes"), with a frequency. |
| **Available** | A chore that is due and has not been claimed by anyone. |
| **Claim** | A member takes an available chore for themselves. |
| **Release** | The member who claimed a chore gives it back to "available". |
| **Complete** | The member who claimed a chore records that they did it. Creates a history entry worth 1 point. |
| **Completion** | Record that a member completed a chore at a given date/time. |
| **Due date** | The date from which a chore becomes available again. |

## Requirements

### R1. Joining the app and the house

**Story:** As a member, I want to start using the app without signing up and join the same house as my partner, so we both see the same chores.

- **R1.1** WHEN the app is opened for the first time, the app SHALL ask for the member's name and color (from a small palette) and offer two options: "Create house" and "Join with code".
- **R1.2** WHEN a member creates a house, the app SHALL generate a 6-character invite code and display it so it can be shared.
- **R1.3** WHEN a member enters a valid invite code, the app SHALL add them to that house and show its chores.
- **R1.4** IF the invite code does not exist, THEN the app SHALL show an error message and let the member try again.
- **R1.5** WHEN a member opens the app after having joined a house, the app SHALL go straight to the Today tab without asking for a name or code.
- **R1.6** The app SHALL NOT require an email, password, or paid Apple developer account.
- **R1.7** A house SHALL have at most 2 members.
- **R1.8** IF a member enters the invite code of a house that already has 2 members, THEN the app SHALL show an error saying the house is full.
- **R1.9** WHEN a house is created, the app SHALL name it "Nossa casa".

### R2. Managing chores

**Story:** As a member, I want to register the house chores and how often they repeat, so the app knows what needs to be done.

- **R2.1** The app SHALL let any member create a chore with a title and a frequency.
- **R2.2** The app SHALL support these frequencies: daily, weekly, and every N days (N from 1 to 365).
- **R2.3** The app SHALL let any member edit a chore's title and frequency.
- **R2.4** The app SHALL let any member delete a chore.
- **R2.5** WHEN a chore is deleted, the app SHALL keep its past completions in the history, with the title it had.
- **R2.6** WHEN a house is created, the app SHALL offer a list of suggested chores (e.g. "Wash the dishes", "Sweep the house", "Clean the bathroom") that the member can add with one tap.
- **R2.7** WHEN a chore is created, it SHALL be available immediately.
- **R2.8** WHEN the frequency of a chore is edited, the app SHALL recalculate its next due date as the day of its last completion plus the new interval, or make it available now if it was never completed.
- **R2.9** A chore title SHALL have 1 to 60 characters after removing surrounding spaces. Two chores may have the same title.

### R3. Claiming, releasing and completing chores

**Story:** As a member, I want to take a chore and later mark it done, so my partner knows it is with me and we don't do it twice.

- **R3.1** WHEN a member taps an available chore, the app SHALL ask "Do you want to take this chore?" and, if confirmed, assign it to them.
- **R3.2** IF both members try to claim the same chore at the same time, THEN the app SHALL assign it to only one of them and tell the other it was already taken.
- **R3.3** The app SHALL let the member who claimed a chore release it, making it available again.
- **R3.4** The app SHALL let the member who claimed a chore complete it.
- **R3.5** The app SHALL NOT let a member release or complete a chore claimed by the other member.
- **R3.6** WHEN a chore is completed, the app SHALL record the completion with the member and date/time, and compute the next due date from the day of completion (daily: tomorrow; weekly: in 7 days; every N days: in N days).
- **R3.7** WHILE a chore is not yet due, it SHALL appear under "Upcoming" instead of "Available", and the app SHALL still let a member claim it to do it early. Completing it early follows R3.6 (next due date counted from the day it was done).
- **R3.8** A claimed chore SHALL NOT become available again on its own; it only returns if it is released.

### R4. Seeing what to do

**Story:** As a member, I want to quickly see what is available, what is with me, and what is with my partner.

- **R4.1** The **Today** tab SHALL list available chores, chores claimed by the other member (with their name), and upcoming chores that are not yet due (with their due date).
- **R4.2** The **Mine** tab SHALL list the chores claimed by the current member, with Complete and Release actions.
- **R4.3** WHEN a member claims, releases, completes, creates, edits, or deletes a chore, the other member SHALL see the change within 5 seconds while online.

### R5. Scoreboard and history

**Story:** As a couple, we want to see how much each of us did, to keep the split fair.

- **R5.1** Each completion SHALL be worth 1 point.
- **R5.2** The **Scoreboard** tab SHALL show each member's points for the selected period.
- **R5.3** The app SHALL offer these periods: current week (default), current month, and all time.
- **R5.4** The week SHALL start on Monday, in the device's time zone.
- **R5.5** The Scoreboard tab SHALL show the history of completions for the period, newest first, with chore, member, and date/time.

### R6. Settings

- **R6.1** The **Settings** tab SHALL show the house invite code so it can be shared again.
- **R6.2** The Settings tab SHALL list the house members.
- **R6.3** The app SHALL let a member change their own name and color.
- **R6.4** The Settings tab SHALL give access to chore management (R2).

### Non-functional requirements

- **NFR1** The app SHALL run on iPhone with iOS 26.2 or later and be built with SwiftUI.
- **NFR2** All code, comments, and documentation SHALL be in English but the UI text must be in Portuguese.
- **NFR3** Data SHALL be synced through Firebase (anonymous Auth + Firestore), within the free plan.
- **NFR4** Only members of a house SHALL be able to read or change its data.
- **NFR5** IF the device is offline, THEN the app SHALL keep showing the last known data and sync chore edits and profile changes once the connection is back.
- **NFR5.1** IF the device is offline, THEN the app SHALL NOT allow creating or joining a house, or claiming, releasing, or completing a chore, and SHALL show the message "Sem conexão. Tente novamente quando estiver online."
- **NFR6** The due-date and scoreboard logic SHALL have unit tests.

## Out of scope (v1)

- Notifications and reminders.
- Different points per chore.
- Assigning chores to someone else.
- Leaving, switching or renaming houses.
- Email login or account recovery (the anonymous identity can be lost if the app is deleted).
- Android, iPad, widgets, and Apple Watch.

## Open questions

None.

## Change log

- 2026-11-22: first version, from the decisions in the initial conversation.
- 2026-11-22: resolved open questions: 2-member limit (R1.7, R1.8), early completion from Upcoming (R3.7), frequency edit recalculates from last completion (R2.8), members pick their color (R1.1, R6.3).
- 2026-11-22: NFR2 changed: code and docs in English, UI text in Portuguese. Requirements approved.
- 2026-11-22: NFR5 amended and NFR5.1 added: conflict-prone actions require a connection (design D4).
- 2026-11-29: added R1.9 (fixed house name) and R2.9 (title rules), decided for the stage 02 spec.
