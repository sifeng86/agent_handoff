# Result: docs clarity and README diagrams

Agent: Codex, gpt-6.1-sol, medium

## What changed
- Implements approved plan rev 3, section 3 (R1–R6, R8, G1–G3, T1, I1) and section 4. This report is included in the implementation commit; use `git log -1 --format=%H -- docs/handoff/2026-12-11-report-implementer-docs-clarity.md` to identify it.
- `README.md`: quick start, both diagrams, clearer use and parallel-mode instructions, local-only prerequisites, translated GUIDE update guidance.
- `template/.handoff/GUIDE.md`: six-step walkthrough, parallel-task table, clearer pipeline/roster instructions, headless command and accurate auto relay stop behavior.
- `template/AGENTS.md`: separate persistent grammar comment and removable roster example comment. `INSTALL.md`: matching roster guidance and per-run Codex sandbox alternative with closed stdin.
- `examples/pipelines.md`: normalize the combined resolve/verify step to “resolve findings and obtain pass”. JWT and parallel-group examples already agree; no edits needed.
- Both Mermaid blocks match the plan drafts exactly; no diagram changes. PROTOCOL, wait.sh, roles, the plan, and .agent-state.md are unchanged. No global or tool settings changed.

## Verification

Commands from plan sections 5.3–5.5 and their real output follow. `grep` exit 1 means no matches and is expected for the first check.

Command:
```sh
grep -rn "fully commented\|entire example" README.md INSTALL.md template/
```
Real output (exit 1):
```text
(no output)
```

Command:
```sh
grep -rn "resolve findings" README.md template/ examples/
```
Real output (exit 0):
```text
README.md:165:- [ ] planner: resolve findings and obtain pass
template/.handoff/GUIDE.md:37:The default is planner (spec + insider check) → auditor → planner (resolve findings and obtain pass) → implementer → planner (verify) → user. You choose the insider checker (any agent/model), which auditor, or no auditor per task. Copy-ready checklists: `examples/pipelines.md` in the [agent_handoff repo](https://github.com/sifeng86/agent_handoff). A one-off audit reports to you (through the planner in parallel mode) without taking over the card.
template/.handoff/GUIDE.md:43:| planner | Plan and spec; arrange the configured checks (default: insider check, then auditor), resolve findings and obtain pass, then verify implementation |
examples/pipelines.md:12:- [ ] planner: resolve findings and obtain pass
examples/pipelines.md:36:- [ ] planner: resolve findings and obtain pass
examples/pipelines.md:38:- [ ] planner: resolve findings and obtain pass
examples/pipelines.md:51:- [ ] planner: resolve findings and obtain pass
examples/pipelines.md:64:- [ ] planner: resolve findings and obtain pass
examples/pipelines.md:67:- [ ] planner: resolve findings and obtain pass, then verify
examples/pipelines.md:87:- [ ] planner: resolve findings and obtain pass
examples/pipelines.md:98:- [ ] <group>-planner: resolve findings and obtain pass
examples/parallel-groups/.handoff/cards/art.md:7:- [x] art-planner: resolve findings and obtain pass
```

Command:
```sh
grep -rn "workspace-write" template/.handoff/GUIDE.md INSTALL.md
```
Real output (exit 0):
```text
template/.handoff/GUIDE.md:109:- Codex: `codex exec -s workspace-write -c 'sandbox_workspace_write.writable_roots=["<project>/.git"]' -m <model> -c 'model_reasoning_effort="<effort>"' "<prompt>" < /dev/null`. Replace `<project>` with the project's absolute path. For `default`, omit `-m` to use the tool's default model; still pass effort with `-c`.
INSTALL.md:107:   - **Codex**: the `workspace-write` sandbox needs `<project>/.git` in `sandbox_workspace_write.writable_roots`, or commits fail. Recommended per run (no global change): `codex exec -s workspace-write -c 'sandbox_workspace_write.writable_roots=["<project>/.git"]' -m <model> -c 'model_reasoning_effort="<effort>"' "<prompt>" < /dev/null`. Replace `<project>` with the project's absolute path; for `default`, omit `-m`. Closing stdin avoids hangs. Alternatively, include `<project>/.git` in `sandbox_workspace_write.writable_roots` in `~/.codex/config.toml`; the script still passes `-s workspace-write`. Change nothing else globally. If its sandbox (`bwrap`) fails on this machine, say so: Codex cannot run headless here.
```

Command:
```sh
grep -n "GUIDE.md" README.md
```
Real output (exit 0):
```text
7:1. [Install with an agent](#with-an-agent-recommended), then read `.handoff/GUIDE.md` in your project.
22:- **Optional auto relay**: each agent waits in its own window and wakes when its role's turn comes, so you don't switch windows for every handoff (see `GUIDE.md`, PROTOCOL §10).
75:The agent checks the project, then offers to accept all its recommendations at once or go through them one by one: git setup if needed (`git init`, a GitHub remote via `gh`), existing workflow, branch, roles, artifacts folder, push, and machine setup (agy auto relay, headless). It shows a summary and changes nothing until you confirm; it never overwrites existing files. Afterwards, read `.handoff/GUIDE.md` in your project: a short user guide in your language.
105:With an agent: "Update agent handoff in this project, following `<path-or-URL>/INSTALL.md`." It replaces `PROTOCOL.md`, `GUIDE.md`, and `wait.sh` and asks about each other difference.
107:By hand: only `PROTOCOL.md`, `GUIDE.md`, and `wait.sh` are template-owned; everything else in `.handoff/` belongs to the project.
117:Re-translate the new `GUIDE.md` into your guide language, or ask an agent to update (it does this).
146:See the installed `.handoff/GUIDE.md`, "Parallel tasks", and [PROTOCOL §11](template/.handoff/PROTOCOL.md#11-optional-parallel-task-groups).
```

Command:
```sh
sed -n '/^<!--$/,/^-->$/p' template/AGENTS.md | sed '1d;$d'
```
Real output (exit 0):
```text
## Agents
- planner: Claude Code, opus, high
- implementer: Codex, gpt-6.1-sol, medium
- auditor Neon: agy, default, medium
```

Command:
```sh
grep -rn "Agents\|codex exec\|resolve findings" examples/
```
Real output (exit 0):
```text
examples/pipelines.md:12:- [ ] planner: resolve findings and obtain pass
examples/pipelines.md:36:- [ ] planner: resolve findings and obtain pass
examples/pipelines.md:38:- [ ] planner: resolve findings and obtain pass
examples/pipelines.md:51:- [ ] planner: resolve findings and obtain pass
examples/pipelines.md:64:- [ ] planner: resolve findings and obtain pass
examples/pipelines.md:67:- [ ] planner: resolve findings and obtain pass, then verify
examples/pipelines.md:87:- [ ] planner: resolve findings and obtain pass
examples/pipelines.md:98:- [ ] <group>-planner: resolve findings and obtain pass
examples/parallel-groups/.handoff/cards/art.md:7:- [x] art-planner: resolve findings and obtain pass
examples/parallel-groups/README.md:15:## Agents
examples/jwt-walkthrough/README.md:23:## Agents
```

Command:
```sh
git diff --check
```
Real output (exit 0):
```text
(no output)
```

Results: no obsolete comment wording; every resolve-findings hit includes “and obtain pass”; GUIDE and INSTALL contain the same full Codex command; README update does not copy GUIDE; extracted roster contains only the heading and three valid entries. Example matches agree with the changed docs.

Additional read-only Python assertions (exit 0): extracted the `mermaid` blocks with `re.findall` and compared README with plan rev 3; extracted the GUIDE `codex exec -s workspace-write` command and checked that INSTALL contains the same command. Real output:
```text
PASS: both Mermaid blocks match plan rev 3 exactly
PASS: GUIDE and INSTALL use the same headless Codex command
```

### Follow-up: cold-read fixes (2026-12-11)

- Added the same small-fix instruction example to README and GUIDE: `you are implementer: <change>; expected: <behavior>; check: <command>`.
- Renamed only the GUIDE parallel-task table's first header to `Situation`; the second remains `What happens`.
- Command: `git diff --check`. Real output: none, exit 0.
- Command (exit 0):
```sh
python3 - <<'PY'
from pathlib import Path
readme = Path('README.md').read_text()
guide = Path('template/.handoff/GUIDE.md').read_text()
small_fix = lambda text: next(line for line in text.splitlines() if line.startswith('Small fixes without a planner:'))
assert small_fix(readme) == small_fix(guide)
assert '`you are implementer: <change>; expected: <behavior>; check: <command>`' in small_fix(readme)
assert '| Situation | What happens |' in guide
assert '| You say | What happens |' not in guide
print('PASS: identical small-fix example in README and GUIDE; parallel table header is Situation / What happens')
PY
```
Real output:
```text
PASS: identical small-fix example in README and GUIDE; parallel table header is Situation / What happens
```
- Planner's follow-up relay reports the cold-read test passed all 10 questions and everything else is accepted. Returned to planner for acceptance of these two fixes.

## Known gaps
- Planner acceptance remains: section 5.1 GitHub Mermaid rendering after push and section 5.2 fresh-agent cold-read test. Neither was run by the implementer.
- Headless commands were checked for agreement, not executed; no machine setup was changed.

## Observations
- None.

