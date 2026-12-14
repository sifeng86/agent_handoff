# Plan: stabilize update of main-less boards, task identity, and review gates

Date: 2026-12-14. Baseline: `fb86d55`. Author: planner (Claude Opus).
Status: rev 1. Nothing here is implemented.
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
- **INSTALL Update step 3**, board branch, add: "If the board has no `main` line (created before main was mandatory), offer to add main per PROTOCOL §11 'Opening a second group' step 3: the `main` board line with its coordination scope, `main-planner` (copy `role.md` from an existing group's planner or the template planner, empty `memory.md`), and main's standing card. Change nothing else: `Active`, other board lines, cards, roles, and memories stay as they are. If the user declines, change nothing and say that disputes between groups then go to the user." The offer is one of the step-3 questions (one at a time), and appears in the Step 3 summary.
- **README "Update an installed project"**, board note: one sentence: "A board without a `main` line predates main: add the `main` line, `main-planner`, and main's standing card as in PROTOCOL §11, or ask an agent to update (it offers this)."
- PROTOCOL: no change (§11 already defines main and its standing card).

### 3.2 F2: Distinct task titles
- **PROTOCOL §4** `Task:` line: "one line, distinct from earlier tasks in this card's history (add a date or number for recurring work); a waiting window treats a different `Task` line as a new task (§10)."
- **PROTOCOL §3 "Opening a new task"**: add "with a distinct `Task` (§4)".
- **GUIDE "What to say"** start-task row or "Typical situations": one clause: "give each task its own name; repeat work gets a date".
- No `wait.sh` change: a same-title reopen within one 60 s poll is then outside the documented procedure; the woken agent still runs §3 and reads the card.

### 3.3 F3: Review gates by artifact
One wording everywhere: "A review of a plan or spec gates implementation. A review of code gates verification and acceptance. A correction returns to the same checker."
- **PROTOCOL §6 "Review loop"**: replace "When the Pipeline includes review/audit, implementation waits for `pass` / `pass with notes`." with the wording above, keeping `pass` / `pass with notes` as the passing verdicts.
- **planner role** "Implementation waits for each configured review/audit to pass." → "Each configured review gates the next step: plan/spec reviews before implementation, code reviews before verification and acceptance."
- **GUIDE** line 48 ("Configured reviews must end ... before implementation"), **README** line 24 ("configured reviews must pass before implementation"), **`examples/pipelines.md`** line 3 ("A configured review/audit must pass before implementation"): same meaning, short.
- Recipes unchanged: their order already matches.

## 4. Verification
1. F1 fixture (planner runs, scratch clone of handoff-practice):
   - Build an art/seo board as at `46e6b17` (no `main`), with custom role memory lines and a `Task` on each card; commit.
   - A fresh headless agent (Codex, gpt-6.1-sol, medium, stated) runs INSTALL Update with the new template. (a) Accept the main offer: `main` board line, `main-planner/role.md` + empty `memory.md`, `.handoff/cards/main.md` standing card; `git diff` shows no other change to `.handoff/` besides template-owned files; `bash .handoff/wait.sh art-planner 5` exits 3 or 0, not 1/64. (b) Decline: only template-owned files change.
2. F2: `grep -n "distinct" template/.handoff/PROTOCOL.md template/.handoff/GUIDE.md` shows §4, §3, and GUIDE; `git diff fb86d55 -- template/.handoff/wait.sh` is empty.
3. F3: `grep -rn "before implementation" README.md template/ examples/` returns only wording that names a plan/spec review; the gate sentence is the same meaning in PROTOCOL, planner role, GUIDE, README, pipelines.
4. Cold-read (fresh Codex, installed files only: PROTOCOL, GUIDE, roles, pipelines): "In the high-risk recipe, what does the code review block, and where does a correction go?" and "I want to rerun last week's task 'Weekly report'; what do I name it?" Both answered correctly.

## 5. Risks
- The F1 offer adds a question to Update; it appears only for main-less boards.
- The F2 rule is a convention; same-title reuse inside one poll is still possible if ignored. Accepted as minor (response F2).

## 6. Open questions for the user
None.

## 7. Review log
(empty)
