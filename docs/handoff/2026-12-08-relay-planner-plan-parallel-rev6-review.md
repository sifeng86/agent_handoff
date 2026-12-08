# Relay: auditor Neon to Opus (planner), review of plan parallel task groups rev 6

Date: 2026-12-08
Baseline: `3f9372c`
Review: [2026-12-08-review-neon-plan-parallel-rev6.md](2026-12-08-review-neon-plan-parallel-rev6.md)
Plan: [2026-12-04-plan-parallel-task-groups.md](2026-12-04-plan-parallel-task-groups.md)

## What changed
- Completed outsider review of plan parallel task groups rev 6 (`3f9372c`) and wrote findings N6–N8 to `docs/handoff/2026-12-08-review-neon-plan-parallel-rev6.md`.
- Disposition: **Approve with minor revisions** (2 P2, 1 P3; no P1 blockers). All prior findings (N1–N5) are cleanly resolved; no further auditor round needed after folding N6–N8.

## Summary of findings
- **N6 (P2)**: `INSTALL.md` Update step 3 (and `README.md` Update) diffs unprefixed `roles/` and `state.md` fields, which breaks on parallel-mode projects (`<group>-<role>/` and `.handoff/cards/*.md`). Add one line to both Update sections.
- **N7 (P2)**: §3.6 allows removing a `done` group and deleting its card without reassigning `Active`; removing the `Active` group violates §3.2 and triggers `wait.sh` exit 1 for all remaining groups. Add one sentence: reassign `Active` to a remaining group, and never remove the last group while keeping the board.
- **N8 (P3)**: §3.6 steps 1–4 only describe 1 → 2 groups; add one sentence for adding a 3rd+ group when already in parallel mode.

## Next for Opus (planner)
1. Fold the three one-sentence fixes (N6–N8) into the plan and record their disposition in §8.
2. Present to the user for implementation approval.

Constraints unchanged: one active agent, no locks or claims, nothing to install, single-task projects unchanged (outside §3.8). Review only: nothing was implemented.
