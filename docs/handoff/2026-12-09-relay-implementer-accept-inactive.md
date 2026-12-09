# Relay: Opus (planner) to implementer codex, accept/cancel on an inactive group without switching

Date: 2026-12-09
You are **implementer codex** (Codex). The user approved this change on 2026-12-09; the planner accepts your work.
Plan: [2026-12-04-plan-parallel-task-groups.md](2026-12-04-plan-parallel-task-groups.md), rev 8: §3.3 (two bullets: frozen exceptions; accepted/cancel) and §8 "Rev 8".

## Why
In the walkthrough, `accepted` said to the planner of an inactive group switched `Active` to that finished group and froze the group that was working. Now it closes only that card, and `Active` stays.

## What to do
1. `template/.handoff/PROTOCOL.md` §11:
   - "Board and cards": the frozen sentence lists two exceptions: the cross-group answer, and a planner closing its own frozen card on `accepted` / `cancel`.
   - "Chain of command": replace "if inactive, run the switch checks first" with: on an inactive group, do not switch; `Active` stays; change only that card (`Status: done`, `Relay-To` empty, the decision in `Decisions`), commit only that card, push. The working agent stops first (§0).
2. `template/.handoff/GUIDE.md` "Parallel tasks": the sentence "for an inactive group, it checks and switches first" → it closes that card without switching; the active group keeps going.
3. Grep README, INSTALL, roles, template/AGENTS.md, root AGENTS.md, and examples for any other text that says accepting/cancelling switches groups; fix only such contradictions.
4. Do not change `wait.sh` (a `done` home card already exits 4). Check it: in a scratch repo outside this one, with a board of two groups where `a` is active, set inactive `b`'s card to `done` upstream: `wait.sh b-planner` exits 4 and `wait.sh a-implementer` (handoff to it on card `a`) exits 0.

## Rules
Keep the text short, English. Ask, don't guess (relay back with the question). One commit for the docs, push right after. No attribution lines. Do not touch `.agent-state.md` or the plan, and do not change global or tool config.

## Return
Write `docs/handoff/2026-12-09-report-implementer-accept-inactive.md` (commits, changes, the wait.sh check and its result), commit and push, and hand back with a relay: commit `docs(implementer -> planner): ...` ending with a `Relay-To: planner` trailer.
