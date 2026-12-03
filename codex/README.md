# Codex package

Optional Codex skill links. The global `AGENTS.md` brief lives in the private `dotfiles-private` repo, whose `link.sh` links it to `~/.codex/AGENTS.md`. Shared personal skills live in the canonical `skills/` tree, with host-authored extras under `home/.agents/skills/`, linked into Codex and Claude discovery directories.

Deploy manually with:

```bash
stow --no-folding codex
```

This creates:

```text
~/.agents/skills/<skill> -> ~/dotfiles/codex/.agents/skills/<skill>
```

This package intentionally does not belong to the default `server`, `pc`,
`laptop`, `nas`, or `minimal` profiles. Stow it only on devices where the same
Codex defaults and custom skills are wanted.

Tracked:

- provider symlinks into the canonical `skills/` source tree plus `~/.agents/skills/`

Not tracked:

- Codex auth, sessions, logs, task state, sqlite databases, memories, generated images, and plugin caches
- `.codex/skills/.system/`

## Migration safety

Codex discovers user skills from `~/.agents/skills`. The old
`~/.codex/skills` tree is not managed by this package.

Run a dry-run before deploying. Stop if `~/.agents`, `~/.agents/skills`, or a
target skill is a real directory or an unmanaged link. Do not use `stow --adopt`
or force Stow. Resolve ownership on that machine first, then migrate only the
confirmed shared skills.

Keep Claude and Codex global config split. This package does not install Claude
Fable routing into Codex globals.
