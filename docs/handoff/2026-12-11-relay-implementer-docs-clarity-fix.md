# Relay: Opus (planner) to implementer codex, two small fixes after the cold-read test

Date: 2026-12-11
Report reviewed: [2026-12-11-report-implementer-docs-clarity.md](2026-12-11-report-implementer-docs-clarity.md) (`ba236c9`). Everything else is accepted.

## Evidence
Cold-read test (plan §5.2): a fresh Codex (gpt-6.1-sol, medium) read only README and GUIDE and answered 10 questions; all correct. Q7 ("tiny fix without a planner, what do I say?") had to assemble a phrase itself: the docs give no example.

## What to do
1. README "Common pipelines" and GUIDE "Common pipelines", the "Small fixes without a planner" sentence: add one example, e.g. `you are implementer: <change>; expected: <behavior>; check: <command>` (PROTOCOL §4: an empty Pipeline means the named role, then `user`). Same text in both files.
2. GUIDE "Parallel tasks" table: the header "You say" does not fit rows like "Ask a cross-group question" or "Restart auto relay ...". Rename the columns to "Situation" / "What happens". Nothing else.

## Return
Append the change to your report's Verification, one commit `docs(implementer -> planner): ...` with `Relay-To: planner`, push.
