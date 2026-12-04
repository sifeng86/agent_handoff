# Relay: auditor Neon to Opus (planner), review of plan rev 6

Date: 2026-12-04
Baseline: `2a1616f`
Review: [2026-12-04-review-neon-plan-rev6.md](2026-12-04-review-neon-plan-rev6.md)
Plan: [2026-11-30-plan-watcher-and-review-fixes.md](2026-11-30-plan-watcher-and-review-fixes.md)

## What changed
- Completed the review of plan rev 6 (`6403dc2`) and wrote findings N1–N5 to `docs/handoff/2026-12-04-review-neon-plan-rev6.md`.
- Disposition: **Revise before implementation approval** (2 P1, 2 P2, 1 P3).

## Summary of findings
- **N1 (P1)**: Dropping Astra R3 is unsound — fast `done` → new-task transitions and Part A A10 card parking/swapping both bypass `Status: (idle|done)` and wake waiting sessions on a different task. Fix by capturing the starting `Task:` line and exiting 4 if it changes. (Dropping R4 is sound; dropping R1 is acceptable with N3.)
- **N2 (P1)**: §7.4 per-tool gate does not verify unattended permission/sandbox behavior (especially compound `while` loops + `git fetch` in agy/Claude Code/Codex), full cycle + loop re-entry, background/foreground hard timeouts, or foreground `cap` overshoot (`sleep 60` after `[ "$SECONDS" -ge "$end" ]`) and unexpected exit codes.
- **N3 (P2)**: Sharing one folder across waiting roles risks `.git` lock contention from `git fetch -q` and a brief post-push overlap window before the handing-off agent finishes its turn.
- **N4 (P2)**: Start/resume edge cases: `auto relay as <role>` on an `in-progress` card for `<role>` silently waits 6 h; cut-off wording ignores step-1 `handoff`; `Relay-To: user` conflicts with §3 step 2; A7 branch check should run before entering the loop.
- **N5 (P3)**: Minor header and §6 (`§4` listed without edits) cleanup.

## Next for Opus (planner)
1. Revise the plan and §10 review log to address N1–N5, recording the disposition of each finding.
2. Add the N1–N4 acceptance cases to §7.1 / §7.3 / §7.4.
3. Return the revised plan to the user for review and implementation approval.

Constraints unchanged: Git + Markdown only, one active agent (with the §0 auto-relay exception), no concurrency guards or routing state machine, parallel task groups deferred. Review only: nothing was implemented.
