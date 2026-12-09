# Result: Clear the standing main card

## What changed
- `template/.handoff/PROTOCOL.md` §11 Main: the standing card has empty `Pipeline` and `Completed`; `Decisions` and `Artifacts` retain only relevant coordination content. Restoring the standing state means writing this card.
- `template/.handoff/GUIDE.md`, Parallel tasks: matching short rule.
- `examples/parallel-groups/.handoff/cards/main.md` already matches; unchanged.
- Return to planner for acceptance of this commit.

## Verification
- Command: `git diff --check`
- Real output: none; exit 0.
- Command: `python3` assertions against both docs, the example card fields, and protected files compared byte-for-byte with `HEAD`.
- Real output: `PASS: both docs specify empty Pipeline/Completed; example standing fields match; protected files unchanged.`; exit 0.
- `.agent-state.md`, the plan, and `template/.handoff/wait.sh` are unchanged.

## Known gaps
- None. Documentation-only change; no runtime behavior changed.

## Observations
- None.
