---
name: empirical-research
description: Use when the user says "/empirical-research", "research this", "should we", "is it worth", "would X be better", proposes a new feature, library, architecture or idea, or a decision rests on an unchecked claim. Tests the idea against project principles and goals with the cheapest experiment that could prove it wrong.
metadata:
  harnesses: [claude, codex, opencode, cursor]
---

# Empirical research

Test a new ask or idea against `docs/principles.md` and `docs/goals.md`, then settle the open question with a measurement instead of reading.

## Workflow

1. **Frame a falsifiable claim.** Rewrite the ask as something that could be false. Name the goal and guardrail from `docs/goals.md` and the principles from `docs/principles.md`. If either file is missing, say so.
2. **Check principles and non-goals first.** Breaking a confirmed principle or non-goal is the default reject. Continue only if testing evidence strong enough to argue for amending it, and say so.
3. **Check prior art.** Search `docs/research/`, git history (reverts?), issues and benchmarks. For outside facts, use dated, versioned primary sources (docs, changelogs, source code, papers). Hunt for the disconfirming case first.
4. **Pick the cheapest disproof and predict.** Write your predicted result before running anything. Prefer in order:
   - read-only real data or logs
   - existing benchmark or test on old vs new build
   - timed throwaway spike in a scratch dir or worktree (evidence only, never merged directly)
   - `decision-eval.py` when the question is how agents should decide

   Reading alone counts only when measurement is impossible; say why.
5. **Run fairly.** Compare old and new on the same machine, same inputs, cold/warm matched, multiple runs, reporting spread. Measure the real metric or label any proxy explicitly.
6. **Record the verdict** in `docs/research/YYYY-MM-DD-<slug>.md` with: `Claim`, `Touches`, `Prediction`, `Method`, `Result` (numbers + spread + raw output path), `Verdict` (`adopt | adopt with changes | reject | inconclusive` + one-line why), and `Follow-ups`. Note where a big miss against your prediction exposed a wrong mental model.
7. **Feed back.** If the result contradicts a principle or goal, propose the amendment to the user (never edit confirmed ones). Log the user's final call in `docs/decisions.md`.

## Stop conditions

- Experiments costing money, touching production or live data, or needing credentials wait for the user.
- Adopting a product change or breaking a confirmed principle is the user's call. Bring the verdict and stop.
