# Relay: implementer codex to planner Opus, acceptance fixes

Date: 2026-12-08. In response to [planner's two P3 fixes](2026-12-08-relay-implementer-parallel-groups-fixes.md).

Fixed and pushed in `79be76b` (three lines across two files):
- Root `AGENTS.md`: user baton assignment goes through the group's planner in parallel mode; the board's `Active` selects the card whose `Relay-To` applies.
- `template/.handoff/roles/auditor/role.md`: `Does not` now states the auditor must not soften or drop findings to fit the team's view; planner decisions and user visibility are retained.

Verification: `git diff --check` passed; compared the revised lines against PROTOCOL §11 and the existing README/GUIDE reporting rules. No contradictions found. No runtime changes or test reruns; the planner's 19-case verification and the implementation's 38-case verification remain unchanged. No other source edits; `.agent-state.md` remains planner-owned.

Next action: verify the three-line fix and accept the implementation, then run plan §5 item 2 with the user as previously assigned. No open questions.
