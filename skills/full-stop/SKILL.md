---
name: full-stop
description: Use when the user says "full stop". Does the full-send work but stops with the PR ready for the user to merge.

metadata:
  harnesses: [claude, codex, opencode]
---

# Full Stop

Do the same work as `full-send`, but stop with the PR ready for the user to
merge. Never merge it.

## Permissions and guardrails

- An explicit "full stop" authorises full-send's steps 1 to 5 without a
  separate "full send": finish, prove, review with `sol-loop`, file with
  `file-pr`, babysit with `babysit-pr`.
- You may commit, push, rebase, fix conflicts, and `--force-with-lease` on this
  task's branch.
- You may run direct proof and tests without asking first (browser, device,
  app, dev server), overriding ask-first test rules.
- **Never merge**, enable auto-merge, enter a merge queue, push to the default
  branch, bypass branch protection, or delegate merging. Disable existing
  auto-merge and remove the PR from any merge queue before starting and before
  each push. If you cannot prevent automatic merging, report the blocker before
  going on.

## Stop at the gate

Use full-send's merge gate as the readiness check, and recheck proof and review
against the final diff. Confirm on live GitHub that the PR is open, up to date
with the base branch, mergeable, not draft or `WIP:`, auto-merge is off,
required checks are green, and review bots and human requests are resolved.
If someone else merged it, report that instead. Then stop watching and hand
off.

## WIP on pushback

If the PR is open and the user pushes back in any way (disagrees, asks for
changes, or questions the diff), mark it WIP immediately, before investigating
or editing:

1. Convert to draft (`gh pr ready --undo`) and prefix the title with `WIP:`.
2. Confirm auto-merge is off and it is not in a merge queue. If it is already
   merged or closed, stop and report immediately.
3. Keep draft and `WIP:` while iterating or if handing back unresolved. Once
   resolved and pushed, remove `WIP:` and mark it ready (`gh pr ready`) so CI
   and bots run before stopping at the gate.

## Handoff and blockers

In T3 Code, call `unwatch_pull_request` before the handoff or a question.
Report the PR link, head SHA, readiness state (ready, waiting on human
approval, or blocked), proof, review outcome, risks, and explicit confirmation
that the PR is open and unmerged, and whether it is draft or WIP. If blocked,
for the reasons in full-send's "Asking the user", stop watching and ask with
the question tool, recommendation first.
