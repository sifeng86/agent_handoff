# Result: per-role model and effort

Agent: Codex, gpt-6.1-sol, medium
Plan: 2026-12-09-plan-role-model-effort.md rev 4

## What changed
- Implemented plan §3–4: optional fully commented roster, PROTOCOL §9 lookup/default/ask rules, result/review fields, and all five role pointers.
- Updated GUIDE, README, INSTALL, and both examples. Install replaces a freshly copied commented example only when values are supplied; Update never offers a roster. The root AGENTS.md gets only the decision line.
- GUIDE documents verified Codex flags and settings guidance for unavailable tools. No subagent model rules, global config changes, or wait.sh changes.

## Verification
- Command (plan §5.1):
  ```bash
  rg -l '## Agents|effort|Suggested model|Reviewer:|Agent:' AGENTS.md README.md INSTALL.md template/AGENTS.md template/.handoff/PROTOCOL.md template/.handoff/GUIDE.md template/.handoff/roles template/.handoff/templates examples
  ```
- Real output (exit 0; order as returned):
  ```text
  template/.handoff/GUIDE.md
  template/.handoff/PROTOCOL.md
  template/AGENTS.md
  INSTALL.md
  README.md
  AGENTS.md
  examples/jwt-walkthrough/README.md
  template/.handoff/templates/result.md
  template/.handoff/roles/implementer/role.md
  examples/parallel-groups/README.md
  template/.handoff/templates/review.md
  examples/jwt-walkthrough/docs/handoff/2026-11-04-review-plan-jwt.md
  template/.handoff/roles/reviewer/role.md
  template/.handoff/roles/_template/role.md
  examples/jwt-walkthrough/docs/handoff/2026-11-04-result-jwt.md
  template/.handoff/roles/planner/role.md
  examples/parallel-groups/docs/handoff/2026-12-09-review-hero.md
  examples/jwt-walkthrough/docs/handoff/2026-11-04-audit-jwt.md
  template/.handoff/roles/auditor/role.md
  ```
  Also inspected the matching lines with `rg -n` using the same pattern and paths: one roster grammar, all five Suggested model pointers, `Agent:` in results, and `Reviewer:` in reviews. No contradictory examples found.
- Command (plan §5.4): `sed -n '12,22p' template/AGENTS.md`
- Real output (exit 0):
  ```text
  <!--
  ## Agents
  - <role>[ <name>]: <tool>, <model>, <effort>
    model: a model name, or `default` (the tool's default model); effort: low / medium / high.
    A role with several lines (different names): the user picks one per task; ask if none is picked.
    Parallel mode: <group>-<role> uses its own line if present, else the <role> line.
  - planner: Claude Code, opus, high
  - implementer: Codex, gpt-6.1-sol, medium
  - auditor Neon: agy, default, medium
  -->

  ```
  Manual lookup: no `art-implementer` line; fall back to `implementer`: Codex, gpt-6.1-sol, medium. PROTOCOL §9 independently states the fallback and asks when several named lines match. The parallel example explicitly demonstrates this lookup.
- Command: `codex exec --help`
- Real output (relevant excerpts, exit 0):
  ```text
  WARNING: proceeding, even though we could not create PATH aliases: Read-only file system (os error 30)
  -c, --config <key=value>
          Override a configuration value that would otherwise be loaded from `~/.codex/config.toml`.
  -m, --model <MODEL>
          Model the agent should use
  ```
  Help verifies `-m` and `-c`; it does not enumerate `model_reasoning_effort`. The GUIDE uses the plan's supplied config key; live behavior remains for planner verification.
- Commands:
  ```bash
  if command -v claude >/dev/null 2>&1; then claude --help; else echo 'claude: not installed'; fi
  if command -v agy >/dev/null 2>&1; then agy --help; else echo 'agy: not installed'; fi
  ```
- Real output (each exit 0):
  ```text
  claude: not installed
  agy: not installed
  ```
  Skipped their help calls; no model/effort flags added for either tool.
- Command: `git diff --check`
- Real output: none, exit 0.
- Command: `git diff --exit-code -- .agent-state.md docs/handoff/2026-12-09-plan-role-model-effort.md template/.handoff/wait.sh`
- Real output: none, exit 0; these files remain unchanged.

### Follow-up: headless guidance correction (2026-12-09)
- Per `2026-12-09-relay-implementer-model-effort-fix.md`, replaced the machine-specific GUIDE bullet with separate Claude Code and agy guidance; removed the Codex verification date note.
- Planner-supplied evidence: `claude --help` lists `--model <model>` and `--effort <level>`; `claude -p --model haiku --effort low --output-format json "Reply with the word OK only."` used `claude-haiku-5-5`. The planner also verified Codex runs with explicit/default models and `medium` effort. These runs were not repeated by the implementer; earlier availability notes describe only the implementer's PATH. agy flags remain unverified.
- Command: `sed -n '91,99p' template/.handoff/GUIDE.md`
- Real output: separate Codex, Claude Code, and agy bullets; Claude Code uses `--model` and `--effort`, omitting `--model` for `default`; no machine-specific availability or dated verification notes. Exit 0.
- Command: `git diff --check`
- Real output: none, exit 0.

## Known gaps
- Planner owns plan §5.2 (live headless/default-model checks) and §5.3 (Install/Update dry runs); neither was run by the implementer.
- Claude Code and agy are not installed on this machine; their model/effort flags remain unverified.

## Observations
- None.
