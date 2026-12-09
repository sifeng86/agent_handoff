# Plan: model and reasoning effort per role

Date: 2026-12-09. Baseline: `7745da8`. Author: planner (Claude Opus).
Status: rev 4, implemented (`5ec622c`, fix `0779e22`) and accepted by the planner; awaiting user acceptance.
Reviews: Sonnet (insider), then one auditor chosen by the user.

## 1. Goal and user decisions (2026-12-09)
The user sets which model and reasoning effort each role uses. Without a setting: the tool's default model, effort `medium`, or ask the user. Agents never guess (user: "下次不要用猜的", "或是問使用者").

Why: the planner launched a headless Codex run for the implementer without choosing a model; it silently took the machine's Codex default, and nobody could say which model did the work.

## 2. Out of scope
- Checking or enforcing an agent's own model from inside a session (most tools cannot switch model mid-session, and an agent may not know its own model reliably).
- Cost or quota tracking.
- Model settings for subagents (each tool's default stays, as today).
- Detecting a mismatch between an agent's own model and the roster.
- New files or tooling: the setting lives in `AGENTS.md`, where the optional agents roster already is.

## 3. Design

### 3.1 Where the setting lives: the agents roster
An optional `## Agents` section in the project's `AGENTS.md`, below the handoff block (project-owned, like the rest of that file outside the block). One grammar:

```
## Agents
<!-- - <role>[ <name>]: <tool>, <model>, <effort>
     model: a model name, or `default` (the tool's default model); effort: low / medium / high.
     A role with several lines (different names): the user picks one per task.
     Parallel mode: <group>-<role> uses its own line if present, else the <role> line. -->
- planner: Claude Code, opus, high
- implementer: Codex, gpt-6.1-sol, medium
- auditor Neon: agy, default, medium
```

### 3.2 Who uses it
- **An agent that launches another agent for a role** (headless `codex exec` / `claude -p` / `agy -p`, or a background agent the tool lets it start): it reads the roster and passes model and effort explicitly. No line for that role: the tool's default model and effort `medium`. Either way it states them in its handoff or report ("implementer: Codex, gpt-6.1-sol, medium"). If the tool cannot take an explicit model or effort, it asks the user.
- **The user opening a window**: GUIDE says to select the roster's model and effort in that tool when starting the role.
- **Every role** records the tool, model, and effort it ran with when it knows them: `Agent:` in result files; the review template's existing `Reviewer:` field becomes `<role, tool, model, effort>`.

### 3.3 Role files
The `**Suggested model**` lines stay; each gets " Set the actual model and effort in the `AGENTS.md` roster." `_template/role.md` the same.

### 3.4 Headless flags
GUIDE "Running agents from scripts (headless)" names only flags verified by `--help` on the implementing machine: Codex `codex exec -m <model> -c model_reasoning_effort="<effort>"` (used on 2026-12-09); Claude Code and agy flags are added only if their `--help` shows them; otherwise GUIDE says to set the model in the tool's settings.

## 4. Doc changes
- `template/AGENTS.md`: the roster comment becomes the `## Agents` section of 3.1, fully commented out, heading included, so a copy with no answers has no active section.
- PROTOCOL §9 (Roles): one short paragraph: model and effort per role come from the `AGENTS.md` roster; an agent launching another agent passes them explicitly, else the tool default and `medium`, and states which; it never guesses. In parallel mode `<group>-<role>` uses its own line if present, else the `<role>` line; if several named lines match and the user has not picked one, ask (§0). (Here as well as in the `AGENTS.md` comment, because Install does not copy that comment into an existing `AGENTS.md`.)
- Templates: `result.md` gets `Agent: <tool, model, effort>`; `review.md` `Reviewer:` becomes `<role, tool, model, effort>`.
- Roles: the pointer sentence on `Suggested model` (3.3), five files.
- GUIDE: filling the roster; selecting the model when opening a window; headless flags (3.4); fix the "commented example" wording.
- README: one line in "How it works"; fix the "roster comment" wording in "Templates and examples".
- INSTALL: Step 2 asks optionally which tool, model, and effort per chosen role; Step 4.7 writes the `## Agents` section below the block only if the user gave values; if `AGENTS.md` was just copied from the template, it replaces the commented example instead of adding a second section. Update does not offer it; its summary mentions the roster once if the project has none.
- Root `AGENTS.md`: one decision line only: "Model and effort per role come from the project's `AGENTS.md` roster; agents never guess." This repo does not install the template, so it gets no roster; its "Agents" line stays as is.
- `examples/parallel-groups/` and `examples/jwt-walkthrough/`: consistency check; add a roster to the parallel example's README if it names agents.

## 5. Verification
1. Consistency grep: `## Agents`, `effort`, `Suggested model` pointer, `Reviewer:`, `Agent:` across PROTOCOL, roles, templates, GUIDE, README, INSTALL, AGENTS, examples; one grammar everywhere.
2. Headless check, output pasted in the planner's verify file:
   - `codex exec -m <a model the user names> -c model_reasoning_effort="medium" "<harmless prompt>"` in a scratch project with a roster line: the run header shows that model and `reasoning effort: medium`;
   - a role without a roster line: the launcher uses the default model and `medium` and says so in its report;
   - `claude --help` and `agy --help` (where installed): the flags named in GUIDE appear; else GUIDE has no flag for that tool.
3. Install dry run in a scratch folder: the roster question is skippable; skipping writes no section. Update dry run on a scratch clone of handoff-practice: no offer to add the section.
4. Parallel lookup in the roster comment: `art-implementer` falls back to `implementer`.

## 6. Risks
- Model names go stale; the roster is the user's to edit and `default` always works.

## 7. Open questions for the user
None.

## 8. Review log
### Sonnet (2026-12-09), on rev 1 (insider check), verdict `changes-requested`
| # | Finding | Decision |
|---|---|---|
| F1 (major) | Roster grammar ambiguous (names, groups, subagents, `default`) | Accepted (3.1): one grammar; subagent lines cut. |
| F2 (major) | "Ask if the task suggests otherwise" is a guess trigger | Accepted (3.2): missing line means default + `medium`, stated; ask only if the tool cannot take explicit values. |
| F3 (major) | Roster write path in Install/Update; repeated offers | Accepted (4): Install Step 4.7 style; Update never offers it. |
| F4 (major) | Verification on unverified flags and open models | Accepted (5.2): concrete commands, outputs pasted; §7 answered before implementation. |
| F5 (minor) | `Agent:` duplicates `Reviewer:` | Accepted (3.2, 4). |
| F6 (minor) | Missing files; PROTOCOL location | Accepted (4): §9; GUIDE/README wording; examples. |
| F7 (minor) | Mismatch rule untestable | Accepted: cut (§2). |
| Cuts | Subagent lines; mismatch rule; tool level names; rename churn; long risks | Accepted. |

### Rev 3 (2026-12-09), user input
The user pointed out that this repo does not install agent_handoff, so it needs no roster. Dropped the root roster and §7; the root `AGENTS.md` gets only the decision line.

### Neon (2026-12-09), on rev 3 (outsider), verdict `pass with notes`
| # | Finding | Decision |
|---|---|---|
| F1 (minor) | `<group>-<role>` fallback lives only in the template comment, lost when `AGENTS.md` exists | Accepted (4): stated in PROTOCOL §9 too, with "ask if several named lines match". |
| F2 (minor) | Step 4.5 copy + Step 4.7 write can leave two `## Agents` sections | Accepted (4): template section fully commented; Step 4.7 replaces it in a fresh copy. |
No re-review needed (`pass with notes`). Rev 4 goes to the user for approval.

## 9. Implementation and planner acceptance (2026-12-09)
Implementer codex (Codex, gpt-6.1-sol, medium, headless): `5ec622c`; one fix round (`23b908f` -> `0779e22`): GUIDE named one machine's missing tools instead of verified flags.
Planner checks:
- §5.1: diff reviewed file by file; one grammar across PROTOCOL §9, template, GUIDE, examples, INSTALL; five role pointers; `Agent:` / `Reviewer:` fields.
- §5.2: `codex exec -m gpt-6.1-sol -c 'model_reasoning_effort="medium"'`: header `model: gpt-6.1-sol`, `reasoning effort: medium`; without `-m`: tool default, `reasoning effort: medium`. `claude --help` shows `--model`, `--effort`; `claude -p --model haiku --effort low` ran on `claude-haiku-5-5`. agy not installed here: GUIDE gives no flag for it.
- §5.3: `template/AGENTS.md` has no active `## Agents` outside comments, so a copy with Step 2.4 skipped adds no section; Step 4.7 writes only given values and replaces the commented example; Update step 4 never offers it. Checked by reading the steps, not by a full agent-run install.
- §5.4: parallel fallback stated in PROTOCOL §9, template comment, and the parallel example (`art-implementer` -> `implementer`).
