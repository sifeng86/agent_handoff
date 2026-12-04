# Plan: parallel task groups

Date: 2026-12-04. Baseline: `2b888b8`. Author: planner (Claude Opus).
Status: rev 1, draft. Nothing here is implemented.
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
A project with one task keeps `.handoff/state.md` as its only card. Nothing in this plan changes that. Parallel mode starts only when the user opens a second group (§3.6).

### 3.2 The board
In parallel mode, `.handoff/state.md` becomes the **board**:

```
Active: art
Groups:
- art: .handoff/cards/art.md (planner: art-planner; scope: assets/, css/, visual design)
- seo: .handoff/cards/seo.md (planner: seo-planner; scope: meta tags, sitemap, robots.txt, page copy)
```

- `Active`: the group whose card moves now. Only the user changes it (§3.5).
- `Groups`: one line per group: its card, its planner, and its **scope** (the files and topics it owns). The scope is what tells a planner where the boundaries are.
- Each card in `.handoff/cards/<group>.md` has today's fields (`Status`, `Relay-To`, `Task`, `Pipeline`, `Next action`, `Completed`, `Decisions`, `Artifacts`).

### 3.3 Whose turn it is
- Only the **active card** moves. Its `Relay-To` names the one role that may work. All other cards are frozen until the user switches to them.
- Roles are folders named `<group>-<role>` (`art-planner`, `seo-implementer`, ...), copied from `_template/` or from a default role.

### 3.4 Crossing into another group
- A role whose step touches another group's scope asks that group's planner before acting. Asking is a handoff (§6): write the question in the artifacts folder, set **its own card** to `Status: handoff`, `Relay-To: <other>-planner`, then commit and push. `Active` does not change.
- The other planner answers in that card's context: it writes the answer, records any commitment in **its own card** (`Decisions`, and `Next action` if its group must do something), and hands the active card back to the asker. It never changes another card's `Relay-To` otherwise.
- A planner that disagrees, or cannot answer without its user, hands off to `user`.
- Planner role, one line: "In parallel mode, read the board first. Before planning work that touches another group's scope, ask that group's planner."

### 3.5 Switching groups
- The user says `換 SEO` / `switch to seo` to any agent. That agent sets `Active: seo` on the board, commits, and pushes. It does not do any other work.
- Before switching, the user stops the agent that is working (one active agent, §0). A card left `in-progress` stays that way and continues when the user switches back (§3 step 4 handles leftovers).
- Under auto relay, the waiting agents of the inactive group keep waiting. They wake only when their group is active again and its card hands off to them.

### 3.6 Opening and closing a group
- **A new task while one is unfinished** (§3 today: park or defer) gets a third choice: **run it as a parallel group**. The agent then moves the current card to `.handoff/cards/<group>.md`, writes the board, creates the new card and its roles, and asks the user for the group names, planners, and scopes. Nothing switches: `Active` stays on the current group until the user says so.
- **Accepting** a group's task sets its card to `done`. The user may then remove its line from the board. With one group left, the board can stay; going back to a single card is not needed.

### 3.7 Auto relay (`wait.sh`)
`wait.sh <role>` reads the board when `.handoff/state.md` has an `Active:` line:
- The **home card** is the role's own group: the part of the role name before the first `-` (`seo-planner` → `cards/seo.md`). In parallel mode, a role name without a group is a setup error (exit 64).
- **Wake (exit 0)** when the active card has `Status: handoff` and `Relay-To: <role>`. This also covers cross-group questions to a planner.
- **Exit 4** when the home card is `idle` or `done`, or its `Task` line changed.
- Switching `Active` is not an exit: the waits continue.
- Without a board, it behaves exactly as today.

## 4. Doc changes
- PROTOCOL: new §11 "Parallel task groups" (board, active card, crossing, switching, opening/closing). §3 step 2 (role from the active card's `Relay-To`), §3 "A new task while one is unfinished" (third choice), §4 (board and cards), §10 (the home card; switching does not stop waits).
- `wait.sh`: board support (§3.7).
- planner `role.md`: the board and crossing line.
- template/AGENTS.md rule 2: "One active agent at a time, also with parallel task groups".
- GUIDE: a "Parallel tasks" section: how to open a second group, `換 <group>`, what cross-group questions look like.
- README: one line in "How it works". INSTALL: no change (new projects start single).
- Root AGENTS.md: replace the deferred decision with "Parallel task groups: one board, one active card, the user switches."
- examples: none (the JWT walkthrough stays single).

## 5. Verification
1. `wait.sh` cases with a board: wake for my role on the active card; no wake while my group is inactive, then wake after the switch; cross-group question to a planner wakes it; home card `done` or changed `Task` exits 4; a switch does not exit; a role without a group in parallel mode exits 64; without a board, all earlier cases still pass.
2. Walkthrough on handoff-practice: open a second group from a running task (the agent writes the board and moves the card), switch twice, and one cross-group question from one planner to the other, answered and recorded on both cards.
3. Real auto relay: two groups, one window per role that takes part; switch with `換 <group>`; check that only the active group's agents wake.
4. Consistency grep: board terms (`Active`, `cards/`), §11 references, the one-active-agent wording.

## 6. Risks
- More files and rules. Mitigation: parallel mode is opt-in, and single-task projects see no change.
- A cross-group answer might commit the other group to work it never plans. Mitigation: the answering planner writes the commitment into its own card.
- Role naming (`<group>-<role>`) is a convention that `wait.sh` depends on. Mitigation: exit 64 with a message when it is missing.

## 7. Open questions for the user
- Q1. Should a group's auditor also be able to check across groups (e.g. art-auditor reviewing SEO changes that touch art)? Proposal: no; it asks the other planner, like any role.

## 8. Review log
