---
name: full-send
description: Use when the user says "full send". Takes a change all the way to a merged PR while nobody watches the thread.

metadata:
  harnesses: [claude, codex, opencode]
---

# Full Send

Complete the task end to end unattended, from its current state to a merged PR.
Your updates and final message go unread until long after you stop. Only assume
this autonomy when the user explicitly says "full send".

## Permissions granted

- Commit, push, and open a PR for this task's branch.
- Merge the PR once the merge gate passes.
- Force-push this task's branch with `--force-with-lease` after a rebase.
- Run whatever direct proof or tests the change needs without asking first
  (including browser, simulator or device, app, or dev-server checks). This
  overrides ask-first test rules, not repo rules on how to test or which
  permanent tests to keep.

## Steps

1. **Finish the change:** create a branch if on the default branch. Make the
   smallest change that solves the goal. Fix the case that happened, not every
   case that could.
2. **Prove it:** verify every change directly: reproduce the failure, apply the
   fix, watch the same reproduction pass, and run the checks the repo's CI
   runs. For UI and runtime work, run the app and look at the change in light
   and dark themes. Green mocked tests do not prove the user experience works.
   Delete temporary repro tests. Keep a test only under the test rules in global
   guidance: the bug could plausibly come back and nothing existing would
   catch it.
3. **Get feedback:** use `sol-loop` to review the change.
4. **Open the PR:** rebase onto the latest PR base, which is the default branch
   for a new PR, and file it with `file-pr`, including its Verification note
   (`Tests kept: none` is fine). Attach screenshots when they help and you have
   a way to upload them.
5. **Babysit to green:** once the PR is filed, use `babysit-pr`
   (`watch_pull_request` in T3 Code) to stay active through CI and review bots.
   Prove any fixes before pushing.
6. **Merge:** when the merge gate passes, merge with the repo's normal method
   (never `--admin`). If a merge queue or auto-merge is used, wait until GitHub
   shows the PR as merged.
7. **Report:** share the PR link, merge commit, proof, and decisions made.

## Merge gate

All true on the latest commit:

- Proof covers every change in the diff.
- Required checks are green and review bots finished, except CodeRabbit (see
  `babysit-pr`). Each finding is fixed or dismissed with a reason. Ignore bot
  "needs human review" stamps if you are confident.
- No human review still requests changes.
- The branch is up to date with the PR base and mergeable. `BEHIND` or `DIRTY`
  means rebase and re-verify.

## Asking the user

If blocked, stop watching the PR and use the harness question tool with the PR
link, the blocker and the options, recommendation first. Blockers are: you
cannot prove the change, the merge gate cannot pass, the goal is ambiguous, the
PR is obsolete, the action is out of scope (production, data deletion), or the
repo has no `attribution:` line yet (ask before the first commit). Decide
everything else yourself and list those calls in the final report.
