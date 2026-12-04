#!/usr/bin/env bash
# repo rules that used to live as prose in AGENTS.md, checked against the tracked tree
set -euo pipefail
repo="${1:-$(cd "$(dirname "$0")/.." && pwd -P)}"
cd "$repo"
failed=0
fail() {
  printf 'FAIL %s\n' "$*" >&2
  failed=1
}

# bash and zsh must define the same aliases and functions
# dps and dpsa come from the oh-my-zsh docker plugin, see home/.zsh_aliases
zsh_provided='dps dpsa'
aliases() { grep -oE '^[[:space:]]*alias [A-Za-z0-9_.-]+' "$1" | awk '{print $2}' | sort -u; }
functions() {
  grep -oE '^[[:space:]]*(function[[:space:]]+)?[A-Za-z_][A-Za-z0-9_-]*[[:space:]]*\(\)' "$1" |
    sed -E 's/^[[:space:]]*(function[[:space:]]+)?//; s/[[:space:]]*\(\)//' | sort -u
}
parity() {
  local kind=$1 bash_file=$2 zsh_file=$3 name
  while read -r name; do
    [[ " $zsh_provided " == *" $name "* ]] || fail "$kind '$name' is in $bash_file but not $zsh_file"
  done < <(comm -23 <("$kind" "$bash_file") <("$kind" "$zsh_file"))
  while read -r name; do
    fail "$kind '$name' is in $zsh_file but not $bash_file"
  done < <(comm -13 <("$kind" "$bash_file") <("$kind" "$zsh_file"))
}
parity aliases home/.bash_aliases home/.zsh_aliases
parity functions home/.bash_functions home/.zsh_functions

# installer entry points run with errexit
for script in setup.sh install.sh install-deps.sh switch-to-zsh.sh; do
  grep -qE '^set -[a-zA-Z]*e' "$script" || fail "$script does not start with set -e or stricter"
done

# every provider skill link resolves into the canonical skills/ tree
for link in claude/.claude/skills/* codex/.agents/skills/* cursor/.cursor/skills/*; do
  [[ -L $link ]] || { fail "$link is not a symlink into skills/"; continue; }
  target=$(readlink -f "$link")
  [[ $target == "$repo/skills/"* && -f $target/SKILL.md ]] || fail "$link does not resolve to a skill in skills/"
done

# claude and codex expose every shared skill
shared=$(find skills -mindepth 2 -maxdepth 2 -name SKILL.md -printf '%h\n' | xargs -n1 basename | sort)
for pkg in claude/.claude/skills codex/.agents/skills; do
  missing=$(comm -23 <(printf '%s\n' "$shared") <(ls "$pkg" | sort))
  [[ -z $missing ]] || fail "$pkg is missing links for: $(echo $missing)"
done

# tracked text uses LF
crlf=$(git ls-files --eol | awk '$1 == "i/crlf" {print $NF}')
[[ -z $crlf ]] || fail "CRLF line endings in: $(echo $crlf)"

exit "$failed"
