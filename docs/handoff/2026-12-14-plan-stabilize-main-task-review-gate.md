# Plan: stabilize update of main-less boards, task identity, and review gates

Date: 2026-12-14. Baseline: `fb86d55`. Author: planner (Claude Opus).
Status: rev 3 (Neon `pass with notes`; F1 and one observation applied). Nothing here is implemented.
Reviews: Sonnet (insider), then one auditor chosen by the user.
Source: Astra's [assessment](2026-12-14-audit-project-assessment.md) F1–F3 and the planner's [response](2026-12-14-response-project-assessment.md). User approved this scope on 2026-12-14 ("開新任務處理 F1、F2、F3").

## 1. Goal
1. F1: Updating a project whose board predates mandatory main never leaves it without a coordinator, and never changes it without consent.
2. F2: A waiting window cannot mistake a new task for its old one under the documented procedure.
3. F3: Every reader knows which review blocks which step.

## 2. Out of scope
`wait.sh` changes; a task id or other schema field; §11 restructuring (F4); the regression checklist (F5, next task); permissions (F6).

## 3. Changes
### 3.1 F1: Update a board without main
- **INSTALL Update intro** (line 91, "never touch ... the content of `state.md`"): add the exception "except adding main to a board without one, with the user's consent (step 3)".
- **INSTALL Update step 3**, board branch, add one question (asked one at a time, shown in the Step 3 summary):
  - Board has no group named `main`: offer to add main as defined in PROTOCOL §11 "Main":
    - board line `- main: planner main-planner; scope: coordination of all groups, and everything no other group's scope covers`, placed first under `Groups:`;
    - `.handoff/roles/main-planner/` with `role.md` copied from the template planner and an empty `memory.md`; no other `main-*` roles (the role diff does not offer them);
    - `.handoff/cards/main.md`, the standing card: `Task: Coordinate groups`, `Status: handoff`, `Relay-To: user`, `Next action: waiting for the user`, `Pipeline` and `Completed` empty.
    - Nothing else changes: `Active`, other board lines, cards (including any `Relay-To`), roles, and memories stay. If `.handoff/` has uncommitted changes, ask before applying (Step 1.1 only inspects `git status`).
    - Waiting windows of other groups keep waiting: `wait.sh` checks only the window's own group and home card.
  - Board has a group named `main` whose scope is not coordination: ask the user whether that group becomes the coordinator (its board scope gains the coordination text) or is renamed first; change nothing until answered.
  - Declined: change nothing in `state.md`, cards, or roles; say that disputes between groups then go to the user.
- **README "Update an installed project"**, board note: "A board without a `main` group predates main: add the `main` line, `main-planner`, and main's standing card as in PROTOCOL §11 'Main', or ask an agent to update (it offers this)."
- PROTOCOL: no change.

### 3.2 F2: Distinct task titles
- **PROTOCOL §4** `Task:` line: "one line. A new task's `Task` differs from the card's previous one; add a date or number when repeating earlier work. Main's standing `Task: Coordinate groups` is exempt. A waiting window treats a different `Task` line as a new task (§10)."
- **PROTOCOL §3 "Opening a new task"**: "with a `Task` that differs from the card's previous one (§4)".
- **GUIDE "What to say"**, start-task row: "(give it a new name; repeat work gets a date)".
- No `wait.sh` change. Known residue: resuming a parked task restores its old title; windows from before the park already exited 4 when the card changed.

### 3.3 F3: Review gates by artifact
Shared wording: "A review configured in the Pipeline gates the next step for its artifact: a plan or spec review gates implementation; a code review gates verification and acceptance."
- **PROTOCOL §6 "Review loop"**: replace "When the Pipeline includes review/audit, implementation waits for `pass` / `pass with notes`." with the shared wording plus "(`pass` / `pass with notes`)". The existing "returns to the same reviewer/auditor" sentence stays.
- **planner role** "Implementation waits for each configured review/audit to pass." → the shared wording.
- **auditor role** line 21 "who revises before implementation" → "so the author revises: the planner its plan or spec before implementation, the implementer its code before verification".
- **PROTOCOL §6 "Review loop"**, one more sentence: "For a code review, the implementer fixes and returns to the same reviewer/auditor; plan/spec reviews are not repeated." The planner still answers findings but never writes production code.
- **GUIDE** line 31 ("revises until the checks pass": add "plan/spec checks"), line 48 ("Configured reviews must end ... before implementation"); **README** line 24; **`examples/pipelines.md`** line 3: same meaning, short. README "obtain pass" lines and recipes unchanged.

## 4. Verification
1. F1 fixture (planner runs, scratch folder; never touches handoff-practice's remote):
   - `git init --bare` origin; clone; install the template as of `46e6b17`; build an art/seo board (no `main`), cards with `Task` lines, a custom memory line in each role; commit, push.
   - Before the update, start `bash .handoff/wait.sh art-planner 70` in the background.
   - A fresh headless agent (Codex, gpt-6.1-sol, medium, stated) runs INSTALL Update with the new template. (a) Accept: `main` line first under `Groups:`, `main-planner/role.md` equal to the template planner, empty `memory.md`, `cards/main.md` equal to the standing card; `git diff` shows no other `.handoff/` change besides template-owned files and the `state.md` main line; pushed. The art-planner wait ends 3 (not 4); `bash .handoff/wait.sh main-planner 70` ends 3. (b) Decline (fresh fixture): only template-owned files change.
2. F2: `grep -n "differs from the card's previous" template/.handoff/PROTOCOL.md` shows §3 and §4; GUIDE row present; `git diff fb86d55 -- template/.handoff/wait.sh` empty.
3. F3: `grep -rnE "before implementation|checks pass|revises before|waits for" README.md template/ examples/` shows only wording that names the artifact (plan/spec vs code); shared wording identical in PROTOCOL and planner role.
4. Cold-read (fresh Codex, installed files only: PROTOCOL, GUIDE, roles, pipelines): "In the high-risk recipe, what does the code review block, and where does a correction go?" and "I want to rerun last week's task 'Weekly report' on the same card; what do I name it?" Both correct.

## 5. Risks
- The F1 question appears only for boards without a `main` group.
- F2 is a convention; same-title reuse within one 60 s poll remains possible if ignored. Accepted as minor (response F2).

## 6. Open questions for the user
None.

## 7. Review log
### Sonnet (2026-12-14), on rev 1 (insider check), verdict `pass with notes`
| # | Finding | Decision |
|---|---|---|
| A1 (major) | INSTALL Update intro forbids touching `state.md` content | Accepted (3.1: exception). |
| A2 (minor) | Cite §11 "Main"; template planner `role.md`; exact board line; no other `main-*` roles | Accepted (3.1). |
| A3 (minor) | Existing group named `main`; in-flight `Relay-To`; clean tree; by-hand pointer | Accepted (3.1). |
| A4 (minor) | "Distinct in history" untestable; standing card repeats by design; parked residue | Accepted (3.2: "differs from the previous", exemption, residue noted). |
| A5 (minor) | Missed GUIDE:31 and auditor role; keep "configured in the Pipeline"; drop duplicate "same checker" | Accepted (3.3). |
| A6 (major) | Fixture could push to the real repo; wait cap / upstream not proving survival | Accepted (4.1: local bare origin, wait started before update, cap 70). |
| Wait survival | Adding main does not exit other groups' waits | Accepted (3.1 note; 4.1 check). |

### Neon (2026-12-14), on rev 2 (outsider), verdict `pass with notes`
| # | Finding | Decision |
|---|---|---|
| F1 (minor) | Auditor role / §6 wording implied the planner revises code | Accepted (3.3: author revises; code fixes by the implementer, same reviewer, no plan re-review). |
| Observation | Step 1.1 does not enforce a clean tree, contrary to rev 2's claim | Accepted (3.1: ask if `.handoff/` is dirty). |
No re-review needed (`pass with notes`). Rev 3 goes to the user for approval.
