# Claude package

Claude Code skill links into the canonical `skills/` tree.

The global `AGENTS.md`/`CLAUDE.md` brief and the uni note agents are personal,
so they live in the private `dotfiles-private` repo, whose `link.sh` links them
into `~/.claude/`.

Deploy with:

```bash
stow --no-folding claude
```

This creates:

```text
~/.claude/skills/<skill> -> ~/dotfiles/claude/.claude/skills/<skill>
```

Local Claude runtime state is intentionally not tracked:

```text
~/.claude/.claude.json
~/.claude/settings.json
~/.claude/mcp.json
~/.claude/cache/
~/.claude/history.jsonl
~/.claude/todos/
~/.claude/plugins/
```

Do not commit generated outputs, plugin caches, `mcp.json`, `settings.json`
or credential files. Codex links live in the optional `codex/` package.
