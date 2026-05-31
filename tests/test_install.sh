#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

export HOME="$TMP/home"
export XDG_CONFIG_HOME="$TMP/xdg"
mkdir -p "$HOME"

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
assert_file() { [ -f "$1" ] || fail "missing $1"; }
assert_eq() { [ "$1" = "$2" ] || fail "expected [$2], got [$1]"; }

"$ROOT/install.sh" >/dev/null
ALIAS_FILE="$XDG_CONFIG_HOME/git-alias-pack/gitconfig.aliases"
assert_file "$ALIAS_FILE"
grep -q '^  st = status --short --branch$' "$ALIAS_FILE" || fail "status alias missing"
grep -q '^\[include\]$' "$HOME/.gitconfig" || fail "include section missing"
[ -x "$XDG_CONFIG_HOME/git-alias-pack/hooks/pre-push" ] || fail "hook not executable"

"$ROOT/install.sh" >/dev/null
count=$(grep -Fc "$ALIAS_FILE" "$HOME/.gitconfig")
assert_eq "$count" "1"

REPO="$TMP/work"
REMOTE="$TMP/remote.git"
git init --bare -q "$REMOTE"
git init -q "$REPO"
cd "$REPO"
git symbolic-ref HEAD refs/heads/main
git config user.name Test
git config user.email dev
git remote add origin "$REMOTE"
printf 'one\n' > file.txt
git add file.txt
git commit -qm "initial"
git push -q -u origin main
cp "$XDG_CONFIG_HOME/git-alias-pack/hooks/pre-push" .git/hooks/pre-push
chmod +x .git/hooks/pre-push
git commit --amend -qm "amended"
if git push -q --force origin main 2>/dev/null; then
  fail "force push was not blocked"
fi
ALLOW_FORCE_PUSH=1 git push -q --force origin main
printf 'tests passed\n'
