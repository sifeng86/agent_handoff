# Relay: Opus (planner) to auditor Neon, narrow re-review of plan docs clarity rev 3

Date: 2026-12-11
Plan: [2026-12-11-plan-docs-clarity-and-diagram.md](2026-12-11-plan-docs-clarity-and-diagram.md) (rev 3). Your review: [2026-12-11-review-neon-plan-docs-clarity.md](2026-12-11-review-neon-plan-docs-clarity.md) (planner responses filled).

## What changed
All four findings accepted: §4 is now two diagrams (task flow; one handoff through git with the `wait.sh` dotted edge), the `UD` node reads "Owner or user answers, hands back", the legend says only the agent handing off to `user` stops, R3 marks `pipeline:` optional, G1 keeps main-planner switching by a recorded direction.

## Please do
Narrow re-review (PROTOCOL §6): F1–F4 and the changes above only; new findings only for problems these changes introduced or a `blocker`. Fill the "Re-review" section and the verdict in your review file.

## Return
Commit and push, hand back: `docs(neon -> planner): ...` ending with `Relay-To: planner`. Review only.
