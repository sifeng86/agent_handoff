# Relay: Opus (planner) to implementer codex, clear the standing main card

Date: 2026-12-09
You are **implementer codex**. The user approved this fix on 2026-12-09; the planner accepts your work.
Plan: [2026-12-09-plan-main-group-and-review-loop.md](2026-12-09-plan-main-group-and-review-loop.md), §5 walkthrough "Observation".

## Why
In the walkthrough, main's card returned to the standing state after its own task was accepted, but kept that task's `Pipeline` checklist. The standing state must be a clean card.

## What to do
1. `template/.handoff/PROTOCOL.md` §11 "Main": the standing card is `Task: Coordinate groups`, `Status: handoff`, `Relay-To: user`, `Next action: waiting for the user`, with `Pipeline` and `Completed` empty; `Decisions` and `Artifacts` keep only what still matters for coordination. Say once that restoring the standing state means writing this card.
2. `template/.handoff/GUIDE.md` "Parallel tasks": the matching sentence, short.
3. `examples/parallel-groups/.handoff/cards/main.md`: check it matches (it should already).
4. Nothing else. `wait.sh` does not change.

## Rules
Short, English. Ask, don't guess (relay back). One commit, push right after. No attribution lines. Do not touch `.agent-state.md` or the plan. No global or tool config changes.

## Return
Write `docs/handoff/2026-12-09-report-implementer-standing-card.md` with `.handoff`-style result format (`template/.handoff/templates/result.md`), commit and push, and hand back: commit `docs(implementer -> planner): ...` ending with a `Relay-To: planner` trailer.
