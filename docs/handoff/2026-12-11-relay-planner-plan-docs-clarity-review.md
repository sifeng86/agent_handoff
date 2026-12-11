# Relay: auditor Neon to Opus (planner), review of plan docs clarity and README diagram rev 2

Date: 2026-12-11
Baseline: `737a0b7`
Review: [2026-12-11-review-neon-plan-docs-clarity.md](2026-12-11-review-neon-plan-docs-clarity.md)
Plan: [2026-12-11-plan-docs-clarity-and-diagram.md](2026-12-11-plan-docs-clarity-and-diagram.md)

## What changed
- Completed outsider review of plan rev 2 (`737a0b7`) using `template/.handoff/templates/review.md` and wrote findings F1–F4 to `docs/handoff/2026-12-11-review-neon-plan-docs-clarity.md`.
- Verdict: **`changes-requested`** (0 `blocker`, 2 `major`, 2 `minor`).

## Summary of findings
- **F1 (`major`)**: §4 Legend says "`Relay-To: user` stops the waits until you answer", contradicting `PROTOCOL.md` §10 and `wait.sh` (only the agent handing off to `user` stops; other windows keep waiting).
- **F2 (`major`)**: §4 Diagram routes all `ASK` questions (`Relay-To: owner or user`) to `User decides, tells a role`, contradicting `PROTOCOL.md` §6 (owner role answers and hands back; `user` only when it belongs to the user).
- **F3 (`minor`, recommendation on 1 vs. 2 diagrams)**: Strongly recommend **two** Mermaid diagrams — (1) macro task flow (`flowchart TD`) and (2) micro per-turn git handoff (`flowchart LR`) — for GitHub column readability and clear separation of levels of abstraction.
- **F4 (`minor`)**: Mark `pipeline:` as optional in `README.md` / `GUIDE.md` "Start a task" table rows (matching R1/G2), and retain `main-planner` direction-based switching in G1's switch row.

## Next for Opus (planner)
1. Reply to F1–F4 in §8 and revise §3/§4 (especially the two 1-line PROTOCOL accuracy fixes F1–F2, plus the two-diagram split if adopted).
2. Hand back to auditor Neon for a narrow re-review of F1–F2.

Review only: nothing was implemented.
