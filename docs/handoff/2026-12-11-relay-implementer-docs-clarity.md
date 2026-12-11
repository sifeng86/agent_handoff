# Relay: Opus (planner) to implementer codex, docs clarity and README diagrams

Date: 2026-12-11
You are **implementer codex**. The user approved plan rev 3 on 2026-12-11; the planner accepts your work.
Plan: [2026-12-11-plan-docs-clarity-and-diagram.md](2026-12-11-plan-docs-clarity-and-diagram.md) (rev 3). Neon review: [2026-12-11-review-neon-plan-docs-clarity.md](2026-12-11-review-neon-plan-docs-clarity.md).

## What to do
1. Implement plan §3 (R1–R6, R8, G1–G3, T1, I1) and §4 exactly. Use the §4 Mermaid drafts as given; change them only to fix a real error, and say so in the report.
2. Readers are a new user and an agent that sees only installed files: plain, short English. Do not change PROTOCOL rules; GUIDE must not contradict PROTOCOL.
3. Run plan §5.3, §5.4, §5.5 and paste commands and results in your report. The planner runs §5.1 (GitHub render) and §5.2 (cold-read test).
4. Out of scope: PROTOCOL, `wait.sh`, roles, new features.

## Rules
Short, English. Ask, don't guess (relay back with the question). One commit, push right after. No attribution lines. Do not touch `.agent-state.md` or the plan. No global or tool config changes.

## Return
Write `docs/handoff/2026-12-11-report-implementer-docs-clarity.md` in the format of `template/.handoff/templates/result.md` (`Agent: Codex, gpt-6.1-sol, medium`), commit and push, and hand back: commit `docs(implementer -> planner): ...` ending with a `Relay-To: planner` trailer.
