---
name: sol-loop
description: Use when the user says "sol loop" or asks for a second opinion or review loop on a change. GPT Sol reviews the diff in rounds until both agents agree.

metadata:
  harnesses: [claude, codex, opencode]
---

# sol-loop

Have a second model review your code in a loop before (or after) opening a PR.

Make the smallest possible changes to satisfy the reviewer. Push back on scope
creep. If the PR size starts to grow meaningfully from review changes, stop
immediately.

## Reviewer

Use `gpt-6.1-sol` at reasoning effort high, since Sol defaults to low, unless
the user names another model. If Sol wrote the change, say so before starting:
a model reviewing its own work misses its own blind spots, so suggest Fable
(`claude-fable-5-2`) as the reviewer. Sol bills Codex credits, so keep to the
budget.

- **In T3 Code:** call `orchestrator_capabilities`, then use `delegate_task`
  every round (`role: "review"`, `mode: "async"`) with a new `clientRequestId`
  and save the `taskId`. `childThreadId` is storage, not the next target. Do
  not use `t3_thread_send`, `create_threads`, or `t3_thread_launch` for
  review. If T3 tools are not listed, try one direct capability call.
- **Outside T3 Code:** use a native Sol subagent and keep its ID. In Claude
  Code, use a custom subagent only if it is set up to run Sol.

If no route runs Sol, report the blocker. Do not substitute a model. One
reviewer at a time, and it must not start subagents. Do not edit scoped files
while a review runs. Wait for the notice, do not poll. Timeout, error, or no
reply is not approval.

## Budget

- Up to 3 rounds (up to 5 for security, auth, permissions, data loss, or
  concurrency while a blocker or `should` stays open with evidence, or if the
  user asks).
- Stop early if a round only has nits, or if your edits are only docs,
  comments, formatting, or deleting redundant tests.
- Keep a ledger: id, severity, outcome, usage if returned. Never guess usage.

## 1. Scope

Check `git status --short`. Do not stash, discard, or include unrelated
changes. If they overlap the change paths, stop and ask. Find the base after
`git fetch origin`: `git merge-base HEAD origin/<base-branch>` (for a PR, its
`baseRefName`), or `HEAD` for uncommitted work only. Use one diff command for
every round. Run the relevant checks before sending for review, and do not send
code this change breaks.

## 2. Review brief

Send this brief in round 1. T3 children get no history:

```
Review only. Do not edit, commit, push, comment on PRs, or start subagents.
Repo: <abs path>
Base: <sha> (diff with `git diff <base> [-- <paths>]`, plus untracked files in `git status --short`)
Intent: <1-2 sentences>
Out of scope: <scope>
Checks: <results, noting missing or pre-failing ones>

Read surrounding code. Find real bugs, broken callers, or mismatches with intent.
Skip style unless it hides a bug. Favour the smallest change.
Flag unneeded code, guards, or low-value tests (say whether to delete, trim, or fold).
Do not ask for tests on rare edge cases, UI polish, or nits. Only ask for a test if you name the realistic regression and why existing checks miss it.

Severity: blocker (intent is broken), should (real bug callers will hit), nit (everything else).
Reply format:
VERDICT: APPROVE or CHANGES
S1 [blocker|should|nit] <file>:<line> <issue>. Fix: <suggestion>
```

## 3. Handle findings

Verify each finding and its severity yourself. Rare edge cases, other paths,
or bare "add a test" asks are nits no matter how they are labelled.

- **Agree:** make the smallest fix (prefer deleting or narrowing code over
  adding helpers, caches, or options) and prove it works. Keep a test only
  under the test rules in global guidance.
- **Disagree:** reply with concrete evidence (`file:line`, test, or output).
- **Nit or out of scope:** decline in one line and note it as a follow-up.

Re-run checks and `git diff --shortstat <base>`. If the PR grew meaningfully
from review changes, stop and check with the user before doing more.

## 4. Follow-up rounds

Run another round only if budget remains and a blocker or `should` is still
open, or behaviour code changed after the last review.

Send a fresh review task (or follow up the saved subagent) with the original
brief, the ledger (`fixed:` / `disagree:` / `declined:` with evidence), and the
diff since the last round. Ask the reviewer to check only open findings and
changed code, and mark each old ID as `resolved` or `still open: <reason>`.

## 5. Finish

- **Approved:** no open blockers or `should` items on the current diff.
- **Stuck or out of rounds:** an item stays disputed after two replies, or the
  budget ends. Summarise both sides in 2-3 lines each and let the user decide.
  Hitting the round limit is not approval.

Do not push during the loop. Push after approval only if asked. When pushing to
a PR in a repo with `attribution: on`, add above the model line:

`Reviewed with sol-loop: <N> rounds with <model display name>. Verdict: approved.`

Without the opt-in, leave the PR body alone and put the result in your report.

Summarise: rounds, model used, diff size before/after, what changed, declined
findings, usage if exposed, and whether you pushed.
