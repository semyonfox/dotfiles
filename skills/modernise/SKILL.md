---
name: modernise
description: Use when asked to rebase an old PR, bring a stale PR up to date, or "modernise" (or "modernize") it. Decides whether the PR should still exist.

metadata:
  harnesses: [claude, codex, opencode, cursor]
---

# Modernise

Modernise the idea, not just the branch. A clean rebase does not prove the PR
still belongs.

## Guardrails

- Use a disposable worktree if the active checkout is dirty or in use. Treat
  existing worktree changes as user-owned.
- Modernising authorises rebasing and updating the PR branch with
  `--force-with-lease` against the pre-rebase head SHA only. Never merge,
  close, retarget, or post unasked PR comments (follow `leaving-pr-comments`
  if asked).

## Check intent and drift

Fetch the latest base and PR head, using the PR's actual base branch rather
than assuming the local branch is current. Record the pre-rebase head SHA, and
read the PR's goal, reviews, and full diff. Inspect commits and merged or open
PRs on the base branch since divergence for conceptual conflicts:

- Was the problem already solved or replaced?
- Did APIs, types, schemas, or ownership boundaries change?
- Was the touched code deleted, moved, or intentionally simplified?
- Would landing this restore old behaviour or create two ways to do the same
  thing?

## Choose a disposition before pushing

- **MODERNISE:** goal and shape still fit. Rebase onto the fetched base,
  resolve conflicts to preserve intent and newer invariants (reassess if a
  conflict reveals an architecture clash), inspect `git range-diff` and the
  final diff, run focused checks, and push with `--force-with-lease`.
- **REWORK:** the goal still holds, but a mechanical rebase keeps the wrong
  design. Explain the smallest rewrite and stop before pushing unless rework
  was asked for.
- **CLOSE:** superseded, obsolete, or not worth the cost. Cite concrete
  evidence and stop. Do not rebase or close without permission.

## Report

Lead with `MODERNISE`, `REWORK`, or `CLOSE` and the reason. Include a clickable
PR link, meaningful base-branch changes or conceptual conflicts, rebase, push
and check results, and the remaining decision or unverified gaps. Separate
observed facts from judgement.
