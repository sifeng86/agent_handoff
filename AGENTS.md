# Agent Instructions: agent_handoff (template development)

This file is for agents developing this repo. It is **not** the template's entry file; that is `template/AGENTS.md`, copied into other projects.

This repo does not install its own template: progress is tracked with the global `.agent-state.md` rule, not `.handoff/state.md`.

**Agents** (user, 2026-12-04; implementer added 2026-12-08): planner Opus (Claude Code); implementer codex (Codex); auditor Astra, no. 1 (Codex); auditor Neon, no. 2 (Gemini via agy). The user picks the auditor per review. Implementation: the implementer implements, then the planner accepts its work.

**Handoffs between agents** (e.g. planner to an auditor for review, and back) always go through a relay (user, 2026-12-04):
- a relay doc `docs/handoff/YYYY-MM-DD-relay-<to>-<topic>.md`: what changed, what to do, where to write the result, constraints;
- a commit `docs(<from> -> <to>): <summary>` whose message ends with a `Relay-To: <to>` trailer;
- the receiver answers the same way. Push right after each commit (user, 2026-12-04), so the other side can pull.

## Project decisions
<!-- Rules that constrain future work. One line each, max 20 lines. Rewrite or delete superseded ones; rationale stays in git history. -->
- Git + Markdown, plus one template-owned shell file, `.handoff/wait.sh`, copied like PROTOCOL. Nothing to install, no other tooling.
- One active agent at a time (plus its own subagents). Don't add machinery to guard against concurrent agents.
- Ask, don't guess: conflicts, ambiguity, and uncertainty go to the responsible role, else the user. The user may hand the baton to any role at any time; in parallel mode, through the group's planner (PROTOCOL §11).
- `state.md` is the single source of truth: `Relay-To` says whose turn it is; in parallel mode, the board's `Active` selects the group card whose `Relay-To` applies. `Pipeline` is an advisory checklist. Commit trailers are logs only. No cursors or transition tables: agents judge where to hand off.
- Roles are folders (`role.md` + `memory.md`). Roles and pipelines are chosen per project and per task; never hardcode them in PROTOCOL.
- `reviewer` (insider: details within the task) and `auditor` (outsider: impact on the whole project; reports to the role that handed it the work, normally the planner) are separate roles.
- Parallel task groups: one board, one active card; the user switches, or main-planner follows a recorded user direction. `main` coordinates all groups and owns unassigned work.
- Review findings carry a fix and a pass condition; re-reviews cover open findings and changes only (new findings for introduced problems or a blocker).
- Provider-native memory never holds project content; repo memory files only.
- Conversation mode writes nothing. Only task mode (role assigned, or resume) updates handoff files.
- One-off (report-only) roles never touch `state.md`.
- In an installed project, only `.handoff/PROTOCOL.md`, `.handoff/GUIDE.md`, and `.handoff/wait.sh` are template-owned. Install must never overwrite existing files.
- Agent-facing files are in English; explanations to the user are in Traditional Chinese.
- Model and effort per role come from the project's `AGENTS.md` roster; agents never guess.
- When PROTOCOL, a role, or the template entry files change, update `README.md`, `INSTALL.md`, `template/.handoff/GUIDE.md`, and `examples/jwt-walkthrough/` so they do not contradict it.
- `default_instruction/` is the user's local copy of global instructions. Not part of this project; never commit it.
