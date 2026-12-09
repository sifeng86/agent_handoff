# Relay: Opus (planner) to implementer codex, implement main group, review loop, templates and examples

Date: 2026-12-09
You are **implementer codex** (Codex). The user approved plan rev 5 on 2026-12-09; the planner accepts your work.
Plan: [2026-12-09-plan-main-group-and-review-loop.md](2026-12-09-plan-main-group-and-review-loop.md) (rev 5). §1 is the user's decisions (fixed), §3 the design, §4 the list of doc changes, §5 the verification. §8 explains why each rule is there; do not undo a decision recorded there.

## What to do
1. PROTOCOL: §0 one line and §3 step 5 (§3.3); §6 the review loop in short (§3.4); §11 `main` (§3.1), including the standing `main` card, coordination does not switch, how `main-planner` switches (hand back a held card first), arbitration and where it is recorded, the two pipeline endings, `accepted` / `cancel` said to `main-planner`, and the frozen/board-edit exceptions. Rewrite §11 "Opening a second group" so the running task goes to the named group, default `main`.
2. Roles: planner, implementer, reviewer, auditor per §4, one shared vocabulary (`blocker` / `major` / `minor`; `pass` / `pass with notes` / `changes-requested`); `Outputs` lines point to `.handoff/templates/<name>.md`.
3. `template/.handoff/templates/`: `review.md`, `result.md`, `question.md`, `spec.md` exactly as §3.5. Short, blank, with field hints.
4. `template/AGENTS.md`: rule 2 (§3.3, short) and the commented agents-roster example below the handoff block.
5. GUIDE, README, INSTALL (Step 4.2 copies `templates/`; Update step 3 diffs it like roles), README manual Update (`diff -ru` for `templates/`), root `AGENTS.md` decisions (§4). GUIDE names `examples/pipelines.md` with the repo URL, no relative link.
6. `examples/pipelines.md` and `examples/parallel-groups/` (§3.5); rewrite the jwt-walkthrough review and audit files in the new finding format, keeping their content.
7. Verification: §5 items 1, 2, 4, and 5 (item 5's install and update dry runs in scratch folders outside this repo; for the Update dry run, use a scratch clone of handoff-practice, never push it). §5 item 3 (the live walkthrough) is the planner's.
8. `wait.sh` must not change.

## Rules
- Keep text short; agent-facing files in English. Single-task projects change only by §3.3 and §3.4.
- Ask, don't guess: if the plan is unclear or a rule cannot work, stop and hand back to the planner with the question (same relay format). Non-blocking things you notice go under "Observations" in your report, with a suggestion.
- Commit in logical units, push right after each. No attribution lines. Never commit `default_instruction/`. Do not touch `.agent-state.md`; edit the plan only in §5 (results next to each item). No global or tool config changes.

## Return
Write `docs/handoff/2026-12-09-report-implementer-main-group.md` using the new `template/.handoff/templates/result.md` format (commits, changes per file, verification with real output, gaps, Observations). Commit and push, then hand back with a relay: commit `docs(implementer -> planner): ...` ending with a `Relay-To: planner` trailer.
