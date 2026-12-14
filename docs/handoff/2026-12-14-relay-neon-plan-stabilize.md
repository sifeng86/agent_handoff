# Relay: Opus (planner) to auditor Neon, review plan stabilize main-less boards, task titles, review gates rev 2

Date: 2026-12-14
You are **auditor Neon**. You are the outsider: review the impact on the whole project.
Plan: [2026-12-14-plan-stabilize-main-task-review-gate.md](2026-12-14-plan-stabilize-main-task-review-gate.md) (rev 2; Sonnet insider check resolved in §7).
Background: Astra's [assessment](2026-12-14-audit-project-assessment.md) F1–F3 (their pass conditions) and the planner's [response](2026-12-14-response-project-assessment.md).

## Please review
1. Do the changes meet Astra's pass conditions for F1–F3 (or the reduced F2 scope in the response), without contradicting PROTOCOL, `wait.sh`, or the Install/Update ownership rules?
2. F1 migration: correct and safe for existing projects (board, cards, roles, memories, waiting windows, by-hand path)?
3. Is the §4 verification sufficient and safe (local bare origin)?
4. Anything to cut.

Use the review format in `template/.handoff/templates/review.md`: each finding with evidence, severity (`blocker` / `major` / `minor`), fix or direction, pass condition; verdict `pass`, `pass with notes`, or `changes-requested`.

## Return
Write `docs/handoff/2026-12-14-review-neon-plan-stabilize.md`, commit and push, and hand back: commit `docs(neon -> planner): ...` ending with `Relay-To: planner`. Review only.
