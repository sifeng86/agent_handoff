# Steps: main, art, SEO

Each numbered step is committed and pushed before the next role works. `Relay-To` below is on the active card; `Active` changes only at explicit switches. The files beside this walkthrough are final snapshots.

## 1. Open parallel mode
The website task has a single card. The user approves main/art/seo and the board scopes. The running task moves to `cards/main.md` by default; existing roles become `main-<role>` with memory preserved. If no planner existed, create `main-planner` from `_template`. New art/SEO roles use matching role instructions and empty memory. Their cards wait with `Status: handoff` to their planners. The user gave SEO its work directly; its pipeline ends seo-planner → user.

The board starts `Active: main`. Old unprefixed waits stop; restart with group-prefixed names. Had the user named art for the running task instead, it would move to art and main would be created with a standing card. Here, after the user accepts main's initial website task, its card returns to `Task: Coordinate groups`, `Status: handoff`, `Relay-To: user`, `Next action: waiting for the user`; it is never done.

## 2. Give art work through main
The user tells main-planner: "Add a decorative hero through art; reviewer only, no auditor." With the worker stopped and a clean tree/no pending cross-group question, main records `user via main-planner` on art's card and the route ending art-planner → main-planner → user. The user authorizes switching to art. `Active: art`, `Relay-To: art-planner`. Main's card keeps its standing Status/Relay-To.

While art is active, the user gives main-planner the direction "finish SEO before art" and authorizes main to switch accordingly. Main records it on its own card without changing `Active: art`. No agent is concurrently working.

## 3. Cross-group question and arbitration
Art-planner drafts the spec and asks art-implementer for a bounded input check (the user permits this handoff); it does not authorize implementation before review. `Relay-To: art-implementer`. The implementer notices that the asset would embed the heading and hands back to art-planner. Art writes the [question](docs/handoff/2026-12-09-question-hero-heading.md) and hands art's card to seo-planner. `Active` stays art throughout:

```text
art-implementer -> art-planner -> seo-planner -> art-planner -> main-planner
```

SEO answers but disagrees; it records its answer on art's card and a Decisions/Next action note on its frozen SEO card, keeping `Status: handoff` / `Relay-To: seo-planner`. Art asks main to arbitrate. Main chooses decorative background plus live heading within the existing scopes, records the decision on art's active card and art/SEO cards, and adds its own coordination note. Main's Status/Relay-To stay unchanged. If this required a user scope/priority decision, or main were a disagreeing party, it would hand to user instead.

## 4. Main follows the recorded direction
Main now holds art's active card. It finishes arbitration and prepares to hand back to art-planner first; the switch commit includes this handback, so art is not stranded at `Relay-To: main-planner`. With the working tree otherwise clean and no unresolved cross-group handoff, main runs the switch checks and sets `Active: seo`. It uses continue: SEO already names seo-planner, so it keeps that recipient and Next action, and tells the user. Main does no SEO work.

SEO's planner checkpoints its own spec work; the user then stops it and explicitly switches back to art (clean tree, no pending question). `Active: art`, `Relay-To: art-planner`. SEO remains handoff to seo-planner with its next spec step. A switch never resets another group's progress.

## 5. Review, reply, narrow re-review
Art's spec goes to art-reviewer. [The review](docs/handoff/2026-12-09-review-hero.md) records round 1: R1 major, R2 minor, both with evidence, fix and pass condition; verdict changes-requested. `Relay-To: art-planner`.

Art accepts R1 and rejects R2's proposed filename with a reason, writes rev 2, then hands to the same art-reviewer. Round 2 checks only open findings and changed sizing/criteria; it accepts the R2 reason and passes. New findings would be allowed only for introduced problems or a blocker. `Relay-To: art-planner`, then art-implementer. If the same finding received a second consecutive changes-requested after rejection/different fix, or round three still had an open blocker/major, the planner would ask user. No implementation begins before pass.

## 6. Implement, verify, report, accept
Art-implementer implements and runs the spec's checks, reports actual results to art-planner. It notices missing documentation for future image compression: a non-blocking Observation with a suggestion, without expanding scope. Art-planner answers "defer: follow-up after acceptance" at its next handoff and independently verifies.

```text
art-implementer -> art-planner -> main-planner -> user
```

Main gathers and reports on art's active card, setting `Relay-To: user`; its own standing card stays unchanged. The user says `accepted` to main-planner. Main closes art, not main: art becomes done, Relay-To empty, user item ticked. `Active` stays art. These are the final snapshot files. `cancel` or a named inactive group would close the corresponding card without switching; if the intended group were unclear, main would ask.

The user may now remove art's completed card/board line and choose another active group. Main always remains. Accepting/cancelling a future own task of main restores the standing main card, never done.
