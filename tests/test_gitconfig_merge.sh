#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

export HOME="$TMP/home"
export XDG_CONFIG_HOME="$TMP/xdg"
mkdir -p "$HOME"
printf '[user]\n\tname = Existing\n' > "$HOME/.gitconfig"

"$ROOT/install.sh" >/dev/null
grep -q '^\[user\]$' "$HOME/.gitconfig" || { printf 'user section lost\n' >&2; exit 1; }
ALIAS_FILE="$XDG_CONFIG_HOME/git-alias-pack/gitconfig.aliases"
count=$(grep -Fc "$ALIAS_FILE" "$HOME/.gitconfig")
[ "$count" = "1" ] || { printf 'include count %s\n' "$count" >&2; exit 1; }
printf 'merge test passed\n'
