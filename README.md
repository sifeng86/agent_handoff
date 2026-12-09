# agent_handoff

A git-only handoff template for sequential work across agents (Claude Code, Codex, Antigravity `agy`, ...), accounts, machines, and humans. No CLI to install: just files and git.

## How it works

- **One active agent at a time** (plus its own subagents). The work passes like a baton; git is the only channel.
- **Model and effort per role**: set them in the optional `AGENTS.md` roster; without a setting, launchers use the tool's default model and `medium`, and state which.
- **`.handoff/state.md` is the task card**: what the task is, the route (`Pipeline` checklist), decisions, progress, and `Relay-To`: whose turn it is.
- **Agents judge where to hand off**: by default the next unchecked `Pipeline` item; back to whoever owns a problem; to the user for anything they can't resolve.
- **Ask, don't guess**: any conflict, ambiguity, or uncertainty goes to the responsible role, or to the user when it's unclear who that is.
- **The user is above the pipeline**: in single-task mode, you can give the baton to any role at any time; in parallel mode, give work through the group's planner.
- **Roles are folders** (`.handoff/roles/<role>/`) with their own instructions and memory, so any account, provider, or machine can play a role and inherit what it learned.
- **Optional auto relay**: each agent waits in its own window and wakes when its role's turn comes, so you don't switch windows for every handoff (see `GUIDE.md`, PROTOCOL §10).
- **Optional parallel task groups**: `state.md` becomes a board (`Active` and group scopes); `.handoff/cards/<group>.md` holds each task. `main` coordinates and owns unassigned work. Talk to `main-planner` by default, or directly to a group's planner; switch yourself or let main follow a recorded user direction (PROTOCOL §11).
- **Configurable reviews**: choose the insider checker, auditor, or no auditor per task. Findings carry a fix and pass condition; configured reviews must pass before implementation.

Rules: [`template/.handoff/PROTOCOL.md`](template/.handoff/PROTOCOL.md). Full example: [`examples/jwt-walkthrough/`](examples/jwt-walkthrough/).

## Prerequisites

- The project is a git repo with a remote, and the branch you work on tracks it (`git pull` works).
- Every machine and account you use can push to that remote.
- All handoffs happen on one branch (the default branch unless the project's `AGENTS.md` names another).

## Install into a project

### With an agent (recommended)

Works for a new or empty folder and for an existing project. Open any agent (Claude Code, Codex, agy) in the project folder and say one of:

> Install agent handoff into this project, following https://github.com/sifeng86/agent_handoff/blob/main/INSTALL.md

> Install agent handoff into this project, following `<your clone of this repo>/INSTALL.md`

The agent checks the project, then offers to accept all its recommendations at once or go through them one by one: git setup if needed (`git init`, a GitHub remote via `gh`), existing workflow, branch, roles, artifacts folder, push, and machine setup (agy auto relay, headless). It shows a summary and changes nothing until you confirm; it never overwrites existing files. Afterwards, read `.handoff/GUIDE.md` in your project: a short user guide in your language.

Using agy for auto relay, or running agents from scripts (headless)? On each such machine say once: "Set up this machine for agent handoff, following <the same INSTALL.md>".

### By hand

From this repo's root, with `P=<your project>` and `A=docs/handoff` (the artifacts folder; change it if you use another, see step 6):

1. New folder: `git init`, commit, and add a remote first (see Prerequisites). Check that `$P/.handoff/` does not exist (if it does, see Update). If the project already has an agent workflow (a `.agent-state.md`, relay commits, a handoff folder), decide first whether to migrate its unfinished task into `.handoff/state.md`.
2. Copy the protocol and roles, and create the artifacts folder:
   ```bash
   cp -r template/.handoff "$P/" && mkdir -p "$P/$A" && touch "$P/$A/.gitkeep"
   ```
3. `AGENTS.md`:
   - none yet: `cp template/AGENTS.md "$P/"`
   - already there: copy the lines from `<!-- handoff:begin -->` to `<!-- handoff:end -->` in `template/AGENTS.md` to the end of yours.
4. `CLAUDE.md`:
   - none yet: `cp template/CLAUDE.md "$P/"`
   - already there: add a line `@AGENTS.md` (Claude reads `AGENTS.md` through it; Codex and agy read it natively). Move rules shared by all agents into `AGENTS.md`.
5. Roles: in `$P/.handoff/roles/`, delete the ones you don't use; add one by copying `_template/`.
6. Not using the default branch or `docs/handoff/`? Add a line below the handoff block in `$P/AGENTS.md`, e.g. `- Handoff branch: develop`, `- Handoff artifacts: docs/research/ (replaces docs/handoff/ in PROTOCOL and roles)`.
7. On the handoff branch, commit only these files and push, so every machine gets it:
   ```bash
   git -C "$P" add .handoff "$A/.gitkeep" AGENTS.md CLAUDE.md && git -C "$P" commit -m "chore: install agent handoff" -- .handoff "$A/.gitkeep" AGENTS.md CLAUDE.md && git -C "$P" push
   ```

Optional: if your agent tool can turn off its automatic memory, consider doing so for the project. The protocol already forbids project content in native memory, but a setting is harder to ignore.

### Update an installed project

With an agent: "Update agent handoff in this project, following `<path-or-URL>/INSTALL.md`." It replaces `PROTOCOL.md`, `GUIDE.md`, and `wait.sh` and asks about each other difference.

By hand: only `PROTOCOL.md`, `GUIDE.md`, and `wait.sh` are template-owned; everything else in `.handoff/` belongs to the project.

```bash
cp template/.handoff/PROTOCOL.md template/.handoff/GUIDE.md template/.handoff/wait.sh "$P/.handoff/"
diff -ru template/.handoff/roles "$P/.handoff/roles"   # merge role changes by hand
diff -ru template/.handoff/templates "$P/.handoff/templates"  # offer new/changed templates; merge by hand
diff template/.handoff/state.md "$P/.handoff/state.md"  # add or remove fields by hand
diff <(sed -n '/handoff:begin/,/handoff:end/p' template/AGENTS.md) <(sed -n '/handoff:begin/,/handoff:end/p' "$P/AGENTS.md")  # refresh the block by hand
```

If `state.md` has `Active:`, it is a board: compare template roles with the project's `<group>-<role>` folders and template card fields with `.handoff/cards/*.md`. Never restore unprefixed role folders or replace the board with a task card.

## Use

| You want to | Say | Mode |
|---|---|---|
| Ask a question or discuss | anything | conversation: writes nothing |
| Start a task | "start task: ..., pipeline: ..." | task |
| Continue whoever's turn it is | "resume" / "接手" | task |
| Give the baton to a specific role | "you are planner, ..." | task |
| Let agents take turns by themselves | "接手，自動接力" here, "<role>，自動接力" in each other window | task (PROTOCOL §10) |
| Make a role or the project remember something | "implementer, remember: ..." / "remember: ..." | writes only that memory file |

In single-task mode, when an agent hands a problem to you (`Relay-To: user`), decide and tell any role directly, usually the planner. It records your decision in `Decisions` and takes over.

In single-task mode, to accept finished work, tell any agent "accepted" / "驗收通過": it ticks the `user` item and sets `Status: done`.

In parallel mode, talk to `main-planner` by default, or directly to a group's planner. Coordination instructions to main do not switch `Active`; own work does. Stop the working agent before switching. Other roles report to their own planner. Tasks given through main return through main; `accepted` / `cancel` to main closes the card it reported, or the group you name. Main's own card returns to its standing state, never `done`.

## Default roles

| Role | Job |
|---|---|
| `planner` | Plan and spec; arrange insider check, resolve auditor findings, verify implementation; answer roles' questions |
| `reviewer` | Insider check against an artifact's own inputs; changes go back to the author |
| `implementer` | Implement the spec; checks it first and asks instead of guessing |
| `auditor` | Outsider review of whole-project impact; report back to the assigning role, normally the planner. One-off report goes to the user (through the planner in parallel mode), without taking the baton |

## Common pipelines

Choose the route per task: who checks the spec, which auditor, or no auditor. Write it as a checklist in `.handoff/state.md`, one item per step:

```
Pipeline:
- [ ] planner: spec + insider check (subagent, or reviewer)
- [ ] auditor: whole-project impact
- [ ] planner: resolve findings
- [ ] implementer: implement
- [ ] planner: verify
- [ ] user: accept
```

Copy-ready routes: [`examples/pipelines.md`](examples/pipelines.md). A one-off audit reports to the user (through the planner in parallel mode) without changing the card.

Without a planner (small fixes), your instruction is the spec: state scope, expected behavior, and how to verify, or the implementer will ask.

Small-fix shortcuts without a planner apply to single-task projects. In parallel mode, prefix role names with `<group>-`; end with the group's planner, then `main-planner` for tasks given through main, then `user`.

## Templates and examples

- [`template/.handoff/templates/`](template/.handoff/templates/): installed, project-owned spec, review, result, and question formats.
- [`examples/pipelines.md`](examples/pipelines.md): configurable Pipeline checklists.
- [`examples/parallel-groups/`](examples/parallel-groups/): main/art/seo coordination, review, and acceptance.
- [`examples/jwt-walkthrough/`](examples/jwt-walkthrough/): a single-task relay across accounts and machines.
- [`template/AGENTS.md`](template/AGENTS.md): fully commented optional `## Agents` roster example below the handoff block (tool, model, effort per role).

## Tool environment notes

Agents must be able to commit and push without a prompt they cannot answer. Per-tool settings (Codex `writable_roots`, agy `permissions.allow`, Claude Code allow-lists) are in [`INSTALL.md`](INSTALL.md), "Machine setup". Codex's `bwrap` sandbox fails on some hosts; run Codex where it works.

