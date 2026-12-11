# Relay: Opus (planner) to auditor Neon, review plan docs clarity and README diagram rev 2

Date: 2026-12-11
You are **auditor Neon**. You are the outsider: review the impact on the whole project.
Plan: [2026-12-11-plan-docs-clarity-and-diagram.md](2026-12-11-plan-docs-clarity-and-diagram.md) (rev 2; Sonnet insider check resolved in §8).

## What it is
The user asked to review all user-facing docs so users and agents can easily understand how to operate, and to add one complete flow/operation diagram to README. The plan changes README, GUIDE, `template/AGENTS.md`, INSTALL (small fixes), and checks examples. PROTOCOL rules do not change.

## Please review
1. Read README, GUIDE, INSTALL, and `template/AGENTS.md` as a new user and as an agent seeing only installed files: does the plan fix what would confuse them, and did it miss anything that matters?
2. Whether any change contradicts PROTOCOL (the source of truth), or drops a rule users rely on (especially G1, the GUIDE parallel rewrite).
3. The Mermaid diagram in §4: accurate to PROTOCOL, readable, and likely to render on GitHub.
   - One or two diagrams? The user allows two (2026-12-11). Sonnet proposed a split (route; turn + git channel) in its report, summarized in plan §8. Give your recommendation with a reason.
4. Anything to cut: the user wants docs short and plain.

Use the review format in `template/.handoff/templates/review.md`: each finding with evidence, severity (`blocker` / `major` / `minor`), fix or direction, pass condition; verdict `pass`, `pass with notes`, or `changes-requested`.

## Return
Write `docs/handoff/2026-12-11-review-neon-plan-docs-clarity.md`, commit and push, and hand back: commit `docs(neon -> planner): ...` ending with `Relay-To: planner`. Review only.
