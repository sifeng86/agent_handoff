# Plan: the `main` group, flexible review routes, and the review loop

Date: 2026-12-09. Baseline: `46e6b17`. Author: planner (Claude Opus).
Status: rev 5 (Neon re-review of rev 4: `pass with notes`; notes applied). Waiting for user approval. Nothing here is implemented.
Reviews: Sonnet (insider), then one auditor chosen by the user.

## 1. Goal and user decisions (2026-12-09)
A. **The `main` group.** In parallel mode one group is always `main`. Its planner (`main-planner`) coordinates all groups; it can have any roles (`main-auditor`, `main-implementer`, ...); it owns everything that no other group's scope covers. No extra layer: `main` is a group like the others.
   1. The user normally talks to `main-planner`, and may still talk to any group's planner directly.
   2. The user decides switches, or `main-planner` does, following a direction the user gave (e.g. "finish SEO before art"). Other planners never switch.
   3. Cross-group questions go planner to planner directly; disagreement or priorities go to `main-planner`; if it cannot decide, to the user.
B. **Review routes are the user's choice.** The standard route (§3.8 of the parallel plan) is a default, not a rule: the user may pick who does the insider check (any agent or model), which auditor (Astra, Neon, ...), or no auditor.
C. **Every role thinks, not only follows.** On taking a task, every role checks it first, judges whether it makes sense, and says what upstream missed (logic, details, impact), even if the checklist does not ask.
D. **The review loop converges.** The auditor (and reviewer) gives a fix or direction with every finding, not only the problem. The planner decides on each finding and discusses with the auditor until the auditor passes it; only then does the implementer start. Why: auditors kept rejecting without saying what would pass, and the loop went around many times.
E. **Templates and examples** (user, 2026-12-09), so users can copy and adapt: a full parallel-groups example, pipeline recipes, document templates installed into projects, and an agents-roster example.

## 2. Out of scope
- More layers above `main` (user decision: no second layer).
- Collapsing back from parallel mode to a single card (not needed yet; `main` is never removed, so the board always has a group).
- Changes to `wait.sh`: `main` roles are ordinary `<group>-<role>` names.

## 3. Design

### 3.1 The `main` group (PROTOCOL §11)
- **Board**: `main` is always on the board, never removed. Its line: `- main: planner main-planner; scope: coordination of all groups, and everything no other group's scope covers`.
- **Main's card is a standing card**: when `main` has no task of its own it reads `Task: Coordinate groups`, `Status: handoff`, `Relay-To: user`, `Next action: waiting for the user`. It is never `idle` or `done` (so `wait.sh main-<role>` does not exit 4). When the user accepts or cancels a task of `main`'s own, the card returns to this standing state instead of `done`; a new own task replaces the `Task` line (main's waiting windows exit 4 and restart, as for any new task).
- **Opening parallel mode** (today §11 "Opening a second group"): the running task goes to the group the user names, default `main` (`cards/main.md`, `main-<role>`). If it goes to another group, `main` is created as well, with `main-planner` and a standing card. The "no planner: create one" rule stays.
- **Ownership**: work that fits no group's scope, or spans several, belongs to `main`. A planner that finds such work asks `main-planner` (cross-group question).
- **Talking to planners**: the user's default contact is `main-planner`. Direct work to another group's planner is still allowed (today's rule). Non-planner roles still report only to their own planner.
- **Coordination does not switch**: instructions to `main-planner` about coordination (priorities, directions, ownership, status questions) do not change `Active`. It records them as `Decisions` on its own card and acts (answering, editing board scopes). Only work in `main`'s own scope switches to `main`, as for any group.
- **Switching**: as today, on the user's word; or by `main-planner` when a recorded user direction says so (a `Decisions` line on `main`'s card, e.g. "- 2026-12-09 user: finish SEO before art"). `main-planner` may switch only while it holds the active card (it was handed to it) or the working agent has stopped. If it holds another group's card, it first finishes its part and hands that card back (to that group's planner, or `user`), in the same commit as the switch, so switch check 2 holds and no card is left with `Relay-To: main-planner`; it runs the switch checks, uses the "continue" branch (hands to the target card's existing `Relay-To`, never does that group's work), and tells the user. Other planners never switch on their own.
- **Cross-group questions**: unchanged (planner to planner). If the two planners disagree, or it is about priority, the asking planner hands the active card to `main-planner`. It decides, records the decision on the active card and as a `Decisions` line on both planners' cards (or its own, if `main` is one of the two), and hands back; if it needs the user (priority, scope, or `main` is itself one of the disagreeing groups), it hands off to `user`.
- **Coordination is not main's own task**: when `main-planner` answers or arbitrates, it works on the card handed to it (today's cross-group rule) and may add `Decisions` / `Next action` notes to its own card; it does not move its own card's `Status` or `Relay-To`.
- **Finishing a group's task** (user decision): the group's planner verifies. If the user gave the task through `main-planner` (recorded as `- <date> user via main-planner: ...` in that group's `Decisions`), the pipeline ends `... -> <g>-planner -> main-planner -> user` (main gathers and reports); if the user gave it directly to that planner, it ends `... -> <g>-planner -> user`. §11 "Chain of command" is rewritten to say both. `accepted` / `cancel` said to `main-planner` close the card it just reported to the user (`Relay-To: user`) or the group the user names; they return `main`'s own card to the standing state only for a task of `main`'s own; if unclear, it asks. Said to another planner, they apply to its group (as today).

### 3.2 Review routes are configurable (PROTOCOL §4 `Pipeline`, planner role)
- The standard route stays the default: `planner (spec + insider check) -> auditor -> planner -> implementer -> planner -> user`.
- The user may change it per task in the `Pipeline` (as today): who checks the spec (a subagent of any model, the `reviewer` role, or another agent), which auditor, or no auditor. Planner `role.md`: "unless the `Pipeline` or the user says otherwise" on the insider-check and auditor line.
- Which agent plays a role (e.g. auditor Astra or Neon) is the user's choice per review; projects may list their agents in `AGENTS.md` (as this repo does). No new mechanism.

### 3.3 Every role checks and thinks (PROTOCOL §0 and §3 step 5)
Today §3 step 5 only asks "clear, consistent, enough to finish?". Extend it:
- Also judge whether the task makes sense: does it reach its goal; is there logic, a case, or an impact upstream missed?
- Blocking problems: ask before starting (as today). Non-blocking ones: write them under "Observations" in your result or handoff file, with a suggestion; do not silently fix or expand scope. The receiver answers each observation (accept, defer, reject) at its next handoff.
- One line in §0 ("Ask, don't guess"): "Don't only follow the checklist: if something upstream looks wrong or missing, say so."

### 3.4 Findings carry a fix; the review loop converges (auditor, reviewer, planner roles; PROTOCOL §6)
- **Every finding** (auditor and reviewer): problem, evidence, severity, a **concrete fix or direction**, and a **pass condition** ("pass when ..."). A finding without a fix is a question, and is marked as one.
- **One vocabulary for both roles**: severity `blocker` / `major` / `minor`; only `blocker` and `major` block, `minor` is a note the planner may accept or defer. Verdict `pass`, `pass with notes`, or `changes-requested` (the reviewer's `approve` becomes `pass`).
- **Planner's reply**: for each finding, accept, accept with a different fix, or reject, with a reason; then hand back to the same auditor for a re-review.
- **Re-review is narrow** (auditor and reviewer): only the open findings and what changed since the last report. New findings in a re-review only for problems the changes introduced, or a `blocker`. A rejected finding: accept the reason, or keep it with a counter-argument. The reviewer's "one pass per handoff" stays: each re-review is a new handoff.
- **Ending the loop**: when the `Pipeline` has a review or audit step, the implementer starts only after `pass` / `pass with notes`. The planner (not the auditor) hands off to `user` when: the same finding gets `changes-requested` a second time in a row (after the planner rejected it or fixed it differently), or a third review round still has an open `blocker` / `major`. This is today's §6 "same issue comes back a second time", made countable.

### 3.5 Templates and examples (E)
Formats that agents must follow go into the installed template (short); full worked examples stay in this repo's `examples/` (not installed).
- **Document templates, installed**: `template/.handoff/templates/` with four short files, project-owned like roles (install copies them; Update offers new or changed ones, never overwrites):
  - `review.md`: header (artifact, baseline, reviewer, round), findings (problem, evidence, severity `blocker`/`major`/`minor`, fix or direction, pass condition), re-review section (each open finding: resolved / still open with reason), verdict `pass` / `pass with notes` / `changes-requested`. Used by `reviewer` and `auditor`.
  - `result.md`: what changed, verification commands and real output, known gaps, **Observations** (each with a suggestion; the receiver's answer next to it).
  - `question.md`: question, context, options with trade-offs, the asker's recommendation, answer (filled by the receiver), decision.
  - `spec.md`: goal, scope / out of scope, acceptance criteria, verification commands, stop conditions, insider-check log, review log.
  Roles' `Outputs` lines point to the matching template ("use `.handoff/templates/<name>.md`").
- **Pipeline recipes, not installed**: `examples/pipelines.md`, copy-ready `Pipeline:` checklists, each with one line on when to use it: standard (insider check + auditor); no auditor; insider check by another agent; a specific auditor; high-risk (code reviewed too); small fix; design only; a group task given through `main-planner`. README and GUIDE "Common pipelines" link to it instead of growing; GUIDE is installed, so it names it as "`examples/pipelines.md` in the agent_handoff repo" with the repo URL, never a relative link.
- **Parallel-groups example, not installed**: `examples/parallel-groups/` in the style of `jwt-walkthrough`: `README.md` (scenario: a website with `main`, `art`, `seo`), `steps.md` (one round: open parallel mode, give `art` work through `main-planner`, an art implementer's cross-group question, planners disagree, `main-planner` arbitrates, a review round with fix + pass condition and a narrow re-review ending in `pass`, acceptance through `main-planner`), and the files it creates: the board, `cards/main.md` (standing), `cards/art.md`, `cards/seo.md`, a question file, a review file using the template.
- **Agents roster, installed as an optional example**: below the handoff block in `template/AGENTS.md`, a commented example the user may fill in: `<!-- Agents (optional): planner = Claude Opus (Claude Code); implementer = Codex; auditor = Gemini via agy. The user picks per review. -->`. GUIDE says where to write it.
- **`examples/jwt-walkthrough/`**: its review and audit files are rewritten in the new finding format (fix, pass condition, verdict) so the old example does not teach the old format.

## 4. Doc changes
- PROTOCOL: §0 one line (3.3); §3 step 5 (3.3); §6 review loop in short (3.4: fix and pass condition, narrow re-review, dispute to user); §11 `main` (3.1), including the "frozen" and board-edit exceptions for `main-planner`: coordination `Decisions` on its own card, board scope edits without a switch, and arbitration `Decisions` on the disagreeing planners' cards.
- Roles: planner (3.2 default route; 3.4 reply per finding and re-review until pass; the parallel-mode line points to §11 for `main`); auditor and reviewer (3.4, one shared vocabulary); implementer (3.3 observations, one line).
- template/AGENTS.md rule 2: "check the task and say what upstream missed" (short).
- GUIDE: "Parallel tasks" rewritten around `main`; review routes are your choice; how the review loop ends.
- README: "How it works" parallel line mentions `main`; one line that routes are configurable.
- Root AGENTS.md: project decisions: "`main` coordinates all groups and owns unassigned work"; "findings carry a fix and a pass condition; re-reviews are narrow".
- Templates and examples (3.5): new `template/.handoff/templates/` (4 files), `examples/pipelines.md`, `examples/parallel-groups/`; the AGENTS roster comment; jwt-walkthrough review/audit files in the new format; INSTALL Step 4.2 copies `templates/`, Update step 3 diffs it like roles; README manual Update adds a `diff -ru` for `templates/`; README "Templates and examples" list (one line each).

## 5. Verification
Implementation results (codex, 2026-12-09; implementation `e60d959`; full output in `2026-12-09-report-implementer-main-group.md`):
- Item 1: PASS. Consistency scan across template/root docs/examples; shared vocabulary, configurable routes, main/direct contact, review gates and Observations agree. No obsolete `approve` verdict or unconditional ban on agent switching remains in the shipped docs.
- Item 2: PASS. Unmodified wait.sh, real local bare upstream in scratch: main-planner and main-auditor stay alive after 2 seconds on standing main (harness then terminates them); a main-planner handoff on active art exits 0; unprefixed planner exits 64. Script and `.agent-state.md` are byte-identical to relay baseline `c5b0227`.
- Item 3: NOT RUN by implementer; the planner owns the live handoff-practice walkthrough per relay.
- Item 4: PASS. PROTOCOL section comparison against `c5b0227`: only §§0, 3, 6, 11 changed; all other sections are byte-identical. Single-task behavior changes are input checking/Observations and the review loop; no board requirement was added to it.
- Item 5: PASS. Four template schemas, nine role-template references, eight recipes ending in user, GUIDE repo URL, and three example cards checked. Parallel walkthrough inspected step by step for opening, unchanged Active during questions/coordination, handback before switching, narrow review, and acceptance of art through main. Scratch INSTALL Step 4 copied all four templates and preserved entry/import. Scratch clone of handoff-practice offered four new templates without changing any existing file; simulated update preserved 52 project-owned files and retained a customized existing review template. No push from scratch. `git diff --check`: exit 0.

1. Consistency grep: `main`, `main-planner`, §11, "pass condition", "re-review", "Observations", and every reviewer/auditor/planner description (roles, PROTOCOL, GUIDE, README, INSTALL, AGENTS, example); no text still says the auditor route is mandatory or that the user talks only to group planners without the direct-contact exception.
2. `wait.sh`: unchanged; scratch runs with a board that has `main`: a freshly opened standing `main` card (`handoff` to `user`): `wait.sh main-planner` neither wakes nor exits; a cross-group question to `main-planner` on another group's active card wakes it (0); `wait.sh main-auditor` starts (no 64); `wait.sh planner` exits 64.
3. Walkthrough on handoff-practice (headless Codex per role, as on 2026-12-09):
   - open parallel mode: the running task becomes `main` (card and `main-*` roles), a second group `docs` is created; once more from a task without a planner (`main-planner` is created);
   - a coordination instruction to `main-planner` (e.g. a priority) is recorded and does not change `Active`;
   - a group planner finds unassigned work and asks `main-planner`; `main-planner` takes it into `main`;
   - two planners disagree (prompted) and the card goes to `main-planner`, which decides;
   - `main-planner`, holding the active card, switches by a recorded user direction with the "continue" branch, and tells the user;
   - a group task given through `main-planner` ends `<g>-planner -> main-planner -> user`, and `accepted` said to `main-planner` closes that group's card (not `main`'s);
   - accepting `main`'s own task returns its card to the standing state, not `done`;
   - a review round: the auditor gives a fix and pass condition per finding; the planner rejects one with a reason; the re-review checks only open findings and changes; the auditor passes; only then the implementer starts;
   - an implementer notices something upstream missed and reports it as an observation without expanding scope.
4. Single-task projects: §3.3 and §3.4 apply; nothing else changes.
5. Templates and examples: every template field matches the rules it serves (grep: severity and verdict words, "pass condition", "Observations"); every role `Outputs` line points to an existing template; each recipe in `examples/pipelines.md` uses only default role names (or `<group>-<role>` / `main-planner` in the parallel recipe) and ends with `user`; GUIDE has no relative link to `examples/`; `examples/parallel-groups/` files agree with §11 (board format, standing `main` card, `Relay-To` at each step) checked step by step; an install dry run in a scratch folder (follow INSTALL Step 4) copies `templates/`, and an Update dry run on handoff-practice offers the new templates without overwriting anything.

## 6. Risks
- More text in PROTOCOL. Mitigation: short lines; `main` reuses existing group rules.
- An auditor's narrow re-review might miss a new problem elsewhere. Mitigation: changes are still re-checked, and a P1 always counts.
- "Say what upstream missed" could become noise. Mitigation: non-blocking items go to one "Observations" section; scope never grows without the planner.

## 7. Open questions for the user
None.

## 8. Review log
### Sonnet (2026-12-09), on rev 1 (insider check)
| # | Finding | Decision |
|---|---|---|
| F1 (P1) | An idle/done `main` card makes `main-*` waits exit 4 | Accepted (3.1): standing card, never `idle`/`done`. Case added (5.2). |
| F2 (P1) | Talking to `main-planner` would switch to `main` | Accepted (3.1): coordination does not switch. Case added. |
| F3 (P2) | How `main-planner` switches | Accepted (3.1): only while holding the active card or after the agent stopped; "continue" branch. |
| F4 (P2) | Finishing through main conflicts with §11 | Partly: the main hop is the user's decision, kept; recorded as `user via main-planner`; §11 rewritten to state both endings. |
| F5 (P2) | Loop end and dispute counting | Accepted (3.4): second `changes-requested` on a finding, or a third round with open blocker/major, goes to `user` through the planner. |
| F6 (P2) | Mixed severity and verdict terms | Accepted (3.4): `blocker`/`major`/`minor`; `pass`/`pass with notes`/`changes-requested`. |
| F7 (P2) | Where main's arbitration is recorded | Accepted (3.1). |
| F8 (P3) | Observations can be lost | Accepted (3.3): the receiver answers each at its next handoff. |
| F9 (P3) | Opening branch confusing | Accepted (3.1). |
| F10 (P3) | Missing cases | Accepted (5.2, 5.3). `main` is never removed, already stated. |
| Cuts | `main-auditor` default; planner duty line; README/INSTALL lines; separate reviewer rule | Accepted. |

### Auditor Neon (2026-12-09), on rev 2 ([review](2026-12-09-review-neon-plan-main-group.md)), verdict `changes-requested`
| # | Finding | Decision |
|---|---|---|
| F1 (major) | `accepted` to `main-planner` would reset `main`'s card, not the gathered group's | Accepted (3.1): it closes the card it reported, or the named group; `main`'s own card only for main's own task; else ask. Case extended (5.3). |
| F2 (major) | Switching while holding another group's card fails switch check 2 | Accepted (3.1): hand that card back first, same commit. |
| F3 (minor) | §11 frozen/board-edit exceptions; "only after pass" needs a pipeline qualifier | Accepted (3.4, 4). |
Re-review (rev 3, `9d21acb`): F1–F3 resolved, no new issues, verdict `pass`.

### Rev 4 (2026-12-09), user input
The user asked for more templates and examples and chose all four proposed: the parallel-groups example, pipeline recipes, document templates installed into projects, and an agents-roster example. Added E (§1), §3.5, doc changes, and verification item 5. Scope grew after the auditor's `pass`, so §3.5 goes to a narrow re-review.

### Auditor Neon (2026-12-09), re-review of rev 4, verdict `pass with notes`
| # | Finding | Decision |
|---|---|---|
| F4 (minor) | Installed GUIDE must not link relatively to `examples/` | Accepted (3.5, 5.5). |
| F5 (minor) | "INSTALL: no change" contradiction; README manual Update for `templates/`; recipe role names | Accepted (4, 5.5). |

Planner acceptance (2026-12-09): reviewed every diff of `e60d959..e858b66`; own checks: wait.sh byte-identical, standing main card with wait.sh (main-planner 0 when handed a question, main-auditor 3, seo-planner 3, planner 64), no relative `examples/` link in installed files, no old verdict words. Accepted; §5 item 3 follows.

§5 item 3, walkthrough (planner, 2026-12-09): handoff-practice `8ef9ae4..d05a97d`, every role played by headless Codex (gpt-6.1-sol, effort medium), checked after each step:
- PASS: single task with insider check, auditor (`pass`, new review template), planner, implementer (`b098d0e..7806692`).
- PASS: open parallel mode, running task to `main` by default, `main-*` roles, docs card frozen (`da4b5fa`); wait.sh main-implementer 0, main-planner 3, docs-planner 3, implementer 64.
- PASS: coordination to main-planner recorded, `Active` unchanged; docs card `user via main-planner` (`a5b0f3c`).
- PASS: accepting main's own task returned its standing card; main switched to docs by the recorded direction, handing to the existing `Relay-To` (`3c29594`).
- PASS: docs-planner found work outside its scope (`__doc__`) and asked main-planner; it also raised an upstream omission on its own (§3.3) (`85946eb`); main answered with notes on its own card, unchanged Status/Relay-To (`a963b11`).
- PASS: group task through main ended docs-planner -> main-planner -> user; `驗收通過` to main-planner closed docs, not main (`1f5f643..6f29d3d`).
- Not run live: the planner rejecting a finding and a narrow re-review (the auditor passed with no findings; the loop was exercised in the real Neon reviews of this plan, rev 2-4); two non-main planners disagreeing and main arbitrating (covered by `examples/parallel-groups/`); opening from a task without a planner.
- Observation: main's standing card kept the finished task's `Pipeline` checklist; the standing state should also clear `Pipeline` (and `Completed`).

Standing-card fix (2026-12-09): implementer codex `e192e00` (PROTOCOL §11 Main, GUIDE): standing state also clears `Pipeline` and `Completed`. Planner reviewed the diff: accepted. Practice groups closed in handoff-practice `c081f77`.
