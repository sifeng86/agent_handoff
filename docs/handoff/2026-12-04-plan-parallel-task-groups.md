# Plan: parallel task groups

Date: 2026-12-04. Baseline: `2b888b8`. Author: planner (Claude Opus).
Status: rev 2 (after the Sonnet review, §8). Nothing here is implemented.
Reviews: Sonnet, then one auditor chosen by the user.

## 1. Goal
Several tasks can be open at once, each with its own roles: for example art (art-planner, art-implementer, art-auditor) and SEO (seo-planner, seo-implementer, seo-auditor). **Still only one agent runs at a time**, because agents working in parallel cause file conflicts. So the user runs art for a while, then switches to SEO, and so on.

Planners know about the other groups. When a step crosses into another group's area, the planner first asks that group's planner, and both sides record the outcome.

User decisions (2026-12-04):
- Each group has its own roles (`<group>-<role>`).
- **The user decides when to switch**; agents never switch on their own. The only exception is a cross-group question (§3.4), which passes the turn without switching the group.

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

### 3.3 Whose turn it is
- Only the **active card** moves. Its `Relay-To` names the one role that may work. Other cards are frozen until the user switches to them.
- `接手` / `resume` in parallel mode: read the board, then the active card, then §3 as today.
- The user assigns a role of an inactive group directly: the agent asks the user to switch first (§3.5), so that it never edits a frozen card.
- `accepted` / `驗收通過` and `cancel` name the group (`驗收通過 art`); if they don't, the agent asks which group.

### 3.4 Crossing into another group
This is an ordinary §6 handoff ("asking is a handoff"), not a new rule:
1. A role whose step touches another group's scope asks that group's planner before acting: it writes the question in the artifacts folder and hands off **its own (active) card** to `<other>-planner`. `Active` does not change.
2. The other planner works on that card like any role it is handed: it answers in the question file, adds a `Decisions` line, and hands the card back. It now holds that card's baton, so changing its `Relay-To` is allowed by §6.
3. Both sides record the outcome. The answering planner also adds one `Decisions` line to **its own card** (and a `Next action` note if its group must do something). It never changes that card's `Status` or `Relay-To`.
4. A planner that disagrees, or needs its user, hands off to `user`.
Only in-loop roles ask across groups. Auditors report to the user, as today.

### 3.5 Switching groups
- The user says `換 seo` / `switch to seo` to any agent. Before switching, the working agent (if any) checkpoints and stops; the user stops it as today (§0).
- The switching agent checks first, and asks the user instead of switching if:
  - `git status` is not clean (uncommitted work of the current group);
  - the active card is handed to a role of another group (a pending cross-group question, which would be stranded).
- Then it sets `Active: seo`, commits, pushes, and stops. It does no other work. It tells the user what the new active card is waiting for (e.g. `Relay-To: user`).
- A card left `in-progress` stays that way. When the user switches back, they say `接手` to continue that role (§3 step 4 handles leftovers).
- Under auto relay, waiting agents of the inactive group keep waiting.

### 3.6 Opening and closing a group
- **A new task while one is unfinished** gets a third choice next to park and defer: **a parallel group**. After the user approves (with the group names, planners, and scopes), the agent moves the current card to `.handoff/cards/<group>.md`, writes the board, creates the new card and its roles, commits, and pushes. `Active` stays on the current group.
- Accepting a group's task sets its card to `done`; the user may then remove its line from the board. With one group left, the board stays.

### 3.7 Auto relay (`wait.sh`)
With a board (`^Active:` in the upstream `.handoff/state.md`), `wait.sh <role>`:
- **Home card**: the group named by the role's prefix (before the first `-`), which must be on the board; otherwise exit 64. Its `Task` line is read at start (from the local card after the pull).
- **Wake (exit 0)**: the *active* card (read from upstream) has `Status: handoff` and `Relay-To: <role>`. This also covers a cross-group question to a planner.
- **Exit 4**: the *home* card (read from upstream) is `idle` or `done`, or its `Task` line changed.
- A switch of `Active` is not an exit.
Without a board, it behaves exactly as today.

## 4. Doc changes
- PROTOCOL: new §11 "Parallel task groups" (3.2–3.6 in short). §3 step 2 points to §11 for the board; §3 "A new task while one is unfinished" lists the third choice; §10 one line on the board (3.7).
- `wait.sh`: board support (3.7).
- planner `role.md`: "In parallel mode, read the board first. Before planning work that touches another group's scope, ask that group's planner (§11)."
- template/AGENTS.md rule 2: "One active agent at a time, also with parallel task groups (§11)."
- GUIDE: a "Parallel tasks" section: how to open a second group, `換 <group>`, `驗收通過 <group>`, and what a cross-group question looks like.
- README: one line in "How it works". INSTALL: no change.
- Root AGENTS.md: replace the deferred-parallel note (in `.agent-state.md` decisions) with a project decision: "Parallel task groups: one board, one active card, the user switches."

## 5. Verification
1. `wait.sh` with a board and a bare upstream in a scratch repo:
   - wake for my role on the active card; no wake while my group is inactive, then wake after a switch;
   - a cross-group question on the active card wakes the other planner;
   - home card `done`, or a changed `Task`, exits 4; a switch does not exit;
   - `Active` and cards are read from upstream, not the local files;
   - a role without a group, or a group not on the board, exits 64; a group name with `-` is not on the board (64);
   - without a board, all earlier cases still pass.
2. Walkthrough on handoff-practice with agents:
   - open a second group from a running task (the agent asks, then writes the board and moves the card);
   - one cross-group question answered and recorded on both cards;
   - `換 <group>` refused while that question is pending, then accepted after it is answered;
   - `接手` in parallel mode picks the active card.
3. One short auto relay round with two groups: after `換 <group>`, only that group's agents wake.
4. Consistency grep: board terms (`Active`, `cards/`), §11 references, the one-active-agent wording.

## 6. Risks
- More rules. Mitigation: parallel mode is opt-in; single-task projects see no change.
- A cross-group answer might commit the other group to work it never plans. Mitigation: the answering planner writes it into its own card.
- `wait.sh` depends on the `<group>-<role>` naming. Mitigation: exit 64 with a message.

## 7. Open questions for the user
None. (Auditors: they follow the existing rules; see 3.4.)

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
