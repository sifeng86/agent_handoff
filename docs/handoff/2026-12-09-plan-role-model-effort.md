# Plan: model and reasoning effort per role

Date: 2026-12-09. Baseline: `7745da8`. Author: planner (Claude Opus).
Status: rev 1. Nothing here is implemented.
Reviews: Sonnet (insider), then one auditor chosen by the user.

## 1. Goal and user decisions (2026-12-09)
The user sets which model and reasoning effort each role uses. Without a setting: the tool's default model, effort `medium`, or ask the user. Agents never guess (user: "下次不要用猜的", "或是問使用者").

Why: the planner launched a headless Codex run for the implementer without choosing a model; it silently took the machine's Codex default, and nobody could say which model did the work.

## 2. Out of scope
- Checking or enforcing an agent's own model from inside a session (most tools cannot switch model mid-session, and an agent may not know its own model reliably).
- Cost or quota tracking.
- New files or tooling: the setting lives in `AGENTS.md`, where the optional agents roster already is.

## 3. Design

### 3.1 Where the setting lives: the agents roster
The commented roster example below the handoff block in `template/AGENTS.md` becomes an optional `## Agents` section with one line per role:

```
## Agents
<!-- One line per role: tool, model, reasoning effort. Empty or missing: the tool's default model, effort medium. -->
- planner: Claude Code, opus, high
- implementer: Codex, gpt-6.1-sol, medium
- auditor: agy (Gemini), default, medium
```

- Fields: tool, model (`default` = the tool's default), effort (`low` / `medium` / `high`, or the tool's own level names; `default` = `medium`).
- A role may have several lines when the user wants alternatives (e.g. two auditors, as this repo has Astra and Neon); a name in front tells them apart (`- auditor Neon: agy (Gemini), default, medium`). The user picks which one per task (in the `Pipeline` item or the instruction).
- Parallel mode: a line for a base role (`implementer`) applies to every group's `<group>-implementer`; a line for `<group>-<role>` overrides it.
- Subagents: an optional line `- <role> subagents: <model>, <effort>`; without one, the agent uses its tool's default for subagents (no change from today).

### 3.2 Who uses it
- **An agent that launches another agent** for a role (headless `codex exec` / `claude -p` / `agy -p`, or a subagent): it reads the roster, passes the model and effort explicitly, and states them in its handoff or report ("implementer: Codex gpt-6.1-sol, effort medium"). No roster line: tool default, effort `medium`, and it says so; if the task or the user's words suggest a different choice, it asks the user first.
- **The user opening a window**: GUIDE tells them to select the roster's model and effort in that tool when starting the role.
- **Every role**: records the model and effort it ran with in its result, review, or handoff file when it knows them (one header line in the templates: `Agent: <tool>, <model>, <effort>`). It does not refuse to work on a mismatch; if it knows it differs from the roster, it says so once.

### 3.3 Role files
`**Suggested model**` lines in the default roles stay as advice for the user filling the roster, renamed `**Model advice**` and ending "(set the actual model and effort in the `AGENTS.md` roster)". `_template/role.md` the same.

### 3.4 Headless flags (verified ones only)
GUIDE "Running agents from scripts (headless)" lists how to pass model and effort, only for flags verified on 2026-12-09:
- Codex: `codex exec -m <model> -c model_reasoning_effort="<effort>"`.
- Claude Code and agy: verify the flags during implementation (`claude --help`, `agy --help` where installed); if a flag cannot be verified on this machine, the GUIDE says "set the model in the tool's settings" instead of naming a flag.

## 4. Doc changes
- `template/AGENTS.md`: the roster comment becomes the optional `## Agents` section (3.1), kept below the handoff block (project-owned, never overwritten).
- PROTOCOL: one short paragraph (where: §9 Roles, or a new line in §0): model and effort per role come from the `AGENTS.md` roster; launching agents passes them explicitly; default `default` model, effort `medium`; never guess, ask when unsure. Records in result/review headers.
- Templates `result.md`, `review.md`: header line `Agent: <tool>, <model>, <effort>`.
- Roles: `Suggested model` → `Model advice` (3.3).
- GUIDE: how to fill the roster; selecting the model when opening a window; headless flags (3.4).
- README: one line in "How it works"; INSTALL: Step 2 asks optionally which tool/model/effort per chosen role and writes the roster (skippable; empty means defaults); Update offers the `## Agents` section if missing, never overwriting it.
- Root `AGENTS.md`: convert this repo's "Agents" line into the roster format (planner Opus; implementer codex; auditor Astra; auditor Neon) with models and efforts the user confirms; a project decision line: "Model and effort per role come from the roster; agents never guess."

## 5. Verification
1. Consistency grep: `Suggested model` gone; `Model advice`, `## Agents`, `effort` consistent across PROTOCOL, roles, templates, GUIDE, README, INSTALL, AGENTS.
2. Headless check: the planner launches one Codex run for a role using the roster line (e.g. implementer gpt-6.1-sol, medium) and confirms the run's header shows that model and effort; then one run for a role with no roster line shows the default model and `medium`, and the report says so.
3. Install dry run in a scratch folder: the roster question is offered and skippable; skipping leaves an empty section; Update on handoff-practice (scratch clone) adds the section only if missing.
4. Parallel lookup: on paper (examples/parallel-groups): `art-implementer` uses the `implementer` line unless an `art-implementer` line exists.

## 6. Risks
- Tool-specific model names go stale. Mitigation: the roster is project-owned and edited by the user; `default` always works.
- An agent may not know its own model. Mitigation: it records only what it knows; enforcement is out of scope.

## 7. Open questions for the user
1. Root `AGENTS.md` roster for this repo: which model and effort for planner (Opus), implementer codex, auditor Astra, auditor Neon? Default proposal: planner `claude-opus-5-5`, high; implementer codex `gpt-6.1-sol`, medium; Astra `gpt-6-astra`, medium; Neon agy default, medium.

## 8. Review log
