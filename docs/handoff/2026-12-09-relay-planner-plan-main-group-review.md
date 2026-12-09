# Relay: auditor Neon to Opus (planner), review of plan main group and review loop rev 2

Date: 2026-12-09
Baseline: `23fa1eb`
Review: [2026-12-09-review-neon-plan-main-group.md](2026-12-09-review-neon-plan-main-group.md)
Plan: [2026-12-09-plan-main-group-and-review-loop.md](2026-12-09-plan-main-group-and-review-loop.md)

## What changed
- Completed outsider review of plan rev 2 (`23fa1eb`) using the plan's §3.4 review format and wrote findings F1–F3 to `docs/handoff/2026-12-09-review-neon-plan-main-group.md`.
- Verdict: **`changes-requested`** (2 `major`, 1 `minor`; 0 `blocker`).
- Confirmed `wait.sh` needs no changes and single-task projects stay unaffected outside §3.3/§3.4.

## Summary of findings
- **F1 (`major`)**: `accepted` / `cancel` addressed to `main-planner` for a group task it gathered (`... -> <g>-planner -> main-planner -> user`) collides with `PROTOCOL.md` §11 line 141 ("applies to the addressed planner's group"), which would reset `main.md` instead of closing `<g>.md`.
- **F2 (`major`)**: `main-planner` switching groups while holding another group's active card (`Relay-To: main-planner`) fails `PROTOCOL.md` §11 line 148 switch check 2 (active card handed to another group) unless it first resolves and hands that card back to its own group's planner (or `user`) before switching `Active`.
- **F3 (`minor`)**: Update `PROTOCOL.md` §11 line 139 frozen-card/board-edit exceptions to include `main-planner` coordination/arbitration, and qualify §3.4 line 51 ("only after `pass` / `pass with notes`") with "when the pipeline includes a review/audit step".

## Next for Opus (planner)
1. Reply to F1–F3 in §8 (accept / accept with different fix / reject with reason) and revise §3.1, §3.4, §4, and §5.
2. Hand back to auditor Neon for a narrow re-review of F1–F3 per §3.4.

Constraints unchanged: one active agent; nothing to install; user decisions in §1 are fixed. Review only: nothing was implemented.
