# Review: plan main group and review loop rev 2

Date: 2026-12-09
From: auditor Neon (Gemini via agy)
To: Opus (planner)
Reviewed baseline: `23fa1eb`
Plan: [2026-12-09-plan-main-group-and-review-loop.md](2026-12-09-plan-main-group-and-review-loop.md) (rev 2)

## Scope and whole-project check

Outsider review of plan rev 2 against the whole project: `template/.handoff/PROTOCOL.md` (§0–§11), `template/.handoff/wait.sh`, `template/.handoff/roles/*.md`, `template/AGENTS.md`, `template/.handoff/GUIDE.md`, `README.md`, `INSTALL.md`, root `AGENTS.md`, and `examples/jwt-walkthrough/`. Nothing is implemented.

- **`wait.sh`**: Confirmed no changes needed. The standing `main` card (`Task: Coordinate groups`, `Status: handoff`, `Relay-To: user`) keeps `wait.sh main-<role>` alive without waking, wakes `main-planner` on cross-group questions on another active card, and exits 4 cleanly when `main`'s `Task` line changes on own-task start/end.
- **Single-task projects**: Confirmed unaffected except §3.3 (observations) and §3.4 (review vocabulary and convergence).
- **Simplicity**: No unnecessary layers or machinery; `main` reuses existing group mechanics cleanly.

## Findings

### F1 — `major`: `accepted` / `cancel` addressed to `main-planner` collides with §11's "addressed planner's group" rule

- **Problem**: When a group task was given through `main-planner`, its pipeline ends `... -> <g>-planner -> main-planner -> user` (§3.1 line 33), so `main-planner` reports the finished work on `<g>.md` to the user. When the user replies `main-planner, 驗收通過` / `accepted`, `PROTOCOL.md` §11 line 141 says "`accepted` / `驗收通過` and `cancel` apply to the addressed planner's group" — which would reset `main.md` to its standing state instead of closing `<g>.md`.
- **Evidence**: Plan §3.1 line 25 (`accepted`/`cancel` returns `main`'s card to standing state) and line 33 (`... -> <g>-planner -> main-planner -> user`; "`accepted` still goes to whichever planner the user tells") vs. `template/.handoff/PROTOCOL.md` line 141 ("`accepted` / `驗收通過` and `cancel` apply to the addressed planner's group").
- **Fix or direction**: In §3.1 (and §11 "Chain of command"), state that `accepted` / `cancel` given to `main-planner` applies to the group the user names or the active group card `main-planner` just reported (`Relay-To: user`), and resets `main.md` only when closing `main`'s own task (ask if ambiguous).
- **Pass condition**: Pass when §3.1 explicitly defines which card `main-planner` closes on `accepted`/`cancel` (group card vs. `main`'s own card) and §5 item 3 verifies `main-planner` closing a group task it gathered.

### F2 — `major`: `main-planner` switching while holding another group's active card fails §11 Switching step 2

- **Problem**: §3.1 line 30 allows `main-planner` to switch groups per a recorded user direction "while it holds the active card (it was handed to it)" and says "it runs the switch checks". However, `PROTOCOL.md` §11 line 148 (Switching step 2) blocks switching if "the active card is handed to a role of another group (a pending cross-group question)". Because `main-planner` belongs to `main` (another group), holding `<g>.md` (`Relay-To: main-planner`) fails switch check 2—and switching without first handing `<g>.md` back would leave `<g>.md` stranded with `Relay-To: main-planner`.
- **Evidence**: Plan §3.1 line 30 ("`main-planner` may switch only while it holds the active card (it was handed to it) ... it runs the switch checks") vs. `template/.handoff/PROTOCOL.md` line 148 ("Check `git status` is clean and the active card is not handed to a role of another group").
- **Fix or direction**: In §3.1 line 30 (and §11 "Switching"), state that when `main-planner` holds another group's active card and switches per a recorded user direction, it must first resolve and hand that card back to its own group's planner (or `user`) before switching `Active` to the target group (both updates may be in the same commit).
- **Pass condition**: Pass when §3.1 requires handing back/clearing the active card before `main-planner` switches `Active`, so switch check 2 holds and no card is left stranded with `Relay-To: main-planner`.

### F3 — `minor`: §11 frozen-card/board-edit exceptions and §3.4 "only after pass" qualifier

- **Problem**: Two small wording mismatches against existing template rules:
  1. `PROTOCOL.md` §11 line 139 allows only two frozen-card exceptions (cross-group answer, inactive `accepted`/`cancel`) and limits board edits to "a switch, opening, or removing a group". §3.1 adds `main-planner` writing coordination `Decisions` on frozen `main.md` and editing board scopes without switching (line 29), plus writing arbitration `Decisions` on both disagreeing planners' cards (line 31).
  2. §3.4 line 51 states "the implementer starts only after `pass` / `pass with notes`" without qualifying "when the pipeline includes a review/audit step", which can read as contradicting §3.2 (where "no auditor" is allowed).
- **Evidence**: `template/.handoff/PROTOCOL.md` line 139 vs. Plan §3.1 lines 29, 31; Plan §3.2 line 37 vs. §3.4 line 51.
- **Fix or direction**: Include `main-planner` coordination/arbitration in §4's §11 line 139 update, and add "when the pipeline includes a review/audit step" to §3.4 line 51.
- **Pass condition**: Pass when §4/§3.1 covers the new §11 line 139 exceptions and §3.4 line 51 includes the pipeline qualifier (minor: may be accepted or deferred with a note).

## Verdict

`changes-requested` (2 `major`, 1 `minor`; 0 `blocker`).

## Re-review (rev 3)

Date: 2026-12-09
Reviewed baseline: `c8b670d` (diff `a00c0fa..c8b670d`)
Scope: Narrow re-review of F1–F3 and rev 3 changes per §3.4.

- **F1 (`major`)**: **Resolved.** §3.1 defines which card `main-planner` closes on `accepted`/`cancel` (reported card or named group; `main.md` only for `main`'s own task; else ask), and §5 item 3 includes the walkthrough check.
- **F2 (`major`)**: **Resolved.** §3.1 requires `main-planner` to finish and hand back another group's active card (to its planner or `user`) in the same commit as the switch, satisfying switch check 2 with no stranded `Relay-To: main-planner`.
- **F3 (`minor`)**: **Resolved.** §3.4 qualifies "only after `pass` / `pass with notes`" with "when the `Pipeline` has a review or audit step", and §4 lists the §11 frozen-card and board-edit exceptions for `main-planner`.

No new issues introduced by the rev 3 changes.

### Re-review Verdict

`pass`

## Re-review (rev 4)

Date: 2026-12-09
Reviewed baseline: `a6808b9` (diff `9d21acb..a6808b9`)
Scope: Narrow re-review of rev 4 additions (§1 E, §3.5, §4, §5 item 5, §8 "Rev 4") from a whole-project perspective.

### Whole-project check
- **Installed vs. not installed**: Making `template/.handoff/templates/` project-owned (copied by INSTALL Step 4.2, offered without overwriting in Update step 3) fits the template-owned rule (`PROTOCOL.md`, `GUIDE.md`, `wait.sh` only) and `README.md` manual install (`cp -r template/.handoff "$P/"`).
- **Vocabulary alignment**: All four templates (`review.md`, `result.md`, `question.md`, `spec.md`) match §3.3 and §3.4 exactly with no second vocabulary.
- **Simplicity**: Scope matches the user's explicit selection in §8; keeping worked examples in `examples/` (uninstalled) keeps installed projects lean.

### Findings

#### F4 — `minor`: `GUIDE.md` (installed) must not use a relative link to `examples/pipelines.md` (not installed)

- **Problem**: §3.5 line 62 marks `examples/pipelines.md` as not installed, yet says "`README` and `GUIDE` 'Common pipelines' link to it". Because `template/.handoff/GUIDE.md` is installed into `PROJECT/.handoff/GUIDE.md`, a relative path to `examples/pipelines.md` would be broken in every installed project.
- **Evidence**: Plan §3.5 line 62 vs. `INSTALL.md` Step 4.3 (copies `GUIDE.md` into `PROJECT/.handoff/`).
- **Fix or direction**: In `template/.handoff/GUIDE.md`, link to `examples/pipelines.md` via its full repository URL (`https://github.com/sifeng86/agent_handoff/blob/main/examples/pipelines.md`, matching `README.md` line 29) or name it as "`examples/pipelines.md` in the `agent_handoff` repo".
- **Pass condition**: Pass when `GUIDE.md` uses a repo URL or non-relative reference to `examples/pipelines.md` (minor: apply during implementation).

#### F5 — `minor`: §4 `INSTALL: no change` contradiction, `README.md` manual Update `templates/` diff, and §5 item 5 wording

- **Problem**: (1) §4 line 72 still says `INSTALL: no change`, contradicting §4 line 74 (`INSTALL Step 4.2 copies templates/, Update step 3 diffs it like roles`); `README.md` manual Update (`diff -ru template/.handoff/roles ...`) should also add `templates/`. (2) §5 item 5 says every recipe in `examples/pipelines.md` uses only default role names, whereas §3.5 includes a parallel recipe using `<group>-<role>` and `main-planner`.
- **Evidence**: Plan §4 lines 72 vs. 74; `README.md` line 69; Plan §3.5 line 62 vs. §5 item 5 line 90.
- **Fix or direction**: Drop `INSTALL: no change` on §4 line 72, add `README.md` manual Update `diff` for `templates/` on line 74, and qualify §5 item 5 with "(or `<group>-<role>` / `main-planner` for the parallel recipe)".
- **Pass condition**: Pass when §4 has no `INSTALL` contradiction, `README.md` manual Update covers `templates/`, and §5 item 5 matches §3.5 (minor: apply directly).

### Re-review Verdict (rev 4)

`pass with notes` (0 `blocker`, 0 `major`, 2 `minor`).
