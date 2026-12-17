---
name: babysit-pr
description: Use when the user asks to monitor, watch, or babysit a PR. Watches it through CI and review bots and fixes the real findings.

metadata:
  harnesses: [claude, codex, opencode, cursor, gemini, hermes]
---

# Babysit PR

## Waiting

Never write your own polling or `sleep` loop. Use one watcher per PR:

- **In T3 Code:** handle current checks and comments first, then call
  `watch_pull_request` and end your turn. Call `unwatch_pull_request` before
  handing off, blocking, or asking the user a question.
- **Outside T3 Code:** run `scripts/pr-wait <pr> [--repo owner/name] [--until ready|green|any-change]`
  from this skill's directory (exit 0 = ready or merged, 1 = needs action,
  2 = bad input). If it printed "merged", report that and stop.

If a wake needs no action, end your turn silently. Never post or say "still
waiting". If watching fails on GitHub rate limits, check
`gh api rate_limit --jq .resources.graphql` and use REST endpoints
(`gh api repos/<owner>/<repo>/pulls/<n>` and `.../commits/<sha>/check-runs`)
when GraphQL is low.

## Reading check state

- `gh pr checks` exit 8 means pending, not failed.
- A cancelled run that a newer run of the same workflow replaced is noise.
  Judge the newest run on the latest head.
- `action_required` means a maintainer must approve the workflow run. It is
  not a code failure. Tell the user.
- No checks reported is not green. Check whether the repo requires checks
  (rulesets and branch protection) before calling it ready.
- Disk full, Docker address pools, OOM kills and runner timeouts are
  infrastructure. Rerun once, then report it rather than changing code.
- Read only what failed: `gh run view <run> --log-failed | tail -n 80`.

Never guess a `gh` flag or JSON field. Run `gh <command> --help` first, and
read the valid fields from the "Unknown JSON field" error rather than guessing
again. `gh pr diff --stat` does not exist. For a change summary use
`gh pr view <n> --json files --jq '.files[] | "\(.additions)+ \(.deletions)- \(.path)"'`
or `gh pr diff <n> --name-only`. Ask for the fields you need with
`--json a,b --jq`, never a full dump, and do not reread a PR that has not
changed since you last read it.

## Reviews and CI

- Judge checks on the latest head. Act on every unresolved finding that still
  applies to the latest head, however old it is. Verify every bot finding
  against the code before changing anything, and separate real breaks from CI
  flakes.
- Read `.macroscope/check-run-agents/*.md` if present before replying to
  Macroscope findings.
- CodeRabbit is advisory: fix real bugs it catches, but never wait for it or
  hold a merge on it.
- Dismiss false positives or low-value asks with a written reason and resolve
  the thread. Follow `leaving-pr-comments` for every comment and review reply
  posted on the user's behalf.
- Keep the PR small: prove each fix, keep a permanent test only if it clears
  the repo's testing bar, and prefer deleting or narrowing code. If review
  fixes start growing the PR meaningfully, stop and check with the user.

## Base branch and merge

- Run `git fetch` and check the PR's base branch before calling the PR ready or
  merging (`watch_pull_request` alerts on conflicts, not `BEHIND`). Rebase if
  `BEHIND`, `DIRTY`, or if new base commits touch this PR's files, then wait
  for green again.
- If another PR makes this one obsolete, unwatch, report it, and ask before
  closing unless closure was authorised.
- Merge only if explicitly requested. Otherwise unwatch and report that the PR
  is ready.
