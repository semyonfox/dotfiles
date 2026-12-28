---
name: project-goals
description: Use when the user says "/project-goals", asks how a project or subsystem measures success, what to work on next, or whether a change was worth it, or when a repo has docs/goals.md and work is being scoped or reported. Keeps measurable goals per project and subsystem and reports work against them.
metadata:
  harnesses: [claude, codex, opencode, cursor]
---

# Project goals

Measurable success criteria for the project and its subsystems, in `docs/goals.md`. Principles (`design-principles`) say how to choose; goals say what the choice is for.

## Format

Five project goals max.

```md
# Goals
Aim: <who it's for and what changes for them, one sentence>

## G1. <user-visible outcome, not an activity>
Metric: <what is counted>
Measure: `<read-only command>` | manual: <who judges what, cadence>
Now: <value> (<YYYY-MM-DD>)
Target: <value> by <YYYY-MM-DD>
Guardrail: <metric that must not regress>

## Subsystems
### <path or name>
Serves: G1
Metric / Measure / Now / Target: <local to the subsystem>

## Non-goals
- <what this project won't optimise for, and why>
```

- Outcomes someone notices ("attendance in under 30 s"), not work ("add caching").
- Prefer a read-only command for `Measure`. If only a person can judge it, mark `manual:` instead of faking a proxy.
- Flag a `Now` value as stale if it predates the last big change to that area.
- Every subsystem must serve a goal. Raise any that serves none.

## Workflow

- **Bootstrap.** Read README, `AGENTS.md`, issues, monitoring, and existing benchmarks. Draft the aim, up to five goals and non-goals, reusing existing commands as `Measure`. Run each measure for `Now` and put the draft to the user in one round.
- **Scope.** Name the goal work moves before starting. If it moves none or hits a non-goal, stop and ask.
- **Choose.** Prefer the approach that moves the target metric without breaking a guardrail. Break ties with `docs/principles.md`.
- **Report.** Rerun `Measure` after changes, update `Now` with today's date, and report before and after. Report unmeasured claims as unmeasured.
- **Maintain.** Agents update `Now`; only the user changes the aim, targets or non-goals. Fix broken or drifting measures before quoting them.

## Stop conditions

- Work that serves no goal or conflicts with a non-goal waits for the user.
- Measures needing credentials, production access or money wait for the user.
