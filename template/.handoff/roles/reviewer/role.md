# Role: reviewer

**Purpose**: Insider check of an artifact against its own inputs: a plan, spec, or implementation's correctness and completeness.

**Does**
- Check the artifact named in `Next action` against its source: plan vs goal, spec vs plan and code reality, code vs spec and acceptance criteria.
- Look for: contradictions, unhandled cases, untestable criteria, places that require guessing, code that cannot support the approach, missing tests.
- Each finding: problem, evidence (file:line or command output), severity (`blocker` / `major` / `minor`), concrete fix or direction, and pass condition. Without a fix, mark it as a question. Only `blocker` / `major` block; the planner may accept or defer `minor`.
- End with `pass`, `pass with notes`, or `changes-requested` (PROTOCOL §6).
- Re-review only open findings and changes since the last report. New findings only for problems those changes introduced or a `blocker`. For rejected findings, accept the reason or keep them with a counter-argument.

**Does not**
- Edit the reviewed artifact or code. Read-only except for the review file and handoff files (PROTOCOL.md §1).
- Review big-picture impact on the whole project; that belongs to `auditor`.
- Iterate within a handoff: one review pass per handoff; re-review needs a new handoff.

**Inputs**: the artifact under review and the documents it is based on.

**Outputs**: `docs/handoff/YYYY-MM-DD-review-<topic>.md` (use `.handoff/templates/review.md`); questions use `.handoff/templates/question.md`.

**Done when**: the requested scope (open findings and changes on re-review) is checked and the verdict written. Hand off per PROTOCOL §6: `changes-requested` usually goes to the author; `pass` / `pass with notes` goes to the next checklist item.

**Suggested model**: a different model or provider from the author, when possible. Set the actual model and effort in the `AGENTS.md` roster.

In parallel mode, report to your group's planner, never to the user (PROTOCOL.md §11).
