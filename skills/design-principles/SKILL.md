---
name: design-principles
description: Use when the user says "/design-principles", asks to write down, review or apply a project's principles, overrides an agent's design call, or a repo has docs/principles.md and a non-trivial design decision comes up. Keeps a ranked list of project decision rules and evals whether they reproduce the user's calls.
metadata:
  harnesses: [claude, codex, opencode, cursor]
---

# Design principles

Project-specific rules an agent uses to make calls the way the user would. They live in `docs/principles.md`. Global instructions hold general rules; principles hold the trade-offs this project keeps choosing.

## Format

Ranked, 10 max. Higher rank wins on conflict.

```md
## P1. <imperative rule, one sentence>
Status: confirmed | draft
Rejects: <sensible alternative a competent engineer might pick>
Because: <cost avoided in this project>
Trades away: <what we give up>
Evidence: <PR, commit or issue refs only, no outcome text that would leak eval answers>
Enforced by: <lint, type, test or CI check> | judgement
```

- Must reject a reasonable alternative. Cut truisms ("write maintainable code").
- Needs real evidence. No evidence goes under `## Candidates` and is never applied.
- If a check can enforce it, hand it to `correct` and fill in `Enforced by`. Principles cover what nothing can check.
- Only the user confirms, reranks or deletes a `confirmed` principle. Agents apply `confirmed` ones alone and ask on `draft` ones.

## Workflow

- **Bootstrap.** Read `AGENTS.md`, docs, reverts, and commit/review messages ("instead", "don't", "reverted"). Group choices made the same way twice into `draft` entries with evidence. Add `docs/principles.md` and `docs/goals.md` to `AGENTS.md`. Present numbered drafts to the user in one round to confirm, reword, rerank or drop.
- **Apply.** Before a product, interface, data or architecture call, read `docs/principles.md` and `docs/goals.md`. Cite the deciding principle by ID (`P3`). If none decides it and the call is the user's, ask, then log the case in `docs/decisions.md`. Two similar cases become a draft principle.
- **Maintain.** On a user override, amend the principle that made the wrong call and add the override as evidence. Never add a contradicting principle. Drop a principle once its mistake cannot happen.

## Decision eval

Log real calls in `docs/decisions.md` (especially ones an agent missed or the user surprised it on; easy cases test nothing):

```md
## D1. <short title>
Recorded: YYYY-MM-DD
Source: <PR, commit or thread>
Situation: <context at the time, no outcome or principle hints>
Options:
- A: <option>
- B: <option>
Answer: B
Principle: P2
Why: <user's reason, excluded from prompt>
```

Run after adding or editing principles, or when testing a new model:

```bash
python3 ~/.agents/skills/design-principles/scripts/decision-eval.py \
  --cmd 'claude -p --model claude-opus-5-5' --out /path/to/scratch/eval
```

It runs each case from an empty dir with and without `docs/principles.md` + `docs/goals.md` (`--dry-run` to inspect prompts, `--runs 3` for stability). Trust held-out agreement (cases recorded after `principles.md` last changed; 10+ cases before trusting for autonomous work). With-docs matching bare means the principles are generic; failing both means a missing principle. Report the table, failing cases and changes.

## Stop conditions

- Confirming, reranking or deleting a confirmed principle, or contradicting global instructions, waits for the user.
