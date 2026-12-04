# Dotfiles repository

Personal dotfiles managed with GNU Stow. Each top-level package mirrors `$HOME`. Targets are Arch/CachyOS, Ubuntu, Fedora, macOS and WSL2. Commands and installer behaviour are in `README.md` and `./setup.sh --help`.

`tests/repo-rules.sh` (run in CI) checks bash/zsh alias and function parity, installer `set -e`, skill links into `skills/` and LF endings. `tests/setup.sh` covers the installer backup and rollback.

- edit package sources in this repository, never the deployed files in `$HOME`
- the live checkout at `~/dotfiles` is what `~/.claude/skills` and `~/.agents/skills` resolve to, so work on branches in a separate worktree
- guard platform-specific behaviour and treat WSL2 as its own target
- the repo is public, follow `docs/public-safety.md` before committing
- attribution: on
