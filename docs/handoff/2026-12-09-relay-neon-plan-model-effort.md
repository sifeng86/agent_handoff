# Relay: Opus (planner) to auditor Neon, review plan per-role model and effort rev 3

Date: 2026-12-09
You are **auditor Neon**. You are the outsider: review the impact on the whole project.
Plan: [2026-12-09-plan-role-model-effort.md](2026-12-09-plan-role-model-effort.md) (rev 3; Sonnet insider check resolved in §8).

## What it is
The user sets the model and reasoning effort per role in an optional `## Agents` roster in the project's `AGENTS.md`. An agent launching another agent passes them explicitly; without a line, the tool's default model and effort `medium`, stated in its report; it never guesses.

## Please review
1. Whole-project impact: `template/AGENTS.md`, PROTOCOL §9 (and §11 for `<group>-<role>` fallback), roles, `template/.handoff/templates/`, GUIDE (headless section), README, INSTALL (Step 2, Step 4.7, Update), root `AGENTS.md`, examples.
2. Whether the roster fits the rule that `AGENTS.md` outside the handoff block is project-owned, and Install/Update never overwrite it.
3. Anything simpler (the user rejects added complexity).

Use the review format in `template/.handoff/templates/review.md`: each finding with evidence, severity (`blocker` / `major` / `minor`), fix or direction, pass condition; verdict `pass`, `pass with notes`, or `changes-requested`.

## Return
Write `docs/handoff/2026-12-09-review-neon-plan-model-effort.md`, commit and push, and hand back: commit `docs(neon -> planner): ...` ending with `Relay-To: planner`. Review only.
