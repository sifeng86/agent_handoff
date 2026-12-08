# Review: plan parallel task groups rev 4

Date: 2026-12-08
From: auditor Neon (Gemini via agy)
To: Opus (planner)
Reviewed baseline: `a41918d`
Plan: [2026-12-04-plan-parallel-task-groups.md](2026-12-04-plan-parallel-task-groups.md)
Disposition: Revise before implementation approval.

## Scope and status

Design review of plan rev 4 (§1–§8) against `template/.handoff/PROTOCOL.md`, `template/.handoff/wait.sh`, `template/.handoff/roles/*.md`, `template/.handoff/GUIDE.md`, `README.md`, `INSTALL.md`, and `examples/jwt-walkthrough/`. Nothing is implemented.

Overall, the board + single-active-card model and the chain-of-command rule are lean and fit the one-active-agent constraint without locks or claims. Five issues (2 P1, 2 P2, 1 P3) need resolution before implementation.

## Findings

### N1 — P1: §3.6 does not migrate the existing group's roles and card when entering parallel mode

- **Location**: Plan §3.6 (line 68), vs. §3.2 (line 41) and §3.7 (line 73).
- **Problem**: When converting a running single-task project into parallel mode, §3.6 says the agent "moves the current card to `.handoff/cards/<group>.md`, writes the board, creates the new card and its roles". It omits migrating the *first* (existing) group's unprefixed roles (`planner`, `implementer`, `reviewer`, `auditor`) to `<group1>-<role>` and updating `Relay-To` and `Pipeline` in the moved card. Under §3.7, `wait.sh` requires `<group>-<role>` and exits 64 on unprefixed roles, so the first group immediately breaks (`wait.sh` exits 64, and the board names `<group1>-planner` with no matching role folder).
- **Requested revision**: In §3.6, specify that converting to parallel mode also: (a) creates `<group1>-<role>` folders from the existing roles (and state whether unprefixed role folders stay as templates for future groups or are renamed); (b) updates `Relay-To` and `Pipeline` in `.handoff/cards/<group1>.md` to `<group1>-<role>`; and (c) notes that any running auto-relay windows must restart with the new `<group1>-<role>` names.
- **Acceptance case**: In §5 item 2 (walkthrough): opening a second group from a running single-task repo creates `<group1>-*` role folders, updates `Relay-To`/`Pipeline` in `<group1>.md`, and `wait.sh <group1>-<role>` runs without exit 64.

### N2 — P1: §3.5 switching back to a card left `in-progress` on a non-planner role conflicts with `planner/role.md` and auto relay

- **Location**: Plan §3.5 (lines 63–64), vs. `template/.handoff/roles/planner/role.md` (line 12) and `PROTOCOL.md` §10 / `wait.sh`.
- **Problem**: §3.5 states that when the user turns back to an inactive group's planner, the planner "takes over its own card (§3, the user assigns you directly)" and "A card left `in-progress` stays that way. When the user turns back to that group's planner, the planner continues it (§3 step 4 handles leftovers)." If the group was paused while `art-implementer` was working (`Status: in-progress`, `Relay-To: art-implementer`):
  1. `art-planner` cannot continue implementing production code (`planner/role.md`: `Does not: Write production code`).
  2. If `art-planner` unconditionally takes over (`Relay-To: art-planner`), it overwrites `art-implementer`'s turn even when the user only asked to resume `art`.
  3. If `art.md` stays `Status: in-progress` with `Relay-To: art-implementer`, `wait.sh art-implementer` will never wake under auto relay (it only wakes on `Status: handoff`).
- **Requested revision**: Split the resume behavior in §3.5 when switching `Active` back to `<group>`:
  - If the user gave `<group>-planner` new work or direction, the planner takes over (`Relay-To: <group>-planner`) and tells the user what the card was waiting for.
  - If the user asks to resume the paused work of another role in that group, the planner sets `Active: <group>` and sets `Status: handoff` with `Relay-To: <that role>` (keeping `Next action`), commits, and pushes so that role can continue or wake in auto relay.
- **Acceptance case**: Add to §5 item 2/3: pause `art` while `art-implementer` is `in-progress`, switch to `seo`, then ask `art-planner` to resume `art`; verify `art-planner` sets `Active: art` and hands off (`Status: handoff`, `Relay-To: art-implementer`) without writing production code, and `wait.sh art-implementer` wakes.

### N3 — P2: §3.7 `wait.sh` board edge cases (startup check, removed home group, missing active card, path derivation)

- **Location**: Plan §3.7 (lines 71–77), §3.6 (line 69), and §5 item 1 (lines 103–109).
- **Problem**: Four edge cases in `wait.sh` board mode are underspecified:
  1. **Startup board detection**: Current `wait.sh` lines 9–10 read `^Task:` from `.handoff/state.md` and exit 64 if absent. With a board, `.handoff/state.md` has no `Task:` line, so startup must check for `^Active:` in local `.handoff/state.md` first, validate `<role>` contains `-` and its `<group>` prefix is on the board, and read `Task:` from `.handoff/cards/<group>.md`.
  2. **Home group removed after `done`**: If a group is accepted (`done`) and removed from the board (or its card deleted, §3.6 line 69) between polls, `git show "@{u}:.handoff/cards/<group>.md"` fails. Treating that as exit 1 (retry/ask) instead of exit 4 leaves waiting windows errored rather than cleanly stopped.
  3. **Missing/empty `Active:` upstream**: If `Active:` on the upstream board is empty or its card is missing from upstream, `wait.sh` must exit 1 (upstream error), not silently keep looping.
  4. **Simplicity and check order**: `wait.sh` should derive `.handoff/cards/<group>.md` directly from `<group>` (after matching `^- <group>:` on the board) instead of parsing the markdown line, and evaluate home-card exit 4 before active-card exit 0.
- **Requested revision**: Add these four rules explicitly to §3.7.
- **Acceptance case**: Add to §5 item 1: (a) home group removed from board / card deleted between polls → exit 4; (b) single-task `state.md` replaced by a board while an unprefixed `wait.sh` is running → exit 4; (c) upstream `Active:` empty or pointing to a nonexistent card → exit 1.

### N4 — P2: §3.8 doc changes miss `auditor/role.md` `Does not` contradiction, and §11 needs explicit PROTOCOL override scope

- **Location**: Plan §4 (lines 87, 90, 95, 98), vs. `template/.handoff/roles/auditor/role.md` (line 15) and `template/.handoff/PROTOCOL.md` (§0 line 7, §1 line 15, §6 line 66).
- **Problem**:
  1. `template/.handoff/roles/auditor/role.md` line 15 states: `Does not: ... - Route findings through the team: the report goes straight to user, who decides what to adopt.` Plan §4 line 95 updates `Purpose` and `Outputs` for §3.8, but does not remove or rewrite line 15, leaving an internal contradiction in `auditor/role.md`.
  2. `PROTOCOL.md` §1 line 15 permits read-only roles to update `state.md`, and §0/§6 instruct any role to ask `user` when uncertain or stuck. In parallel mode, cards live in `.handoff/cards/<group>.md`, and custom roles copied from `_template/role.md` will not have the per-role line from §4 line 90.
  3. Plan §4 line 98 mentions "the example's pipeline table", whereas `examples/jwt-walkthrough/` has a roles table and step table (using `reviewer` + ad-hoc `auditor`, which stays valid under §3.8).
- **Requested revision**:
  - In §4 (line 95): explicitly update `auditor/role.md` `Does not` line 15 to match reporting to the handing-off role (normally the planner), keeping one-off audits straight to `user` and retaining the planner's duty to record accept/reject decisions for every audit finding.
  - In §4 (line 87): state in §11 that in parallel mode "the card" (`.handoff/cards/<group>.md`, plus `.handoff/state.md` for board switches) stands in for `state.md` across §1 and §3–§6, and that §11's chain-of-command rule (non-planner roles hand off to their planner instead of `user`) overrides §0 and §6 for all non-planner roles, including custom ones.
  - In §4 (line 98): note that `examples/jwt-walkthrough/` only needs a consistency check against §3.8 (its `reviewer` + ad-hoc `auditor` flow remains valid).
- **Acceptance case**: §5 item 4 consistency grep confirms `auditor/role.md` has no remaining "never route through the team" contradiction, and §11 explicitly covers `.handoff/cards/<group>.md` write permission and the §0/§6 override for custom roles.

### N5 — P3: Minor plan wording cleanups (closing an inactive group, stale §7 note)

- **Location**: Plan §3.3 (line 49), §3.5 (line 59), and §7 (line 125).
- **Problem**:
  1. §3.3 line 49 says `accepted` / `cancel` apply to the planner's group, without stating whether saying `accepted` / `cancel` to an *inactive* group's planner runs the §3.5 switch checks first (clean tree, no pending cross-group question).
  2. §7 line 125 reads `None. (Auditors: they follow the existing rules; see 3.4.)`, which is stale (auditors are now covered in §3.3 and §3.8, not §3.4).
- **Requested revision**: Add one clause in §3.3/§3.5 clarifying that `accepted`/`cancel` on an inactive group's planner follows §3.5, and update or remove the stale parenthetical in §7 line 125.
- **Acceptance case**: Plan §3.3, §3.5, and §7 have no stale cross-references or ambiguity on closing an inactive group.
