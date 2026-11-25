# HouseReminders Specs

This project follows **Spec Driven Development**: no code is written without an approved spec that justifies it.

**Language:** specs, code, comments and commit messages are in English. UI text shown to the user is in Portuguese (pt-BR).

## Structure

```
specs/
  README.md                  ← this file (how we work)
  00-project/                ← spec for the product as a whole
    requirements.md
    design.md
    tasks.md                 ← roadmap: list of stages and their status
  01-firebase-setup/         ← one folder per stage, created when the stage starts
    requirements.md
    design.md
    tasks.md
  02-.../
```

Each spec has three files:

| File | Answers | Contents |
|---|---|---|
| `requirements.md` | **What** and **why** | User stories and testable acceptance criteria |
| `design.md` | **How** | Models, screens, flows, technical decisions and their rationale |
| `tasks.md` | **In what order** | Implementation checklist; each task cites the requirements it covers |

## Stage workflow

1. **Requirements**: write `requirements.md` and review it together. Status: `Draft` → `Approved`.
2. **Design**: write `design.md` from the approved requirements and review it together.
3. **Tasks**: break the design into `tasks.md` and review it together.
4. **Implementation**: one task at a time; check it off `[x]` once it is done and verified.
5. **Close-out**: verify every acceptance criterion of the stage and update the roadmap in `00-project/tasks.md`.

Stage specs are written **one at a time**, right before implementing that stage, using what we learned in the previous one.

## Conventions

- **Requirement IDs**: `R<n>` for requirements and `R<n>.<m>` for acceptance criteria. Project-level IDs are global (`R1`…). Stage specs use the stage prefix (`S01-R1`) and cite the project requirement they refine.
- **Acceptance criteria** use the EARS format:
  - `WHEN <event>, the app SHALL <behavior>.`
  - `WHILE <state>, the app SHALL <behavior>.`
  - `IF <unwanted condition>, THEN the app SHALL <behavior>.`
  - `The app SHALL <behavior>.` (always true)
- **Spec before code**: if something needs to change during implementation, update the spec first (and log it under "Change log"), then the code.
- **Git flow**: each stage is built on a branch `stage/NN-name` and delivered as a pull request to `main`, whose description lists the stage's acceptance criteria and how each was verified. The PR is merged after review.
- **Open questions** live in their own section and must be resolved before a spec is approved.
