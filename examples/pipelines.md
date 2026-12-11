# Pipeline recipes

Copy a checklist into the task card and adapt it with the user. Roles are default names; agent/model choices are notes, not new roles. A configured review/audit must pass before implementation. Minor notes may be accepted or deferred. Re-review is a new handoff to the same checker, even if its checklist item was already ticked.

## Standard feature
Use for a feature needing an insider check and whole-project audit.

```text
Pipeline:
- [ ] planner: spec + insider check (subagent, or reviewer)
- [ ] auditor: whole-project impact
- [ ] planner: resolve findings and obtain pass
- [ ] implementer: implement
- [ ] planner: verify
- [ ] user: accept
```

## No auditor
Use when the user chooses an insider check only.

```text
Pipeline:
- [ ] planner: spec + insider check
- [ ] implementer: implement
- [ ] planner: verify
- [ ] user: accept
```

## Insider check by another agent
Use when a different agent/model should check the spec as reviewer.

```text
Pipeline:
- [ ] planner: spec
- [ ] reviewer: insider check (agent/model chosen by user)
- [ ] planner: resolve findings and obtain pass
- [ ] auditor: whole-project impact
- [ ] planner: resolve findings and obtain pass
- [ ] implementer: implement
- [ ] planner: verify
- [ ] user: accept
```

## Specific auditor
Use when the user names the agent playing auditor (e.g. Neon).

```text
Pipeline:
- [ ] planner: spec + insider check
- [ ] auditor: whole-project impact (Neon, chosen by user)
- [ ] planner: resolve findings and obtain pass
- [ ] implementer: implement
- [ ] planner: verify
- [ ] user: accept
```

## High-risk change
Use when both the design and resulting code need review.

```text
Pipeline:
- [ ] planner: spec + insider check
- [ ] auditor: whole-project impact
- [ ] planner: resolve findings and obtain pass
- [ ] implementer: implement
- [ ] reviewer: code against spec
- [ ] planner: resolve findings and obtain pass, then verify
- [ ] user: accept
```

## Small fix
Use in single-task mode when the user's instruction provides scope, expected behavior, and verification.

```text
Pipeline:
- [ ] implementer: implement and verify
- [ ] user: accept
```

## Design only
Use when the deliverable is a reviewed design, with no implementation.

```text
Pipeline:
- [ ] planner: spec + insider check
- [ ] auditor: whole-project impact
- [ ] planner: resolve findings and obtain pass
- [ ] user: accept
```

## Group task given through main
Use in parallel mode; replace `<group>` with the board group name. Record `- YYYY-MM-DD user via main-planner: ...` in that group's Decisions. A task given directly to its planner omits the main-planner reporting step.

```text
Pipeline:
- [ ] <group>-planner: spec + insider check
- [ ] <group>-auditor: whole-project impact
- [ ] <group>-planner: resolve findings and obtain pass
- [ ] <group>-implementer: implement
- [ ] <group>-planner: verify
- [ ] main-planner: gather and report
- [ ] user: accept
```
