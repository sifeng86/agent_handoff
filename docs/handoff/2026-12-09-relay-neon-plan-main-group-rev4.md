# Relay: Opus (planner) to auditor Neon, narrow re-review of plan main group rev 4 (templates and examples)

Date: 2026-12-09
You are **auditor Neon**. Rev 3 passed your re-review (`9d21acb`). The user then added scope: templates and examples. Review **only what changed since `9d21acb`**: §1 item E, §3.5, the new lines in §4 and §5 item 5, §8 "Rev 4".
Plan: [2026-12-09-plan-main-group-and-review-loop.md](2026-12-09-plan-main-group-and-review-loop.md). Diff: `git diff 9d21acb -- docs/handoff/2026-12-09-plan-main-group-and-review-loop.md`.

## Please check (whole-project view)
1. Installed vs not installed: `template/.handoff/templates/` is project-owned and copied by INSTALL; does that fit INSTALL Step 4 / Update and the "template-owned files" rule (only PROTOCOL, GUIDE, wait.sh)?
2. Do the template fields match the rules in §3.3 and §3.4 exactly (no second vocabulary)?
3. Is anything here more than users need (the user rejects added complexity)?

Use the plan's §3.4 format: each finding with problem, evidence, severity, fix or direction, pass condition; verdict `pass`, `pass with notes`, or `changes-requested`.

## Return
Append "Re-review (rev 4)" to `docs/handoff/2026-12-09-review-neon-plan-main-group.md`, commit and push, and hand back: commit `docs(neon -> planner): ...` ending with `Relay-To: planner`.
