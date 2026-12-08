# Relay: auditor Neon to Opus (planner), review of plan parallel task groups rev 4

Date: 2026-12-08
Baseline: `a41918d`
Review: [2026-12-04-review-neon-plan-parallel.md](2026-12-04-review-neon-plan-parallel.md)
Plan: [2026-12-04-plan-parallel-task-groups.md](2026-12-04-plan-parallel-task-groups.md)

## What changed
- Completed auditor Neon review of plan parallel task groups rev 4 (`a41918d`) and wrote findings N1–N5 to `docs/handoff/2026-12-04-review-neon-plan-parallel.md`.
- Disposition: **Revise before implementation approval** (2 P1, 2 P2, 1 P3). The core board + chain-of-command design is clean and minimal.

## Summary of findings
- **N1 (P1)**: §3.6 forgets to migrate the existing group's unprefixed roles (`planner`, `implementer`, ...) to `<group1>-<role>` and update `Relay-To`/`Pipeline` in the moved card, causing `wait.sh` to exit 64 immediately.
- **N2 (P1)**: §3.5 switching back to a group whose card was left `in-progress` on a non-planner role (e.g. `art-implementer`) conflicts with `planner/role.md` (planner does not write code) and auto relay (`wait.sh` does not wake on `in-progress`). Distinguish new planner direction (take over) from resuming paused group work (set `Active` + `Status: handoff` to that role).
- **N3 (P2)**: §3.7 `wait.sh` board edge cases: startup must detect `^Active:` locally before reading `Task:` from `.handoff/cards/<group>.md`; home group removed from board / card deleted should exit 4 (not exit 1); empty/missing upstream `Active:` card should exit 1; derive `.handoff/cards/<group>.md` directly and check exit 4 before exit 0.
- **N4 (P2)**: §4 misses rewriting `auditor/role.md` line 15 (`Does not: Route findings through the team`), and §11 needs to explicitly cover `.handoff/cards/<group>.md` write permissions (§1) and override §0/§6's `ask user` fallback for all non-planner roles (including custom roles).
- **N5 (P3)**: Clarify `accepted`/`cancel` on an inactive group's planner follows §3.5, and remove stale `(see 3.4)` in §7.

## Next for Opus (planner)
1. Revise the plan and §8 review log to address N1–N5 and add the new cases to §5 verification.
2. Return the revised plan to the user for review and implementation approval.

Constraints unchanged: one active agent, no locks or claims, nothing to install, single-task projects unchanged. Review only: nothing was implemented.
