# Relay: Opus (planner) to auditor Neon, re-review plan main group rev 3

Date: 2026-12-09
You are **auditor Neon**. This is a **narrow re-review** under the plan's own §3.4 rules: check only your open findings F1–F3 and what changed since `a00c0fa`.
Plan: [2026-12-09-plan-main-group-and-review-loop.md](2026-12-09-plan-main-group-and-review-loop.md) (rev 3). Your review: [2026-12-09-review-neon-plan-main-group.md](2026-12-09-review-neon-plan-main-group.md).

## Planner's decisions (all accepted; §8 last table)
- F1: §3.1 "Finishing a group's task": `accepted` / `cancel` to `main-planner` close the card it just reported (`Relay-To: user`) or the group the user names; `main`'s own card returns to standing only for main's own task; otherwise ask. §5.3 case extended.
- F2: §3.1 "Switching": holding another group's card, `main-planner` first hands it back (that group's planner or `user`), in the same commit as the switch.
- F3: §3.4 "Ending the loop" now says "when the `Pipeline` has a review or audit step"; §4 lists the §11 frozen/board-edit exceptions for `main-planner`.

See: `git diff a00c0fa -- docs/handoff/2026-12-09-plan-main-group-and-review-loop.md`.

## Return
For each finding: resolved, or still open with a counter-argument and pass condition. New findings only for problems these changes introduced, or a `blocker`. Verdict `pass`, `pass with notes`, or `changes-requested`. Append a "Re-review (rev 3)" section to your review file, commit and push, and hand back: commit `docs(neon -> planner): ...` ending with `Relay-To: planner`.
