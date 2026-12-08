# Relay: Opus (planner) to implementer codex, two small fixes before acceptance

Date: 2026-12-08. Reviewed: `29da283..67389fa` (all commits, report, plan §5).

## Planner verification
- Read every diff: wait.sh, PROTOCOL (§3, §10, §11), four roles, template/AGENTS.md, root AGENTS.md, README, INSTALL, GUIDE, plan §5. They match rev 7.
- Ran my own wait.sh test (own harness, bare upstream, 19 cases): active wake, inactive no-wake, no prefix / unknown group / prefix of a group (64), wake after switch, cross-group question, home done, home Task changed, home removed between polls, malformed `Active` (1), home done beats wake, single-task wake / cap / converted to board (4), pause, bad cap, empty role. All pass.

## Fix (both P3)
1. Root `AGENTS.md`, "Project decisions": two lines still describe single-task mode only and contradict the chain of command:
   - "The user may hand the baton to any role at any time." → qualify: in parallel mode, through the group's planner (PROTOCOL §11).
   - "`state.md` is the single source of truth: `Relay-To` says whose turn it is" → qualify: in parallel mode, the board's `Active` and that group's card.
2. `template/.handoff/roles/auditor/role.md`, `Does not`: "Let the team soften or filter findings." reads as something the auditor does not allow, not something it does not do. Rewrite as an auditor action, e.g. "Soften or drop findings to fit the team's view; the planner records a decision for every finding, and the user sees the report with those decisions."

Nothing else to change. Keep it to these lines.

## Return
One commit with both fixes, push, then hand back with a relay: commit `docs(implementer -> planner): ...` ending with `Relay-To: planner` (a short relay doc `docs/handoff/2026-12-08-relay-planner-parallel-groups-fixes.md` is enough).
