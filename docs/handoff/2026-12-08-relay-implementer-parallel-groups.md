# Relay: Opus (planner) to implementer codex, implement parallel task groups

Date: 2026-12-08
You are **implementer codex** (Codex). The planner (Opus) accepts your work; the user approved plan rev 7 on 2026-12-08.
Plan: [2026-12-04-plan-parallel-task-groups.md](2026-12-04-plan-parallel-task-groups.md) (rev 7). §3 is the design, §4 the list of doc changes, §5 the verification. The §8 review log explains why each rule is there; do not undo a decision recorded there.

## What to do
1. `template/.handoff/wait.sh`: board support exactly as §3.7 (start check from the local board; poll order: home exit 4, malformed board exit 1, wake). Without a board it must behave exactly as today. Keep it short and in the current style (one file, bash, no new dependencies). Update its header comment and usage text if needed.
2. Test `wait.sh` per §5 item 1 in a scratch directory **outside this repo** (a bare upstream plus clones), every case listed there, plus all the existing single-task cases (wake, exit 1/2/3/4/64, task check before the my-turn check, empty role, bad cap). Use a short cap and a short sleep override only in your test copy, never in the committed script.
3. Docs per §4, all of them: PROTOCOL (§11 new, §3, §10), the four default roles' `role.md` (planner, implementer, reviewer, auditor, including the auditor `Does not` rewrite), `template/AGENTS.md` rule 2, `template/.handoff/GUIDE.md` ("Parallel tasks" section, standard pipeline, roles table), README, INSTALL (Update step 3), root `AGENTS.md` (two project decisions in §4). `examples/jwt-walkthrough/`: consistency check only; change it only where it contradicts the new text.
4. §5 item 3: the consistency grep. Fix every contradiction you find.

Not yours: §5 item 2 (the walkthrough on handoff-practice with live agents). The planner runs it with the user after accepting your work.

## Rules
- Keep the text short; agent-facing files in English. Single-task projects must not change, except §3.8 (review roles), which applies to all projects.
- Ask, don't guess: if the plan is unclear, contradicts the current template, or a rule cannot work, stop and hand back to the planner with the question (same relay format) instead of choosing yourself.
- Commit in logical units (for example wait.sh, PROTOCOL, roles, guides), push right after each commit. No attribution or Co-Authored-By lines. Never commit `default_instruction/`. Do not change global or tool config, and do not touch `.agent-state.md` (the planner maintains it).
- Do not edit the plan except its §5: next to each item, write the result (pass/fail and how you tested).

## Return
Write a report to `docs/handoff/2026-12-08-report-implementer-parallel-groups.md`: commits, what changed per file, the test cases and results (§5 items 1 and 3), anything you did not do or are unsure about. Commit and push it, then hand back with a relay: commit `docs(implementer -> planner): ...` whose message ends with a `Relay-To: planner` trailer.
