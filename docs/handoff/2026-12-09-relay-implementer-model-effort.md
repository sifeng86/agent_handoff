# Relay: Opus (planner) to implementer codex, per-role model and effort

Date: 2026-12-09
You are **implementer codex**. The user approved plan rev 4 on 2026-12-09; the planner accepts your work.
Plan: [2026-12-09-plan-role-model-effort.md](2026-12-09-plan-role-model-effort.md) (rev 4). Neon review: [2026-12-09-review-neon-plan-model-effort.md](2026-12-09-review-neon-plan-model-effort.md).

## What to do
1. Implement plan §3 and §4 exactly, including the rev 4 changes (PROTOCOL §9 group fallback and "ask if several named lines match"; `## Agents` in `template/AGENTS.md` fully commented, heading included; INSTALL Step 4.7 replaces the commented example in a freshly copied `AGENTS.md`).
2. Headless flags (§3.4): GUIDE names only flags you see in `--help` on this machine. Run `codex exec --help`, `claude --help`, `agy --help` (skip a tool that is not installed, and say so). No flag for a tool whose `--help` does not show one; GUIDE then says to set the model in that tool's settings.
3. Run plan §5.1 (consistency grep) and §5.4 (parallel fallback in the roster comment). Paste the commands and results in your report. The planner runs §5.2 and §5.3.
4. Out of scope: subagent models, mismatch detection, a roster in this repo's root `AGENTS.md` (only the decision line), `wait.sh`.

## Rules
Short, English. Ask, don't guess (relay back with the question). One commit, push right after. No attribution lines. Do not touch `.agent-state.md` or the plan. No global or tool config changes.

## Return
Write `docs/handoff/2026-12-09-report-implementer-model-effort.md` in the format of `template/.handoff/templates/result.md` (include `Agent: Codex, gpt-6.1-sol, medium`), commit and push, and hand back: commit `docs(implementer -> planner): ...` ending with a `Relay-To: planner` trailer.
