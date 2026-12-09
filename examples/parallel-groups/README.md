# Parallel groups: a website

Illustrative files, not an installed project. One agent works at a time. `main` coordinates and owns unassigned work; `art` owns visual assets and CSS; `seo` owns metadata and page copy.

- [steps.md](steps.md): opening, coordination, cross-group disagreement, review/re-review, switching, and acceptance.
- [.handoff/state.md](.handoff/state.md): final board (Active remains art).
- [.handoff/cards/](.handoff/cards/): final cards; main stands ready, art is accepted, SEO awaits its planner.
- [docs/handoff/](docs/handoff/): the question and review, using the installed formats.

The snapshots and command names are examples, not test results. Role folders would be `main-planner`, `art-planner`, `art-implementer`, `art-reviewer`, and `seo-planner`, each with `role.md` and `memory.md`. They use the matching template role instructions; no unprefixed roles remain after opening.

An illustrative project-owned roster in `AGENTS.md` (these are example choices):

```markdown
## Agents
<!-- - <role>[ <name>]: <tool>, <model>, <effort>
     model: a model name, or `default` (the tool's default model); effort: low / medium / high.
     A role with several lines (different names): the user picks one per task.
     Parallel mode: <group>-<role> uses its own line if present, else the <role> line. -->
- planner: Claude Code, opus, high
- implementer: Codex, gpt-6.1-sol, medium
- reviewer: Codex, default, medium
```

`art-implementer` has no own line, so it uses `implementer`: Codex, gpt-6.1-sol, medium. Role folders stay prefixed; only roster lookup falls back. If several named lines match without a user choice, ask.
