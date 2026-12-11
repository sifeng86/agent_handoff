# Install agent handoff (instructions for the agent)

The user asked you to install or update agent handoff in their project, or to set up auto relay or headless mode on a machine. Work like an install wizard: check first, ask what you need, and change nothing until the user confirms the final summary.

- **TEMPLATE**: this repo. If the user gave a URL, `git clone --depth 1 https://github.com/sifeng86/agent_handoff` (or the URL given) into a temporary directory outside the project. Copy from `TEMPLATE/template/`.
- **PROJECT**: the directory you are working in, unless the user names another. It may be empty or not yet a git repo.

## Rules
- Never overwrite or delete an existing file. Only create files, or append to `AGENTS.md` / `CLAUDE.md`. Exceptions: `PROTOCOL.md`, `GUIDE.md`, and `wait.sh` during an update, and edits the user approved in the Step 3 summary.
- One question per message. Give your recommended answer and a one-line reason; "ok" accepts it. Skip questions that do not apply.
- Talk to the user in their language. Files you write stay in English, except `GUIDE.md` (Step 4.3) or when the project's existing docs use another language.
- If anything is unclear or unexpected, ask; do not guess.
- The install is not a handoff task: leave `.handoff/state.md` as the template's idle card unless you migrate a task (2.2a). Report problems to the user, not in `state.md`.
- Commit only the files you installed; never stage the user's other changes. Push only if the user said yes.

## Step 1. Check (read-only)
Collect, without writing anything:
1. Git: is PROJECT a git repo? If so: `git status -sb`, current and default branch, `git remote -v`, whether the branch tracks an upstream and how many local commits are unpushed (`git rev-list --count @{u}..HEAD`), already-staged changes (`git diff --cached --name-only`), and whether `git config user.name` / `user.email` are set. Whether `gh` is installed and logged in (`gh auth status`).
2. `PROJECT/.handoff/` exists: this is an update; go to **Update** below.
3. `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`: which exist, whether each is a regular writable file or a symlink, and whether `AGENTS.md` or `CLAUDE.md` has uncommitted edits (ask before appending to such a file: the install commit would include them). Read their agent-workflow rules (state files, relay, roles, branches); note any that conflict with the handoff block in `TEMPLATE/template/AGENTS.md`, and project rules that sit only in `CLAUDE.md` or `GEMINI.md` (other agents don't read them).
4. Ignored paths: `git check-ignore -v .handoff/state.md docs/handoff/x AGENTS.md CLAUDE.md`.
5. Existing coordination:
   - `.agent-state.md`: tracked, or local-only (`.git/info/exclude`)? Its `Status` and `Task`.
   - Relay or handoff conventions in recent commits: `git log -30 --format='%h %s%n%b' | grep -iE 'relay|handoff|->|→'`.
   - Folders used for plans, specs, or handoff docs.
   - Unfinished work: the latest state or relay names a next role or step.

Report the findings in a few bullets: what is there, what the install will add, and what needs a decision. Then list every question from Step 2 that applies, each with your recommended answer, and ask: **accept all recommendations, or go through them one by one?** "All" goes straight to Step 3.

## Step 2. Ask (one at a time)
1. **Git setup** (only if needed). Never change git config or create repos without a yes.
   - Not a git repo: `git init -b main`, then commit the existing files (if any) as `chore: initial commit`? If there are files, show what would be committed and suggest a `.gitignore` for secrets and build output first.
   - No identity: the name and email for commits in this repo (`git config` without `--global`).
   - Before the first push to a new remote: scan the files to be pushed for secrets (`.env`, keys, tokens, credentials); found any, stop and ask.
   - No remote: handoffs across machines and accounts need one. Offer, in this order: `gh repo create <name> --private --source . --push` (if `gh` is logged in); a remote URL the user pastes; or local-only for now (one machine; add a remote later).
   - Branch has no upstream: `git push -u origin <branch>` during Step 5.
   - Staged changes: they stay out of the install commit; ask only whether to continue.
2. **Existing workflow** (only if Step 1 found unfinished work or a legacy `.agent-state.md`):
   - a. Migrate it: the current task becomes the `state.md` card. Recommended when the next step is clear.
   - b. Finish it under the old workflow first: stop the install now.
   - c. Install for new tasks only: the old workflow's history stays as is; a legacy `.agent-state.md` is still retired (Step 4.10).
3. **Branch**: all handoffs happen on one branch. Recommend the default branch, or the branch the project already works on. If it is not the current branch, ask the user to switch first.
4. **Roles**: list the defaults with one-line jobs (planner, reviewer, implementer, auditor). Propose a set that fits the project and map any existing role names (e.g. an existing "規劃者" becomes planner). The user can drop, rename, or add roles.
   - Optional: which tool, model, and reasoning effort (`low` / `medium` / `high`) for each chosen role? Model can be `default` (the tool's default model). The user may skip; without a setting, launchers use the tool's default model and `medium`, stated in their handoff or report.
5. **Artifacts folder**: plans, specs, reviews, and questions. Recommend `docs/handoff/`, or the project's existing folder for such docs.
6. **Shared rules** (only if project rules sit only in `CLAUDE.md` or `GEMINI.md`): move the rules meant for all agents into `AGENTS.md` below the handoff block, so every agent reads them? Recommend yes.
7. **Ignored paths** (only if Step 1 found any): propose a `.gitignore` exception; handoff files must be committed.
8. **Push**: push the install commit now? Other machines and accounts get it only after a push. Recommend yes when there is a remote.
9. **Guide language**: the language of `.handoff/GUIDE.md`. Recommend the language the user writes to you in (e.g. 繁體中文).
10. **Machine setup**: will agents on this machine take turns by themselves (auto relay, PROTOCOL §10) with agy, or run from scripts or schedules (`claude -p`, `codex exec`, `agy -p`)? Yes: run **Machine setup** after Step 5. Recommend yes for agy auto relay, no for headless unless the user scripts agents. Skip if this machine was set up before and PROJECT is inside the allowed folder.

## Step 3. Confirm
Show one summary: git setup, unpushed commits that the push would also send, files to create (including `.handoff/wait.sh`), files to change, roles, branch, artifacts folder, migration, commit message, push yes/no, guide language, machine setup yes/no. Change nothing until the user says yes. If the user changes an answer, show the summary again.

## Step 4. Install
1. Git setup from 2.1, if any. With an upstream: `git pull --ff-only`; if it fails, ask.
2. Create `PROJECT/.handoff/` and copy from `TEMPLATE/template/.handoff/`: `PROTOCOL.md`, `wait.sh`, `memory.md`, `state.md`, `templates/`, `roles/_template/`, and only the chosen roles. For each new role, copy `_template/` and fill in `role.md` from the user's description. The document templates, like roles, become project-owned; never overwrite existing files.
3. `GUIDE.md`: copy `TEMPLATE/template/.handoff/GUIDE.md`, translated into the guide language (2.9) if it is not English. Keep commands, file names, and the quoted phrases agents react to (`接手` / `resume`, `驗收通過` / `accepted`, `自動接力` / `auto relay`) unchanged. Use the chosen artifacts folder and roles.
4. Create the artifacts folder with an empty `.gitkeep` if it does not exist.
5. `AGENTS.md`:
   - absent: copy `TEMPLATE/template/AGENTS.md`;
   - present: append, starting on a new line, a blank line and the lines from `<!-- handoff:begin -->` to `<!-- handoff:end -->` of the template file. Skip if it already has `handoff:begin`.
6. `CLAUDE.md`:
   - absent: copy `TEMPLATE/template/CLAUDE.md`;
   - present: append `@AGENTS.md` on its own new line, unless it already has one.
   - Symlinks: don't edit through them. If `CLAUDE.md` and `AGENTS.md` resolve to the same file, skip (an `@AGENTS.md` line would import itself). Otherwise tell the user what to add by hand.
7. Project settings below the handoff block in `AGENTS.md`. Only for non-default values (not the default branch, not `docs/handoff/`), add one line each:
   - `- Handoff branch: <branch>`
   - `- Handoff artifacts: <folder>/ (replaces docs/handoff/ in PROTOCOL and roles)`
   If the user gave roster values in Step 2.4, write an optional `## Agents` section below the handoff block using `- <role>[ <name>]: <tool>, <model>, <effort>` (model name or `default`; effort `low` / `medium` / `high`). Include only the values they gave. If `AGENTS.md` was just copied from the template, replace its commented example block instead of adding a second section; the grammar comment stays, including its parallel fallback guidance. If skipped, write no active section.
8. Shared rules (if 2.6 yes): move them into `AGENTS.md` below the handoff block and remove them from the old file. Old rules that conflict with the handoff block: tell the user, and change them only if the user agrees.
9. Migration (if 2.2a): fill `.handoff/state.md` from the old state:
   - `Status: handoff`, `Relay-To` set to the role that is next.
   - `Task`, `Pipeline` as a checklist (`- [x]` done, `- [ ]` open, ending with `- [ ] user: accept`), a precise `Next action`, and `Artifacts` pointing to the existing docs.
   - In `Decisions`: `- YYYY-MM-DD: migrated from <source> at <commit>`.
10. Retire a legacy `.agent-state.md` (2.2a or c). If tracked: `git rm` it in the install commit. If local-only: tell the user it can be deleted.
11. Add `.gitignore` exceptions if agreed.

## Step 5. Verify and commit
1. Check that the `handoff:begin` block is in `AGENTS.md` and Claude reaches it (`@AGENTS.md` in `CLAUDE.md`, or a symlink).
2. Check that `git status -s` differs from Step 1 only by the files from the summary.
3. Run checks the project requires before commits (e.g. tests named in its rules).
4. `git add` exactly those files, then `git commit -m "chore: install agent handoff" -- <those files>` so nothing else is committed. Push if agreed (`-u` if the branch has no upstream).
5. Tell the user, in their language:
   - the guide is at `.handoff/GUIDE.md`;
   - how to start: `start task: <goal>, pipeline: planner → implementer → user`; `接手` / `resume` in any agent to continue; `驗收通過` / `accepted` to close a task;
   - on other machines: `git clone` (or `git pull`) the project, then open any agent and say `接手`.
   - optional auto relay (one window per role, agents take turns by themselves): see `.handoff/GUIDE.md`.

## Update (`.handoff/` already exists)
`PROTOCOL.md`, `GUIDE.md`, and `wait.sh` are template-owned; replace them together (PROTOCOL §10 runs `wait.sh`). Everything else in `.handoff/` belongs to the project: never touch `memory.md` files or the content of `state.md`.
1. Run the Step 1.1 git checks.
2. Diff `TEMPLATE/template/.handoff/PROTOCOL.md` and `wait.sh` against the project's copies (a missing `wait.sh` is new). Summarize the changes for the user, including any local edits that the update would overwrite. `GUIDE.md` is regenerated as in Step 4.3.
3. Diff roles (`TEMPLATE/template/.handoff/roles/` against `PROJECT/.handoff/roles/`), document templates (`TEMPLATE/template/.handoff/templates/` against `PROJECT/.handoff/templates/`; a missing directory is new), the field names in `state.md`, and the handoff block in `AGENTS.md`. If `state.md` has `Active:`, it is a board (PROTOCOL §11): compare template roles with the `<group>-<role>` folders and card fields with `.handoff/cards/*.md`; never restore unprefixed role folders or replace the board with a task card. For each difference, ask whether to apply it, one at a time; offer new/changed templates without overwriting project files.
4. Confirm the summary (Step 3), `git pull --ff-only`, apply, verify, and commit as `chore: update agent handoff`. Push if agreed.
   Do not offer to add an agents roster during Update. If the project has no active `## Agents` section, mention once in the summary that it can optionally set tool, model, and effort per role in `AGENTS.md`.

## Machine setup (once per machine)
These are machine-wide settings of each tool, outside the project; run this once on each machine. Never write a path from this file: use the paths on the user's machine.
- **Auto relay** (interactive): Claude Code and Codex ask once per session for `bash .handoff/wait.sh` and project commands (choose "always"), which is fine; nothing to set up. agy asks for every command and file edit unless allowed, so set it up (below).
- **Headless** runs cannot ask at all, so every tool they use must allow commit, push, and file edits in advance.

1. Ask which tools run here, and for what (auto relay, headless).
   For agy, ask which folder holds the user's projects. Recommend the parent of PROJECT (e.g. `~/code` for `~/code/shop`), so later projects there need nothing.
2. For each, read its current settings and propose the smallest change:
   - **Claude Code**: an allow-list in the project's `.claude/settings.local.json` (`"permissions": {"allow": ["Bash(git:*)", ...]}`), or `--allowedTools` in the user's script.
   - **Codex**: the `workspace-write` sandbox needs `<project>/.git` in `sandbox_workspace_write.writable_roots`, or commits fail. Recommended per run (no global change): `codex exec -s workspace-write -c 'sandbox_workspace_write.writable_roots=["<project>/.git"]' -m <model> -c 'model_reasoning_effort="<effort>"' "<prompt>" < /dev/null`. Replace `<project>` with the project's absolute path; for `default`, omit `-m`. Closing stdin avoids hangs. Alternatively, include `<project>/.git` in `sandbox_workspace_write.writable_roots` in `~/.codex/config.toml`; the script still passes `-s workspace-write`. Change nothing else globally. If its sandbox (`bwrap`) fails on this machine, say so: Codex cannot run headless here.
   - **agy**: `permissions.allow` in `~/.gemini/antigravity-cli/settings.json`: `command(git)`, `command(bash .handoff/wait.sh)`, `write_file(<projects folder>)`, and the read-only commands agents chain (`command(cd)`, `command(ls)`, `command(cat)`, `command(find)`, `command(head)`, `command(grep)`). Keep the existing entries. Project commands (tests, builds) are approved once per session ("always"). The `wait.sh` rule is machine-wide: it covers `.handoff/wait.sh` in every repo on this machine, and runs it without asking. For headless (`agy -p`), also list every command the run needs: one unlisted command fails the whole turn. agy's auto mode needs its terminal sandbox; where it is unavailable (e.g. Ubuntu 24.04 AppArmor restricts user namespaces), auto mode falls back to asking, so use the allow-list.
3. Show the exact lines and the risk (allowed commands run without asking), and write them only after the user says yes. Don't widen anything beyond what was shown. If you cannot write the file (e.g. your sandbox), give the user the lines and the file path to add them by hand.
4. Once applied, test: for headless, one harmless run (e.g. `codex exec "run git status and report" < /dev/null`, with the per-run sandbox flags above if chosen); for agy auto relay, the user opens agy in PROJECT and asks it to run `git status`, `bash .handoff/wait.sh` (no argument: prints usage, exit 64), and create and delete a scratch file: no prompt should appear. A machine set up before `wait.sh` existed needs `command(bash .handoff/wait.sh)` added. If it fails, report the error and the likely fix to the user.
5. A later project outside the allowed folder: Step 1 notices it; offer to add its folder.
