#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
PACK_DIR="$CONFIG_HOME/git-alias-pack"
ALIAS_FILE="$PACK_DIR/gitconfig.aliases"
HOOK_DIR="$PACK_DIR/hooks"
HOOK_FILE="$HOOK_DIR/pre-push"
GITCONFIG="$HOME/.gitconfig"
TOML="$SCRIPT_DIR/config/aliases.toml"
HOOK_SOURCE="$SCRIPT_DIR/hooks/pre-push"

log() { printf '%s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }

[ -f "$TOML" ] || die "missing alias catalog: $TOML"
[ -f "$HOOK_SOURCE" ] || die "missing hook: $HOOK_SOURCE"

mkdir -p "$PACK_DIR" "$HOOK_DIR"

render_aliases() {
  printf '[alias]\n'
  awk '
    /^[[:space:]]*\[aliases\]/ { inside=1; next }
    /^[[:space:]]*\[/ { inside=0 }
    inside && /^[[:space:]]*[A-Za-z0-9_-]+[[:space:]]*=/ {
      line=$0
      sub(/#.*/, "", line)
      eq=index(line, "=")
      name=substr(line, 1, eq-1)
      value=substr(line, eq+1)
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", name)
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", value)
      if (value ~ /^\".*\"$/) {
        value=substr(value, 2, length(value)-2)
      }
      printf "  %s = %s\\n", name, value
    }
  ' "$TOML"
}
render_aliases > "$ALIAS_FILE.tmp"
mv "$ALIAS_FILE.tmp" "$ALIAS_FILE"

cp "$HOOK_SOURCE" "$HOOK_FILE"
chmod 0755 "$HOOK_FILE"

touch "$GITCONFIG"
if ! grep -Fq "$ALIAS_FILE" "$GITCONFIG"; then
  {
    printf '\n[include]\n'
    printf '\tpath = %s\n' "$ALIAS_FILE"
  } >> "$GITCONFIG"
fi

log "aliases: $ALIAS_FILE"
log "hook:    $HOOK_FILE"
log "include: $GITCONFIG"
log "Enable per repository with: git config core.hooksPath $HOOK_DIR"
