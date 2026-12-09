# Plan: the `main` group, flexible review routes, and the review loop

Date: 2026-12-09. Baseline: `46e6b17`. Author: planner (Claude Opus).
Status: rev 1. Nothing here is implemented.
Reviews: Sonnet (insider), then one auditor chosen by the user.

## 1. Goal and user decisions (2026-12-09)
A. **The `main` group.** In parallel mode one group is always `main`. Its planner (`main-planner`) coordinates all groups; it can have any roles (`main-auditor`, `main-implementer`, ...); it owns everything that no other group's scope covers. No extra layer: `main` is a group like the others.
   1. The user normally talks to `main-planner`, and may still talk to any group's planner directly.
   2. The user decides switches, or `main-planner` does, following a direction the user gave (e.g. "finish SEO before art"). Other planners never switch.
   3. Cross-group questions go planner to planner directly; disagreement or priorities go to `main-planner`; if it cannot decide, to the user.
B. **Review routes are the user's choice.** The standard route (§3.8 of the parallel plan) is a default, not a rule: the user may pick who does the insider check (any agent or model), which auditor (Astra, Neon, ...), or no auditor.
C. **Every role thinks, not only follows.** On taking a task, every role checks it first, judges whether it makes sense, and says what upstream missed (logic, details, impact), even if the checklist does not ask.
D. **The review loop converges.** The auditor (and reviewer) gives a fix or direction with every finding, not only the problem. The planner decides on each finding and discusses with the auditor until the auditor passes it; only then does the implementer start. Why: auditors kept rejecting without saying what would pass, and the loop went around many times.

## 2. Out of scope
- More layers above `main` (user decision: no second layer).
- Collapsing back from parallel mode to a single card (not needed yet; `main` is never removed, so the board always has a group).
- Changes to `wait.sh`: `main` roles are ordinary `<group>-<role>` names.

## 3. Design

### 3.1 The `main` group (PROTOCOL §11)
- **Board**: `main` is always on the board, never removed. Its line: `- main: planner main-planner; scope: coordination of all groups, and everything no other group's scope covers`.
- **Opening parallel mode** (today §11 "Opening a second group"): the existing card and roles become `main` (`cards/main.md`, `main-<role>`), unless the user names another group for the running task; then `main` is created as well, with a `main-planner` and an `idle` card. The "no planner: create one" rule stays.
- **Ownership**: work that fits no group's scope, or spans several, belongs to `main`. A planner that finds such work asks `main-planner` (cross-group question).
- **Talking to planners**: the user's default contact is `main-planner`. Direct work to another group's planner is still allowed (today's rule). Non-planner roles still report only to their own planner.
- **Switching**: as today, on the user's word; or by `main-planner` when a recorded user direction says so (a `Decisions` line on `main`'s card, e.g. "- 2026-12-09 user: finish SEO before art"). `main-planner` runs the same switch checks (§11 "Switching") and tells the user. Other planners never switch on their own.
- **Cross-group questions**: unchanged (planner to planner). If the two planners disagree, or it is about priority, the asking planner hands the active card to `main-planner`, which decides or hands off to `user`. A question already involving `main` goes to `user` when they disagree.
- **Coordination is not main's own task**: when `main-planner` answers or arbitrates, it works on the card handed to it (today's cross-group rule) and may add `Decisions` / `Next action` notes to its own card; it does not move its own card's `Status` or `Relay-To`.
- **Finishing a group's task**: the group's planner verifies; if the user gave the task through `main-planner`, the pipeline ends `... -> <g>-planner -> main-planner -> user` (main gathers and reports); if the user gave it directly to that planner, it ends `... -> <g>-planner -> user`.
- **Project auditor**: `main-auditor` is the default outsider for all groups (whole-project view). Groups may have their own auditor; the user picks per review.

### 3.2 Review routes are configurable (PROTOCOL §4 `Pipeline`, planner role)
- The standard route stays the default: `planner (spec + insider check) -> auditor -> planner -> implementer -> planner -> user`.
- The user may change it per task in the `Pipeline` (as today): who checks the spec (a subagent of any model, the `reviewer` role, or another agent), which auditor, or no auditor. Planner `role.md`: "unless the `Pipeline` or the user says otherwise" on the insider-check and auditor line.
- Which agent plays a role (e.g. auditor Astra or Neon) is the user's choice per review; projects may list their agents in `AGENTS.md` (as this repo does). No new mechanism.

### 3.3 Every role checks and thinks (PROTOCOL §0 and §3 step 5)
Today §3 step 5 only asks "clear, consistent, enough to finish?". Extend it:
- Also judge whether the task makes sense: does it reach its goal; is there logic, a case, or an impact upstream missed?
- Blocking problems: ask before starting (as today). Non-blocking ones: say them in the handoff or result file under "Observations", with a suggestion; do not silently fix or expand scope.
- One line in §0 ("Ask, don't guess"): "Don't only follow the checklist: if something upstream looks wrong or missing, say so."

### 3.4 Findings carry a fix; the review loop converges (auditor, reviewer, planner roles; PROTOCOL §6)
- **Every finding** (auditor and reviewer): problem, evidence, severity, a **concrete fix or direction**, and a **pass condition** ("approve when ..."). A finding without a fix is a question, and is marked as one.
- **Severity decides blocking**: only P1 / P2 (`blocker` / `major`) block; P3 / `minor` are notes the planner may accept or defer.
- **Verdict**: `pass`, `pass with notes`, or `changes required`.
- **Planner's reply**: for each finding, accept, accept with a different fix, or reject, with a reason; then hand back to the same auditor for a re-review.
- **Re-review is narrow**: the auditor checks only its open findings and what changed since its last report. New findings in a re-review only for problems the changes introduced, or a P1. A rejected finding: the auditor accepts the reason or keeps it with a counter-argument.
- **Ending the loop**: the implementer starts only after the auditor's `pass` / `pass with notes`. If the same finding is still disputed after one exchange (the auditor keeps it after the planner's reason), it goes to `user` (today's §6 "same issue comes back a second time").
- The reviewer's "one review pass per handoff" stays; its re-review is a new handoff with the same narrow scope.

## 4. Doc changes
- PROTOCOL: §0 one line (3.3); §3 step 5 (3.3); §6 review loop in short (3.4: fix and pass condition, narrow re-review, dispute to user); §11 `main` (3.1).
- Roles: planner (3.2 default route; 3.4 reply per finding and re-review until pass; in parallel mode `main-planner` duties in one line pointing to §11); auditor and reviewer (3.4); implementer (3.3 observations, one line).
- template/AGENTS.md rule 2: "check the task and say what upstream missed" (short).
- GUIDE: "Parallel tasks" rewritten around `main`; review routes are your choice; how the review loop ends.
- README: "How it works" parallel line mentions `main`; default roles table and pipelines note that routes are configurable.
- INSTALL: Update step 3 note mentions `main-<role>`.
- Root AGENTS.md: project decisions: "`main` coordinates all groups and owns unassigned work"; "findings carry a fix and a pass condition; re-reviews are narrow".
- `examples/jwt-walkthrough/`: consistency check only.

## 5. Verification
1. Consistency grep: `main`, `main-planner`, §11, "pass condition", "re-review", "Observations", and every reviewer/auditor/planner description (roles, PROTOCOL, GUIDE, README, INSTALL, AGENTS, example); no text still says the auditor route is mandatory or that the user talks only to group planners without the direct-contact exception.
2. `wait.sh`: unchanged; one run with a board that has `main`: `wait.sh main-planner` wakes on `main`'s card, `wait.sh planner` exits 64.
3. Walkthrough on handoff-practice (headless Codex per role, as on 2026-12-09):
   - open parallel mode: the running task becomes `main` (card and `main-*` roles), a second group `docs` is created;
   - a group planner finds unassigned work and asks `main-planner`; `main-planner` takes it into `main`;
   - two planners disagree (prompted) and the card goes to `main-planner`, which decides;
   - `main-planner` switches by a recorded user direction, and tells the user;
   - a review round: the auditor gives a fix and pass condition per finding; the planner rejects one with a reason; the re-review checks only open findings and changes; the auditor passes; only then the implementer starts;
   - an implementer notices something upstream missed and reports it as an observation without expanding scope.
4. Single-task projects: §3.3 and §3.4 apply; nothing else changes.

## 6. Risks
- More text in PROTOCOL. Mitigation: short lines; `main` reuses existing group rules.
- An auditor's narrow re-review might miss a new problem elsewhere. Mitigation: changes are still re-checked, and a P1 always counts.
- "Say what upstream missed" could become noise. Mitigation: non-blocking items go to one "Observations" section; scope never grows without the planner.

## 7. Open questions for the user
None.

## 8. Review log
