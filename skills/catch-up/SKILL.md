---
name: catch-up
description: Use when the user says "catch up" or "catch me up" on a thread, PR or branch. Decides whether the work is still needed, then either drops and cleans it up or rebases it and explains where it stands.

metadata:
  harnesses: [claude, codex, opencode, cursor]
---

# Catch Up

Get the user back into an old thread with as little reading as possible, or
triage it out of the way.

"Catch up" authorises closing this thread's own PRs and issues, rebasing with
`--force-with-lease`, cleaning up resources this thread started, snoozing, and
settling on Drop or Settle. It does not authorise merging, or closing anyone
else's PR. A comment on a teammate's PR is drafted and posted only after the
user approves the exact text. Follow `leaving-pr-comments` for every GitHub
comment.

## 1. Pick the outcome

Fetch `origin` and check live GitHub and the current default branch:

- Was our PR already merged or closed?
- Does the problem still exist on the default branch, or was it fixed, removed
  or made obsolete by newer architecture?
- Is a teammate further along, with a merged fix or a more complete open PR?
- Is it waiting on a manual user action, or only partly done and better picked
  up later?

Pick one of six outcomes (borderline Drop calls default to **CONTINUE**):

- **DROP:** obsolete or superseded; close own PRs/issues, clean up, settle.
- **SETTLE:** already done or merged; post a short receipt and settle.
- **SETTLE + TODO:** thread can close, but a follow-up belongs in the user's
  canonical task manager (per global instructions). File the todo with the T3
  thread ID and link for resume context, then settle. If the task manager
  dedupes on reference URL, either combine into one todo per thread or use a
  unique reference per todo.
- **SNOOZE:** partly done work to pick up later (do not settle). Snooze with a
  short resume note; default to next Monday at 09:00 unless the user gives a
  time.
- **WAIT:** blocked on a manual user action (e.g. a store upload or approval).
  Leave unsettled and state the one action needed.
- **CONTINUE:** still active; modernise and explain.

## 2A. DROP: close, clean up, settle

1. **Close:** close this thread's open PRs and the obsolete issues we opened,
   each with a one-line reason. When closing in favour of a teammate's open PR,
   leave the shared issue open for their PR to close.
2. **Notify:** when closing in favour of a teammate's open PR, draft a short
   comment for their PR that links ours, says it was closed in favour of
   theirs, and asks them to tell the user directly if theirs won't merge. Show
   the draft and post it once the user approves it.
3. **Clean up:** stop processes and resources this thread started (dev
   servers, watchers, tunnels, previews, temp databases and branches) by their
   recorded handle only: a task ID, a PID whose command line you checked, a
   named database or branch. Never by port, process name or pattern. Leave
   shared data, anything without a handle, and the user's dirty worktree files
   alone, and list them. In T3 Code, call `unwatch_pull_request` on any PR the
   thread watches.
4. **Settle:** when every close succeeded, post a short receipt. In T3 Code,
   make `t3_thread_organize` with `settle` the last tool call. If anything
   failed or a comment is still waiting on approval, report it and leave the
   thread unsettled.

## 2B. CONTINUE: modernise and explain

1. **Modernise:** follow `modernise`. In short:
   - check what changed on the base since the branch diverged for conceptual
     conflicts (changed APIs or invariants, deleted or moved paths). A clean
     rebase does not prove the implementation still fits
   - if the goal holds but the implementation no longer fits, stop before
     pushing and name the smallest credible rewrite in the summary
   - otherwise rebase onto the fresh base (in a disposable worktree if the
     active one has the user's edits), check intent with `git range-diff`, run
     focused checks for the touched area, and push with `--force-with-lease`
     against the pre-rebase head SHA
   - with no PR yet, rebase a clean local branch onto the latest base and leave
     dirty edits alone
2. **Explain:** leave the thread unsettled and write something the user can
   read in 15 seconds. No commit logs or diff play-by-play:
   - **What this is:** one sentence on the problem and why it still matters.
   - **Where it's at:** PR or issue link, what's built, rebase or rework
     status, and live CI and review state.
   - **What's left:** one to three bullets of real blockers or remaining work.
   - **Next step:** one concrete action or decision, recommendation first.
