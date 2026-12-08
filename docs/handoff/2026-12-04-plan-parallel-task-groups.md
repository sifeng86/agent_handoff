# Plan: parallel task groups

Date: 2026-12-04. Baseline: `2b888b8`. Author: planner (Claude Opus).
Status: rev 5 (auditor Neon's review N1–N5 resolved). Nothing here is implemented.
Reviews: Sonnet, then one auditor chosen by the user.

## 1. Goal
Several tasks can be open at once, each with its own roles: for example art (art-planner, art-implementer, art-auditor) and SEO (seo-planner, seo-implementer, seo-auditor). **Still only one agent runs at a time**, because agents working in parallel cause file conflicts. So the user runs art for a while, then switches to SEO, and so on.

Planners know about the other groups. When a step crosses into another group's area, the planner first asks that group's planner, and both sides record the outcome.

User decisions (2026-12-04):
- Each group has its own roles (`<group>-<role>`).
- **Chain of command, like a company**: the user is the general manager and the planner of the planners. The user talks to and instructs **only the planners**; every other role belongs to its planner, takes instructions from it, and reports to it. The user may talk to the art planner about design, then go to the SEO planner about a problem: `user -> planner A`, `user -> planner B`.
- **Crossing groups goes up the chain**: a role that finds a cross-group problem reports to its own planner; planner A then talks with planner B.
- **The user decides when to switch** (by turning to another group's planner); agents never switch on their own.

## 2. Out of scope
- Real parallel runs (two agents working at the same time).
- Automatic switching between groups (round-robin).
- Locks or claims: one active agent stays a rule, as today.

## 3. Design

### 3.1 Single task stays as it is
A project with one task keeps `.handoff/state.md` as its only card. Nothing in this plan changes that. Parallel mode starts only when the user asks for a second group (§3.6).

### 3.2 The board
In parallel mode, `.handoff/state.md` becomes the **board**, recognized by its `Active:` line:

```
Active: art
Groups:
- art: .handoff/cards/art.md (planner: art-planner; scope: assets/, css/, visual design)
- seo: .handoff/cards/seo.md (planner: seo-planner; scope: meta tags, sitemap, robots.txt, page copy)
```

- `Active`: the group whose card moves now. It changes only on the user's word (§3.5).
- `Groups`: one line per group, with its card, its planner, and its **scope** (free text: the files and topics it owns). Planners use the scope to see where the boundaries are.
- Each card `.handoff/cards/<group>.md` has today's fields. Group names contain no `-`.
- Roles are folders named `<group>-<role>` (`art-planner`, `seo-implementer`, ...).
- Memory: `.handoff/memory.md` stays for all roles; one role's facts go in its role's `memory.md`; facts for one whole group go in its planner's memory or its card's `Decisions`. No new memory files.

### 3.3 Chain of command and whose turn it is
- Only the **active card** moves. Its `Relay-To` names the one role that may work. Other cards are frozen until the user turns to their group.
- **The user talks only to planners.** Other roles take instructions from their own planner and report to it: in parallel mode they never hand off to `user`; questions, decisions, and finished work go to their planner, who takes them to the user. Each group's pipeline ends `... -> <group>-planner -> user`.
- Auditors belong to their group too: an auditor's report goes to its planner, who brings it to the user. Its review scope is the whole project, including other groups (§3.8).
- `接手` / `resume` in parallel mode: read the board, then the active card, then §3 as today.
- `accepted` / `驗收通過` and `cancel` are said to a planner, so they apply to that planner's group. Said to the planner of an inactive group, they are task-mode work for that group: the switch checks of §3.5 run first.

### 3.4 Crossing into another group
1. A role whose step touches another group's scope stops and reports to its own planner (an ordinary §6 handoff on its card).
2. Planner A asks planner B: it writes the question in the artifacts folder and hands off its (active) card to `<B>-planner`. `Active` does not change.
3. Planner B works on that card like any role it is handed: it answers in the question file, adds a `Decisions` line, and hands the card back to planner A (it holds that card's baton, so §6 allows it). It also adds one `Decisions` line to **its own card** (and a `Next action` note if its group must do something), without changing that card's `Status` or `Relay-To`. Both sides now have the outcome on record.
4. If the planners disagree, or the answer needs the user, the planner hands off to `user`.

### 3.5 Switching groups
- Talking with another planner in conversation mode (questions, discussion) writes nothing, so no switch is needed.
- The switch happens when the user gives work to a planner of an inactive group (task mode: "seo-planner, ..."). Before switching, the working agent (if any) checkpoints and stops; the user stops it as today (§0).
- The planner checks first, and asks the user instead of switching if:
  - `git status` is not clean (uncommitted work of the current group);
  - the active card is handed to a role of another group (a pending cross-group question, which would be stranded).
- Then it sets `Active: <its group>` and reads its card. What happens next depends on the user's words:
  - **New work or direction for the planner**: it takes over its card (§3, the user assigns you directly) and tells the user what the card was waiting for.
  - **"Continue" (resume the group's paused work)** while `Relay-To` names another role of the group: the planner does not do that role's work. It sets `Status: handoff` (keeping `Relay-To` and `Next action`), so that role continues: under auto relay it wakes; otherwise the user starts it in its window. If `Relay-To` is the planner itself, it continues.
  - Either way it commits and pushes the switch.
- A card left `in-progress` when the user switched away stays that way until the user turns back to its planner (above).
- Under auto relay, waiting agents of the inactive group keep waiting.

### 3.6 Opening and closing a group
- **A new task while one is unfinished** gets a third choice next to park and defer: **a parallel group**. After the user approves (with the group names, planners, and scopes; each group has a planner), the agent, in one commit:
  1. moves the current card to `.handoff/cards/<group1>.md` and renames the roles in its `Relay-To` and `Pipeline` to `<group1>-<role>`;
  2. renames the existing role folders to `<group1>-<role>` (`git mv`, so each role keeps its memory; `_template` stays);
  3. writes the board (`Active: <group1>`) and creates the new card and the new group's role folders (each `role.md` copied from the matching role, `memory.md` empty);
  4. pushes, and tells the user that windows waiting under auto relay must restart with the new role names (their `wait.sh` exits 4, because the old card is gone).
- Accepting a group's task sets its card to `done`; the user may then remove its line from the board (and delete its card). With one group left, the board stays.

### 3.7 Auto relay (`wait.sh`)
**At start** (local files, after the pull): if `.handoff/state.md` has an `Active:` line, it is a board. The role must have a group prefix (before the first `-`) that has a `- <group>:` line on the board; otherwise exit 64. The home card is `.handoff/cards/<group>.md` (derived from the name, not parsed from the line); its `Task` line is read now (missing: exit 64). Without a board, start as today.

**Each poll** (upstream), in this order:
1. **Exit 4 (home)**: the home group's line is gone from the upstream board, or its card is missing upstream, or that card is `idle` / `done`, or its `Task` line changed. For a role started without a board, a board upstream means the `Task` line is gone from `state.md`: exit 4, as today.
2. **Exit 1**: the upstream board's `Active:` is empty or its card is missing upstream.
3. **Wake (exit 0)**: the *active* card has `Status: handoff` and `Relay-To: <role>`. This also covers a cross-group question to a planner.
4. A switch of `Active` is not an exit; keep waiting.

Without a board, it behaves exactly as today.

### 3.8 Review roles: insider and outsider (user, 2026-12-04)
This applies to all projects, not only parallel mode.
- **Insider check (detail)**: before handing a spec on, the planner has it checked for obvious errors within the spec's own scope: by a subagent if its tool has one, otherwise by the `reviewer` role. It fixes the spec and records each finding's decision in the spec. The `reviewer` role stays the insider: it checks an artifact against its own inputs.
- **Outsider review (big picture)**: then the `auditor` reviews the spec against the whole project: does finishing this task break or change something elsewhere ("A is done, but D is affected")? It reads the project as a whole, not only the task's files; in parallel mode, also the other groups' scopes on the board.
- **The auditor reports to the planner that handed it the work** (a normal §6 handoff back), and the planner revises before the implementer starts. The user can still ask the auditor for a one-off report, which goes to the user.
- Standard pipeline: `planner (spec + insider check) -> auditor -> planner -> implementer -> planner -> user`.

## 4. Doc changes
- PROTOCOL: new §11 "Parallel task groups" (3.2–3.6 in short). §3 step 2 points to §11 for the board; §3 "A new task while one is unfinished" lists the third choice; §10 one line on the board (3.7). §11 states its own scope:
  - in parallel mode, "`state.md`" in §1 and §3–§6 means the role's group card (`.handoff/cards/<group>.md`); the board (`.handoff/state.md`) changes only for a switch, opening, or removing a group;
  - the chain of command overrides the `user` fallback of §0 and §6 for **every** non-planner role, custom roles included: they ask and hand off to their group's planner.
- `wait.sh`: board support (3.7).
- planner `role.md`: "In parallel mode, read the board first. You report to the user; your group's roles report to you. Before planning work that touches another group's scope, ask that group's planner (§11)."
- the other default roles' `role.md` (implementer, reviewer, auditor): one line each, "In parallel mode, report to your group's planner, never to the user (§11)."
- template/AGENTS.md rule 2: "One active agent at a time, also with parallel task groups (§11)."
- GUIDE: a "Parallel tasks" section: you talk only to the planners; how to open a second group; turning to another planner switches the group; accepting through the planner; what a cross-group question looks like.
- README: one line in "How it works". INSTALL: no change.
- Review roles (3.8):
  - `roles/auditor/role.md`: purpose "outsider review of the whole project: what this task changes elsewhere"; reading order kept (own assessment first, then the team's reasoning); report goes to the role that handed it the work (normally the planner), or to the user for a one-off audit. The `Does not` line "Route findings through the team: the report goes straight to `user`" is rewritten to match: findings are not softened or filtered by the team; the planner records a decision for every finding, and the user sees the report with those decisions.
  - `roles/planner/role.md`: "Before handing a spec on, have it checked within its scope (a subagent, or the `reviewer` role), fix it, then send it to the `auditor` for the big picture."
  - `roles/reviewer/role.md`: purpose "insider check of an artifact against its own inputs"; the line that sends goal and direction questions to the auditor becomes "big-picture impact belongs to the auditor".
  - README and GUIDE: the standard pipeline above; the default roles table. `examples/jwt-walkthrough/`: consistency check only (its `reviewer` plus one-off `auditor` flow stays valid).
  - Root AGENTS.md decision: "`reviewer` (insider: details within the task) and `auditor` (outsider: impact on the whole project; reports to the role that handed it the work, normally the planner) are separate roles."
- Root AGENTS.md: replace the deferred-parallel note (in `.agent-state.md` decisions) with a project decision: "Parallel task groups: one board, one active card, the user switches."

## 5. Verification
1. `wait.sh` with a board and a bare upstream in a scratch repo:
   - wake for my role on the active card; no wake while my group is inactive, then wake after a switch;
   - a cross-group question on the active card wakes the other planner;
   - home card `done`, or a changed `Task`, exits 4; a switch does not exit;
   - `Active` and cards are read from upstream, not the local files;
   - a role without a group, or a group not on the board, exits 64; a group name with `-` is not on the board (64);
   - the home group removed from the upstream board, or its card deleted, between polls: exit 4;
   - a role started without a board, then the upstream `state.md` becomes a board: exit 4;
   - upstream `Active:` empty, or naming a card that is missing: exit 1;
   - the home exit 4 wins over a wake on the active card in the same poll;
   - without a board, all earlier cases still pass.
2. Walkthrough on handoff-practice with agents:
   - open a second group from a running task (the agent asks, then writes the board, moves the card, renames the existing roles to `<group1>-<role>` in folders, `Relay-To` and `Pipeline`); `wait.sh <group1>-<role>` then runs without exit 64;
   - one cross-group question answered and recorded on both cards;
   - giving work to the other planner is refused while that question is pending, then switches after it is answered;
   - an implementer with a question hands off to its planner, not to `user`;
   - `接手` in parallel mode picks the active card;
   - pause `art` while `art-implementer` is `in-progress`, switch to `seo`, then tell `art-planner` to continue: it sets `Active: art` and `Status: handoff` to `art-implementer` without doing its work, and `wait.sh art-implementer` wakes;
   - `accepted` said to an inactive group's planner runs the switch checks first.
3. One short auto relay round with two groups: after the user gives work to the other planner, only that group's agents wake.
4. Consistency grep: board terms (`Active`, `cards/`), §11 references, the one-active-agent wording, and every description of `reviewer` and `auditor` (roles, README, GUIDE, AGENTS, example); `auditor/role.md` no longer says the report goes straight to `user` for a pipeline audit; §11 states the card stands in for `state.md` and overrides the §0/§6 `user` fallback for custom roles.

## 6. Risks
- More rules. Mitigation: parallel mode is opt-in; single-task projects see no change.
- A cross-group answer might commit the other group to work it never plans. Mitigation: the answering planner writes it into its own card.
- `wait.sh` depends on the `<group>-<role>` naming. Mitigation: exit 64 with a message.

## 7. Open questions for the user
None.

## 8. Review log
### Sonnet (2026-12-04), on rev 1
| # | Finding | Decision |
|---|---|---|
| 1 (P1) | The answering planner both "hands back the asker's card" and "never changes another card" | Accepted. It is a plain §6 handoff: the planner holds the asker's card while answering; it only adds a `Decisions` line to its own card (3.4). |
| 2 (P1) | Wake and exit read different cards without saying so | Accepted: wake on the active card, exit 4 on the home card, both from upstream (3.7). |
| 3 (P2) | Switching strands a pending cross-group question | Accepted: the switching agent refuses and asks (3.5). |
| 4 (P2) | An agent still working at the switch; leftovers | Accepted: checkpoint and stop before the switch; a dirty tree blocks it; `接手` after switching back. |
| 5 (P2) | `接手`, `user` hand-offs, and direct assignment in parallel mode | Accepted (3.3; the switching agent reports what the new card waits for). |
| 6 (P2) | Auditors; accept/cancel need a group | Accepted (3.3, 3.4). Q1 dropped. |
| 7 (P2) | wait.sh: upstream reads, `-` in names, missing group, board detection | Accepted (3.2, 3.7, 5.1). |
| 8 (P2) | Memory placement | Accepted: one sentence, no new files (3.2). |
| 9 (P3) | Wording vs §0, §6, "never stop without pushing" | Accepted. |
| 10 (P3) | Cuts | Partly. Q1 dropped and wait.sh change kept small. Kept: scope (the only way planners see boundaries), the third choice (it is where a second group starts), and one short auto relay round (waking across a switch is the main risk). |

### Rev 3 (2026-12-04), user input
The user is the general manager: they talk only to planners; every other role reports to its planner; cross-group problems go up to the planner, and planner talks to planner. Changes: 3.3 (chain of command; other roles never hand off to `user` in parallel mode; auditors report to their planner), 3.4 (crossing goes through the planner), 3.5 (no separate switch command: giving work to another group's planner switches; discussion alone does not), and the matching doc and verification lines.

### Rev 4 (2026-12-04), user input
Review roles: the subagent (or reviewer) is an insider that checks the spec's own details; the auditor is an outsider that reviews the impact on the whole project and reports back to the planner, who revises before implementation. Added §3.8 and its doc changes; the auditor's scope in parallel mode covers other groups.

### Auditor Neon (2026-12-08), on rev 4 ([review](2026-12-04-review-neon-plan-parallel.md))
| # | Finding | Decision |
|---|---|---|
| N1 (P1) | Opening a second group does not rename the first group's roles; `wait.sh` exits 64 | Accepted (3.6): rename role folders with `git mv` (memory kept, `_template` stays), rename roles in `Relay-To` and `Pipeline`, new group's `role.md` copied from the matching role; tell the user to restart waiting windows. Case added (5.2). |
| N2 (P1) | Switching back to a card `in-progress` on a non-planner role | Accepted (3.5): new direction → planner takes over; "continue" → `Status: handoff` to that role, planner does not do its work. Case added (5.2). |
| N3 (P2) | `wait.sh` board edge cases | Accepted (3.7): start check from local board, card path derived from the name, home exits 4 first (also when removed or deleted), empty/missing `Active` card exits 1. Cases added (5.1). |
| N4 (P2) | `auditor/role.md` `Does not` contradiction; §11 scope; example | Accepted (4): rewrite that line; §11 says the card stands in for `state.md` and overrides the §0/§6 `user` fallback for all non-planner roles including custom ones; example is a consistency check only. |
| N5 (P3) | `accepted`/`cancel` on an inactive group; stale §7 note | Accepted (3.3, 7). |
