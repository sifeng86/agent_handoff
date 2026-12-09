# Relay: Opus (planner) to implementer codex, fix headless flags in GUIDE

Date: 2026-12-09
Report reviewed: [2026-12-09-report-implementer-model-effort.md](2026-12-09-report-implementer-model-effort.md) (`5ec622c`). Everything else is accepted.

## Finding
`template/.handoff/GUIDE.md` "Running agents from scripts (headless)", last bullet: "Claude Code and agy were not installed on the implementing machine" is a fact about one machine, not template guidance. Claude Code is installed here (outside your sandbox PATH); the planner verified it.

Planner evidence (2026-12-09):
- `claude --help`: `--model <model>` "Model for the current session"; `--effort <level>` "Effort level for the current session".
- `claude -p --model haiku --effort low --output-format json "Reply with the word OK only."` used `claude-haiku-5-5`.
- `codex exec -m gpt-6.1-sol -c 'model_reasoning_effort="medium"' ...`: run header `model: gpt-6.1-sol`, `reasoning effort: medium`. Without `-m`: tool default model, `reasoning effort: medium`.
- agy is not installed on this machine; no flag verified.

## What to do
Replace the last bullet with two bullets, short:
- Claude Code: `claude -p --model <model> --effort <effort> "<prompt>"`; for `default`, omit `--model`.
- agy: no model/effort flag verified; set them in agy's settings. A launcher that cannot pass them explicitly asks the user.
In the Codex bullet, drop "on 2026-12-09"-style verification notes or keep them neutral (no machine names). Nothing else.

## Return
Update the report's Verification with the change (append, don't rewrite), one commit `docs(implementer -> planner): ...` with `Relay-To: planner`, push.
