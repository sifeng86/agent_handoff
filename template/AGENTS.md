# Agent Instructions

<!-- handoff:begin -->
This repo uses the handoff protocol in `.handoff/PROTOCOL.md`. Hard rules (details there):
1. Conversation mode is the default: questions and discussion write nothing. Task mode starts only when the user assigns a role, says "resume" / "接手", opens a task, accepts finished work ("accepted" / "驗收通過"), or starts auto relay; then follow PROTOCOL §3.
2. One active agent at a time, also with parallel task groups (PROTOCOL §11). Check the task and say what upstream missed. Any conflict, ambiguity, or uncertainty: ask the responsible role; if you don't know who, ask the user (in parallel mode, non-planners ask their group's planner). Never guess or force.
3. In task mode, start with `git pull --ff-only` and never stop without committing and pushing (pull and push only if the repo has a remote).
4. Never write anything about this project to provider-native memory; use the `.handoff/` memory files.
5. Use `.handoff/state.md`; never create `.agent-state.md` (migrate a legacy one into it, then retire it).
<!-- handoff:end -->

<!-- - <role>[ <name>]: <tool>, <model>, <effort>
     model: a model name, or `default` (the tool's default model); effort: low / medium / high.
     A role with several lines (different names): the user picks one per task; ask if none is picked.
     Parallel mode: <group>-<role> uses its own line if present, else the <role> line. -->
<!--
## Agents
- planner: Claude Code, opus, high
- implementer: Codex, gpt-6.1-sol, medium
- auditor Neon: agy, default, medium
-->

<!-- Project-specific rules below. -->
