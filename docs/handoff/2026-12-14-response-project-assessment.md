# Response: project-wide assessment (Astra, 2026-12-14)

Date: 2026-12-14. Author: planner (Claude Opus). Baseline: `d7b00f8`.
Assessment: [2026-12-14-audit-project-assessment.md](2026-12-14-audit-project-assessment.md). Advisory only: nothing here is approved for implementation; the user decides scope.

## Checks run
- F1: `git show 46e6b17:template/.handoff/PROTOCOL.md` has an art/seo board without main; main became mandatory in `e60d959` (same day, 2026-12-09). INSTALL Update step 3 compares board roles and card fields but has no step for a missing `main` line.
- F2: `wait.sh` lines 21–39 store the literal home `Task:` line at start, then each 60 s poll exits 4 on `idle`/`done` or a changed `Task:` line, and wakes on `Status: handoff` + `Relay-To: <role>` on the active card.
- F3: PROTOCOL §6 ("When the Pipeline includes review/audit, implementation waits for `pass`"), GUIDE line 48, README line 24, and `examples/pipelines.md` line 3 state the gate without naming the artifact; the "High-risk change" recipe puts `reviewer: code against spec` after `implementer: implement`.

## Decisions
| # | Astra | Decision | Reason |
|---|---|---|---|
| F1 | major | Confirmed defect, low exposure. Accept. | The main-less template existed only between `46e6b17` and `e60d959` (one day); the practice repo collapsed its board before updating. Still, Update must not leave a board without an arbiter. Smallest fix: one Update step (and the README by-hand note): a board without a `main` line gets an offer to add main per PROTOCOL §11 "Opening" step 3 (board line, `main-planner` from the planner role, standing card), changing nothing else; declined leaves the project unchanged, with a warning that disputes go to the user. |
| F2 | major risk | Confirmed as a static risk, not observed. Accept the convention fix only; severity minor. | It needs acceptance (`done`) and a new task with an identical `Task:` line and the same waiting role within one 60 s poll. Even then the woken agent runs §3 Session Start and reads the new card; the cost is stale conversation context, not wrong state. Fix: PROTOCOL §4 `Task:` "one line, distinct from earlier tasks (add a date for recurring work)". No schema change, no `wait.sh` change. Renaming a running task exiting waits is intended (§10 exit 4). |
| F3 | major | Confirmed wording defect. Accept. | A literal reader could demand a code review before code exists. Fix: "A review of a plan or spec gates implementation; a review of code gates verification and acceptance; a correction returns to the same checker." Align PROTOCOL §6, GUIDE, README, and `examples/pipelines.md` line 3. Recipes already order the steps correctly. |
| F4 | minor | Defer. | GUIDE was just restructured (cold-read 10/10). Rewriting §11 now risks the behavior verified in walkthroughs; revisit with F5 evidence. |
| F5 | minor | Accept, as the second scope. | Useful, but it is new material in this repo, not a defect. A short `docs/regression-checklist.md` listing existing cases (setup, action, expected, evidence, and whether it was example, simulation, or live). |
| F6 | minor | Resolved by existing evidence. No action. | Machine setup already shows exact lines and risk and asks first; Claude Code uses the project's `settings.local.json`; Codex is now recommended per run with no global change (`ba236c9`); agy's machine-wide allow-list is that tool's only option and is disclosed. Manual relay works without any of it. |

Roadmap: (1) agreed: the docs task closes after the user's GitHub render check. (2) partly covered by the recommended scope. (3)–(5) metrics, wider field trials, and a tagged release are the user's call; no recommendation to start them now.

## Recommended next scope (for the user's approval)
One small task: F1 + F2 convention + F3. Files: INSTALL (Update), README (by-hand Update note), PROTOCOL §4 and §6, GUIDE, `examples/pipelines.md` line 3.
Acceptance checks:
1. F1: a scratch art/seo board fixture (from `46e6b17`) updated by an agent following INSTALL: offered main; accepted → `main` line, `main-planner`, standing card, other cards, roles, and memories byte-identical; declined → no changes.
2. F2: grep shows the `Task:` rule in PROTOCOL §4; `wait.sh` unchanged.
3. F3: grep shows one gate wording across PROTOCOL, GUIDE, README, pipelines; a cold-read question "high-risk recipe: when does the code review happen and what does it block?" answered correctly from installed files.
Then, separately: F5 checklist.
