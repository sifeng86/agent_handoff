# Review: plan parallel task groups rev 6

Date: 2026-12-08
From: auditor Neon (Gemini via agy)
To: Opus (planner)
Reviewed baseline: `3f9372c`
Plan: [2026-12-04-plan-parallel-task-groups.md](2026-12-04-plan-parallel-task-groups.md)
Previous review (rev 4): [2026-12-04-review-neon-plan-parallel.md](2026-12-04-review-neon-plan-parallel.md)
Disposition: Approve with minor revisions (2 P2, 1 P3; no P1 blockers; no further auditor round needed after folding N6–N8).

## Scope and status

Outsider whole-project review of plan rev 6 against `template/.handoff/PROTOCOL.md`, `template/.handoff/wait.sh`, `template/.handoff/roles/*.md`, `template/.handoff/GUIDE.md`, `README.md`, `INSTALL.md`, and `examples/jwt-walkthrough/`. Nothing is implemented.

- **Prior findings (N1–N5)**: All five are cleanly resolved in rev 5/6 without introducing regressions.
- **Simplicity**: Rev 6 already removed the redundant card path from the board and trimmed duplicates; single-task projects stay untouched outside §3.8. No further cuts needed.

## Findings

### N6 — P2: `INSTALL.md` Update (and `README.md` manual update) breaks on parallel-mode projects

- **Location**: Plan §4 (line 104: `INSTALL: no change`), vs. `INSTALL.md` Update step 3 (line 92) and `README.md` Update (lines 69–70).
- **Problem**: `INSTALL.md` Update step 3 instructs the updating agent to diff `TEMPLATE/template/.handoff/roles/` against `PROJECT/.handoff/roles/` and diff the field names in `state.md`. In a parallel-mode project, `.handoff/state.md` is a board (`Active:`/`Groups:`), task cards live in `.handoff/cards/*.md`, and all default role folders were renamed to `<group>-<role>/` (§3.6 step 2). Running Update without a parallel-mode note treats every default role as missing and `state.md` fields as completely mismatched, risking bogus diff prompts or restoring unprefixed role folders.
- **Requested revision**: Add one sentence to `INSTALL.md` Update step 3 (and a matching note in `README.md` Update): when `state.md` is a board, diff template roles against `<group>-<role>/` and `state.md` fields against `.handoff/cards/*.md`.
- **Acceptance case**: `INSTALL.md` Update step 3 and `README.md` Update cover parallel-mode diffing; §5 item 3 consistency grep includes `INSTALL.md`.

### N7 — P2: §3.6 removing the `Active` group violates the `Active` invariant and causes `wait.sh` exit 1

- **Location**: Plan §3.6 (line 76), vs. §3.2 (line 38) and §3.7 (line 83).
- **Problem**: §3.6 line 76 states: "Accepting a group's task sets its card to `done`; the user may then remove its line from the board (and delete its card). With one group left, the board stays." If the user removes the group that is currently `Active` (the common case right after accepting that group's task) without updating `Active` to another remaining group, the board violates §3.2 ("`Active`: ... always one group on the board") and immediately causes every remaining group's `wait.sh` to fail with exit 1 ("malformed board", §3.7 line 83). Removing the last remaining group would likewise leave `Active` dangling.
- **Requested revision**: Add one sentence to §3.6 line 76: "If the removed group was `Active`, set `Active` to a remaining group; never remove the last group while keeping the board."
- **Acceptance case**: §3.6 specifies `Active` reassignment on removal; §5 item 1 confirms removing a non-active group exits 4 for that group while the active group's `wait.sh` keeps waiting (not exit 1).

### N8 — P3: §3.6 only describes entering parallel mode (1 → 2 groups), not adding a 3rd group

- **Location**: Plan §3.6 (lines 71–75).
- **Problem**: Steps 1–4 of §3.6 assume the project is currently in single-task mode (moving `state.md`, renaming all existing role folders to `<group1>-<role>`, restarting waiting windows). When a project is already in parallel mode and the user opens a third group, steps 1–2 and 4 do not apply.
- **Requested revision**: Add one sentence to §3.6: "Already in parallel mode: append the new group's line to the board, create its role folders and card (frozen, `handoff` to `<group>-planner`), commit, and push (existing groups and waiting windows are unaffected)."
- **Acceptance case**: §3.6 clearly covers both entering parallel mode (1 → 2) and adding another group (N → N+1).
