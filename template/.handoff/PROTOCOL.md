# Handoff Protocol

Work in this repo is passed between agents (any provider, any account, any machine) and humans. Git is the only shared channel: anything not committed and pushed does not exist for the next agent.

## 0. Ground Rules
- **One active agent at a time**, plus its own subagents. Everyone else is idle. Before giving the work to another role, the user stops the current one; under auto relay (§10) the handoff itself passes the work.
- **Ask, don't guess.** Any conflict, ambiguity, or uncertainty (in inputs, in the code, in git such as a merge conflict, or about what to do next): stop that part and ask the role responsible for it. If you don't know who that is, ask `user`. Never guess, force, or silently pick an option.
- Don't only follow the checklist: if something upstream looks wrong or missing, say so.
- **One branch.** All handoffs happen on the default branch, unless the repo `AGENTS.md` names another.

## 1. Precedence
User's latest instruction > `.handoff/roles/<role>/role.md` > repo `AGENTS.md` / this protocol > global defaults.

This protocol replaces any global state-relay rule: use `.handoff/state.md`, never create `.agent-state.md`. If a legacy `.agent-state.md` exists, migrate its useful content into `.handoff/state.md` and retire it.

In task mode, every role, including read-only ones, may update `state.md`, write its own output and memory files (§7), and commit and push them. A role's read-only restriction applies to everything else.

## 2. Modes
- **Conversation mode** (default): questions, discussion, unrelated topics. Read files as needed, but write nothing. Exceptions, only when the user explicitly asks: "remember ..." goes to a memory file (§7), even when it names a role ("implementer, remember: ..."): it does not assign the role or start a task; "change file X" changes that file. Neither touches `state.md`. If something is worth recording, offer to record it.
- **Task mode**: the user assigns a role ("you are implementer"), says "resume" / "接手", opens a task ("start task X"), accepts finished work ("accepted" / "驗收通過"), or starts auto relay (§10). Follow §3.

## 3. Session Start (task mode)
1. Not on the handoff branch (§0): ask. If the repo has a remote, `git pull --ff-only`; if it fails, ask (§0). Without a remote, say so once per session and work locally.
2. Your role: the one the user names; otherwise `Relay-To` in `.handoff/state.md`. If it has an `Active:` line, read the board and active card first (§11). If the role is `user` or unclear, ask.
3. Read, in order (the `auditor` role defines its own order):
   1. `.handoff/memory.md` — project memory for all roles
   2. `.handoff/roles/<role>/role.md` and `memory.md`
   3. `.handoff/state.md`, the files in its `Artifacts`, and `git log --oneline -10` for context
4. `git status -s`. Uncommitted changes (e.g. a session cut off by quota): inspect the diff, then continue it or commit it as `wip`; never discard it. If `state.md` disagrees with the code and git log, trust the code and the log, correct `state.md`, and note it in `Decisions`; if they can't be reconciled, ask.
5. **Check your inputs** (plan, spec, findings, user instruction): clear, consistent with each other and with the code, and enough to finish without guessing? Does the task reach its goal; is there logic, a case, or an impact upstream missed? Blocking problems: ask (§0) before starting. Non-blocking ones: put them under `Observations` in your result or handoff file, each with a suggestion; do not silently fix them or expand scope. The receiver answers each (accept, defer, reject) at its next handoff.
6. Start from `Next action`. Do not redo anything in `Completed`.

**The user assigns you directly** (even if `Relay-To` names someone else or `user`, and whether or not your role is in the `Pipeline`): decide from the user's words whether you are to **take over the task** or only **give a one-off report or opinion**; if unclear, ask. Taking over: the user's word wins. Add the instruction to `Decisions` (`- YYYY-MM-DD user: ...`), set `Relay-To` to yourself, and add or edit `Pipeline` items if the route changed. One-off report: see §6, last paragraph. `auto relay as <role>` only waits for that role's turn; it is not a takeover (§10).

**Opening a new task**: before any other work, write `Task`, `Pipeline`, and the user's instruction (in `Decisions`) to `state.md`, then commit and push, so a cut-off session leaves the task on record.

**A new task while one is unfinished** (`Status` is not `idle` or `done`): ask the user whether to park the current card (move it to `YYYY-MM-DD-parked-<topic>.md` in the artifacts folder, §8), defer the new task, or open a parallel group (§11).

**Resume a parked task**: only when the user names its file. Park the current card the same way, then copy the parked card back into `state.md`.

**Cancel a task**: only on the user's word. `Status: done`, `Relay-To` empty, and `- YYYY-MM-DD: cancelled by user` in `Decisions`.

## 4. State File (`.handoff/state.md`)
The task card. Overwrite it freely; git history (`git log -p .handoff/state.md`) is the handoff log. Keep it short (about 30 lines); put long content in artifacts.

- `Status`: `idle` | `in-progress` | `handoff` | `blocked` | `done` (only after the user accepts; `Relay-To` empty)
- `Relay-To`: the role that moves next, or `user`. The only authority on whose turn it is.
- `Task`: one line.
- `Pipeline`: advisory route as a checklist, one item per step (`- [x] planner: plan`, `- [ ] reviewer: review plan`). The next unchecked item is the default next step. Set by the user, or proposed by the first agent and approved by the user. Empty means: the role the user names, then `user`.
- `Next action`: the first concrete step for `Relay-To`. Must be actionable without guessing.
- `Completed`: what is done.
- `Decisions`: one line each; rewrite a superseded one instead of appending a contradiction. Record user instructions and repeated questions here.
- `Artifacts`: files the next role needs.

## 5. Checkpoint
After each completed step (a planned unit of work, not each tool call): update `state.md` (`Status: in-progress`, `Completed`, `Next action`), commit with the related changes, then **push** (if the repo has a remote). Never stop in task mode without pushing.

If a push is rejected: `git pull --rebase`, then push again. A conflict is a question (§0). Never force-push or rewrite pushed history.

Switching account, provider, or machine for the same role is not a handoff: just checkpoint. The next session continues as the same role.

## 6. Handoff
When your part is done, or you need an answer from someone else:
1. Tick your checklist item if it is done. Choose who moves next:
   - by default, the next unchecked item;
   - if an artifact has a problem, the role responsible for it (e.g. a reviewer's `changes-requested` usually goes to the author);
   - `user` when the decision belongs to the user (scope, direction, trade-offs, permissions), when you can't tell who is responsible, when a stop condition in the plan/spec is met, or when the same issue comes back a second time.
2. Update `state.md`: `Relay-To`, a precise `Next action`, and `Status` (`handoff`; `blocked` when waiting on a user decision). When the user accepts, the role they tell ticks the `user` item and sets `Status: done`.
3. Commit and push. The commit body says why you chose that next role. Optionally use the subject `<type>(<from> -> <to>): <summary>` (e.g. `docs(planner -> reviewer): plan JWT auth`) and end the message with a `Relay-To: <role>` trailer line; both are logs only.

**Asking is a handoff.** Write the question in a dated file under the artifacts directory and hand off to the role you ask. That role answers (revising its own artifact if needed) and hands back. Before handing off, finish the work that does not depend on the answer. Do not rewrite another role's artifact or relax its criteria yourself.

**Review loop.** Each reviewer/auditor finding has a problem, evidence, severity (`blocker` / `major` / `minor`), concrete fix or direction, and pass condition. Without a fix, mark it as a question. Only `blocker` and `major` block; the planner may accept or defer `minor`. Verdicts: `pass`, `pass with notes`, `changes-requested`. The planner answers every finding (accept, accept with a different fix, reject; with reason), then returns to the same reviewer/auditor. Re-review covers only open findings and changes since the last report; new findings only for problems those changes introduced or a `blocker`. On a rejected finding, accept the reason or keep it with a counter-argument. When the Pipeline includes review/audit, implementation waits for `pass` / `pass with notes`. The planner hands off to `user` if the same finding gets `changes-requested` twice in a row after rejection or a different fix, or round three still has an open `blocker` / `major`.

**Only the baton holder changes `Relay-To`**: the role it names, or a role the user just assigned. A role the user asks only for a one-off report or opinion (e.g. an ad-hoc audit) does not hold the baton and does not touch `state.md`: it commits and pushes only its own output and reports to the user.

## 7. Memory
Provider-native memory (Claude Code auto-memory, Codex memories, Antigravity Knowledge Items, etc.) must **not** hold anything about this project. It is tied to one machine/account and the next agent cannot see it. Repo memory files are the only project memory.

| Content | Location |
|---|---|
| Personal preferences across all projects | user's global `CLAUDE.md` / `AGENTS.md` / `GEMINI.md` (not in this repo) |
| Facts every role needs | `.handoff/memory.md` |
| Instructions for one role ("implementer: ...") | `.handoff/roles/<role>/memory.md` |
| Progress of the current task | `.handoff/state.md` |

- When the user asks to remember something: a named role goes to that role's file; otherwise `.handoff/memory.md`; if unsure, ask.
- One item per line: `- YYYY-MM-DD: <fact or instruction>`. Max 40 lines per file.
- Over the limit, or an item is obsolete: consolidate or delete in its own commit.
- Commit and push memory changes immediately.

## 8. Artifacts
Plans, specs, reviews, audits, and questions go under `docs/handoff/` (unless repo `AGENTS.md` says otherwise), named `YYYY-MM-DD-<type>-<topic>.md`. List the ones the next role needs in `Artifacts`.

## 9. Roles
Each role is a folder in `.handoff/roles/`. Add one by copying `_template/`; remove one by deleting its folder. Any number of agents may play the same role over time; the role folder, not the session, carries continuity.

Model and reasoning effort per role come from the project's `AGENTS.md` roster (`- <role>[ <name>]: <tool>, <model>, <effort>`; model name or `default`, effort `low` / `medium` / `high`). An agent launching another agent for a role passes its model and effort explicitly; without a line, use the tool's default model and `medium`. State the tool, model, and effort in the handoff or report; never guess. If the tool cannot take an explicit model or effort, ask the user (§0). In parallel mode, `<group>-<role>` uses its own line if present, else the `<role>` line. If several named lines match and the user has not picked one, ask (§0). Record known tool, model, and effort in result files' `Agent:` or reviews' `Reviewer:` field.

## 10. Optional: Auto Relay
Agents take turns by themselves: each waits in its own window and wakes when its role's turn comes. Needs a remote.

With a board (§11), wait for your role on the upstream active card; task-over checks use your home card. Switching groups keeps waits alive.

**Start**: open the task first. In the window that works now, the user says `接手，自動接力` / `resume, auto relay`; in each other window, `<role>，自動接力` / `auto relay as <role>`. One window per role.
- Before the first wait: §3 step 1. If it is that role's turn (`Status: handoff`, `Relay-To: <role>`), work now. If the card is `in-progress` with that role, ask the user (an interrupted turn, or another window still working). Otherwise wait.
- After your handoff, wait again, unless you handed off to `user`: then tell the user what is needed and stop.
- Pushing is the last thing a turn does; then go straight to the wait.

**Wait**: run `bash .handoff/wait.sh <role>` as one command from the repo root, with no `cd`, `&&`, `;`, or redirection, so an allow rule or an "always" approval matches it. Run it as a background command if your tool wakes you when it ends (Claude Code: `run_in_background`). Otherwise run it in the foreground with the cap as the second argument, 90 s under the tool's command time limit (e.g. `bash .handoff/wait.sh reviewer 3510`), and only if that limit is at least 30 min. Never poll with model turns or short sleeps.

Tested (2026-12-04) in a real relay: Codex (VS Code extension) and agy (CLI) woke by themselves; Claude Code wakes the same way. agy needs its machine setup (INSTALL "Machine setup").

| Exit | Meaning | Do |
|---|---|---|
| 0 | Your turn | `git pull --ff-only`, Session Start again (§3; others changed the files), work, hand off, wait again |
| 3 | Time cap | Run `wait.sh` again, nothing else. After about 6 h in total without a turn, stop and tell the user |
| 4 | Task over (`idle`, `done`), another task on the home card, or your group is gone from the board | Stop and tell the user. A new task starts in a new conversation |
| 2 | Paused | Stop and tell the user. Wait again only when the user asks |
| 1 | Fetch or upstream error | Run `wait.sh` once more; if it fails again, ask the user (§0) |
| 64 | Bad setup (no role, bad cap, not in a repo, no home `Task` line, role without a group on the board) | Stop and ask the user |
| other | The tool killed or interrupted it | Stop and ask the user |

- `wait.sh` matches exact lines (`Status: handoff`, `Relay-To: <role>`); keep the card free of trailing spaces.
- Waiting agents only fetch and read. Different roles may wait in the same folder; separate folders or machines are safer.
- `Relay-To: user`: the user answers in the window that handed off, or names a role in a window that is not already waiting.
- A cut-off agent (quota) leaves its own role in `Relay-To`, so no one wakes; the 6 h stop tells the user, who says `接手` in any window to continue that role.
- **Pause**: `touch .git/HANDOFF_PAUSE` in each folder where agents wait; delete it to allow waiting again. It stops waits, not an agent already working: before working by hand, let that agent finish or stop it.

## 11. Optional: Parallel Task Groups
Several tasks may be open; still only one agent works at a time (§0). Single-task projects keep their card unchanged. Enable this only when the user approves a second group.

**Board and cards.** In parallel mode, `.handoff/state.md` is a board, recognized by `Active:`:

```
Active: art
Groups:
- main: planner main-planner; scope: coordination of all groups, and everything no other group's scope covers
- art: planner art-planner; scope: assets/, css/, visual design
- seo: planner seo-planner; scope: meta tags, sitemap, robots.txt, page copy
```

`Active` always names one group on the board. Each group has a planner and a free-text scope. Its card is `.handoff/cards/<group>.md` with the §4 fields; group names contain no `-`. Role folders are `<group>-<role>`. No new memory files.

In §1 and §3–§6, `state.md` means the group card; for a cross-group answer, it means the active card handed to you. The board changes only for a switch, opening/removing a group, or `main-planner` editing scopes for coordination. `接手` / `resume` reads the board, then the active card, then follows §3. Only the active card moves: its `Relay-To` names the role allowed to work. Other cards stay frozen except for cross-group answer notes, acceptance/cancellation, and `main-planner`'s coordination/arbitration notes below.

**Main.** `main` is always on the board, never removed. Its planner coordinates all groups; its other roles are ordinary `main-<role>` roles. Work outside other groups' scopes or spanning several belongs to `main`; a planner finding it asks `main-planner`. When main has no task of its own, its standing card reads `Task: Coordinate groups`, `Status: handoff`, `Relay-To: user`, `Next action: waiting for the user`, with `Pipeline` and `Completed` empty; `Decisions` and `Artifacts` keep only what still matters for coordination. Main is never `idle` or `done`. Accepting/cancelling main's own task restores the standing state by writing this card; a new own task replaces `Task` (old waiting windows exit 4 and must restart).

**Chain of command.** The user normally talks to `main-planner`, and may talk directly to any group's planner. All other roles, including custom roles and auditors, take instructions from their group's planner and report to it, never to `user`. This overrides the `user` fallback in §0 and §6. Questions, decisions, completed work, and one-off audits go through that planner. The group's planner verifies. Work given through main records `- YYYY-MM-DD user via main-planner: ...` in the group's `Decisions` and ends `... -> <group>-planner -> main-planner -> user` (main gathers and reports on that group's card). Direct work ends `... -> <group>-planner -> user`.

`accepted` / `驗收通過` and `cancel` told to `main-planner` close the group card it just reported (`Relay-To: user`), or the group the user names; if unclear, ask. Told to another planner, they apply to its group. If inactive, do not switch: `Active` stays. The working agent stops first (§0); change only the closing card (`Status: done`, `Relay-To` empty, the decision in `Decisions`), commit only that card, and push. For main's own task, restore its standing state instead. New work on a `done` card opens a new task (§3).

**Coordination does not switch.** Task-mode coordination instructions to `main-planner` (priorities, directions, ownership, status questions) do not change `Active`. It records them in `Decisions` on its own card, answers, and may edit board scopes. Only main's own work switches to main like any group. When answering or arbitrating, main works on the active card handed to it; it may add `Decisions` / `Next action` notes to its own card without changing its `Status` or `Relay-To`.

**Cross-group questions.** A role whose step touches another group's scope stops and hands off to its own planner (§6). Planner A writes a question in the artifacts folder and hands the active card to `<B>-planner`; `Active` stays unchanged. Planner B answers in that file, records a `Decisions` line on the active card, and hands it back to A (§6: B holds its baton). B also adds a `Decisions` line to its own frozen card, plus a `Next action` note if its group must act, keeping its `Status` and `Relay-To`. For disagreement or priorities, the asking planner hands the active card to `main-planner`. Main decides, records the decision on the active card and in `Decisions` on both planners' cards (or its own if main is one party), then hands back. If it needs the user (priority, scope, or main itself is a disagreeing party), it hands off to `user`. Under auto relay, B wakes only if its window is waiting; otherwise A tells the user to start B (a `done` home card makes its wait exit 4).

**Switching.** Discussion in conversation mode writes nothing and does not switch groups. Except for coordination and acceptance/cancellation above, giving task-mode work to an inactive group's planner switches on the user's word. Before switching, the working agent checkpoints and stops; the user stops it (§0). `main-planner` may also switch following a user direction recorded in its card's `Decisions` (e.g. `- YYYY-MM-DD user: finish SEO before art`), only while holding the active card or after the working agent stopped. If holding another group's card, first finish and hand it back to that group's planner or `user`, in the same commit as the switch, leaving no card with `Relay-To: main-planner`. Run the checks below, use the continue branch with the target card's existing `Relay-To` (do not do that group's work), and tell the user. Other planners never switch on their own.

1. If the active card hands a cross-group question to you, answer it first. Answering is not switching; switch for the user's work only afterwards.
2. Check `git status` is clean and the active card is not handed to a role of another group (a pending cross-group question). If either check fails, ask the user instead of switching.
3. Set `Active` to the target group and read its card. For user-given new work or direction, its planner takes over (§3) and tells the user what it was waiting for. For "continue", if `Relay-To` names another role of that group, set `Status: handoff`, keeping `Relay-To` and `Next action`, so that role continues; do not do its work. Under auto relay it wakes; otherwise the user starts it. If the card names that group's planner or `user` (including `blocked`), that planner takes over and tells the user what it was waiting for. A switch by `main-planner` only hands to the existing `Relay-To`; main never takes over another group's work.
4. Commit and push the switch.

**Opening a second group.** Offer it alongside park and defer (§3). After the user approves group names, planners, and scopes, in one commit:

1. Move the running task to the group the user names, default `main`: `.handoff/cards/<group1>.md`; prefix agent roles in its `Relay-To` and `Pipeline` with `<group1>-` (keep `user`).
2. `git mv` every existing role folder except `_template` to `<group1>-<role>`, keeping its memory. If there is no planner, create `<group1>-planner` from `_template`. Unprefixed roles cannot run in board mode.
3. Write the board (`Active: <group1>`), always including main's coordination scope. If the running task went elsewhere, also create `main-planner` and main's standing card. Create the new group's role folders, copying each `role.md` from the matching role with empty `memory.md`, and its card: `Task` and `Next action` from the request, the user's instruction in `Decisions`, `Status: handoff`, `Relay-To: <group2>-planner`. It stays frozen until switched to. If main is the new coordinating group with no own task, use its standing card instead.
4. Push. Tell the user to restart waiting windows with the prefixed role names: old waits exit 4 because `state.md` no longer has their `Task` line.

**Another group.** Append its board line and create its roles and card as above; commit and push. Existing groups and waiting windows are unaffected.

**Closing.** User acceptance sets a non-main group's card to `done`. The user may then remove its board line and delete its card. If it was active, move `Active` to a remaining group (the user picks if several). Main's own task returns to its standing card; main is never removed. Keep the board even with only main left.

**Wait checks (§10).** At start after pulling, `wait.sh` reads the local board: the role needs a prefix before its first `-` matching a board group, and a home card with a `Task` line; otherwise exit 64. Each poll reads upstream, in order: exit 4 if the home group or card is gone, the card is `idle` / `done`, or its `Task` changed; exit 1 if `Active` names no existing card; then wake (exit 0) for `Status: handoff` and `Relay-To: <role>` on the active card, including cross-group questions. Otherwise wait. A role started without a board exits 4 if the upstream card becomes a board; without a board, existing behavior is unchanged.
