#!/usr/bin/env bash
# Tests for `dotfiles-check --drift` and the stale-link cleanup in install.sh, in a throwaway $HOME.
# Usage: bin/tests/dotfiles-check-drift/run.sh   (exit 0 = all pass). Run by bin/dotfiles-check.
set -uo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/../../.." && pwd -P)"
WORK=$(cd "$(mktemp -d)" && pwd -P); trap 'rm -rf "$WORK"' EXIT
export HOME="$WORK/home" XDG_STATE_HOME="$WORK/home/.local/state"
mkdir -p "$HOME/.tmux/plugins/tpm"   # so install.sh doesn't clone TPM
pass=0 fail=0

ok()  { pass=$((pass + 1)); }
bad() { fail=$((fail + 1)); printf '  FAIL %s\n' "$*"; }
drift() { out=$("$REPO/bin/dotfiles-check" --drift 2>&1); rc=$?; }
install() { (PATH="/usr/bin:/bin" "$REPO/install.sh" --no-packages --skip-checks >"$WORK/install.log" 2>&1) \
  || bad "install.sh failed: $(tail -n3 "$WORK/install.log")"; }

echo "dotfiles-check --drift"
drift
[[ $rc == 1 ]] && ok || bad "empty HOME should drift (rc=$rc)"
grep -q "$HOME/.claude/settings.json is missing" <<<"$out" && ok || bad "should report missing settings.json: $out"

install
drift
[[ $rc == 0 ]] && ok || bad "fresh install should not drift (rc=$rc): $out"
[[ -s "$XDG_STATE_HOME/dotfiles-ai/links.tsv" ]] && ok || bad "install.sh should record its links"

rm "$HOME/.claude/settings.json"; echo '{}' >"$HOME/.claude/settings.json"
drift
[[ $rc == 1 ]] && grep -q "settings.json is a regular file" <<<"$out" && ok || bad "replaced file should drift: $out"

mkdir -p "$HOME/.claude/skills/other-tool-skill"
drift
grep -q "not from this repo: $HOME/.claude/skills/other-tool-skill" <<<"$out" && ok || bad "should list unmanaged skill: $out"

install   # puts settings.json back (the regular file goes to the backup)
gone="$REPO/claude/skills/removed-$$"
ln -s "$gone" "$HOME/.claude/skills/removed"
printf '%s\t%s\n' "$HOME/.claude/skills/removed" "$gone" >>"$XDG_STATE_HOME/dotfiles-ai/links.tsv"
ln -s "$REPO/claude/skills/never-ours-$$" "$HOME/.claude/skills/never-ours"
drift
[[ $rc == 1 ]] && grep -q "skills/removed is a stale link" <<<"$out" && ok || bad "stale link should drift: $out"
grep -q "never-ours is a stale link" <<<"$out" && bad "a link install.sh never made is not stale" || ok

echo "install.sh: stale links"
install
[[ ! -L "$HOME/.claude/skills/removed" ]] && ok || bad "install.sh should remove the stale link"
[[ -L "$HOME/.claude/skills/never-ours" ]] && ok || bad "install.sh must not remove a link it never made"
rm "$HOME/.claude/skills/never-ours"
drift
[[ $rc == 0 ]] && ok || bad "should be clean after reinstall (rc=$rc): $out"

printf '%d passed, %d failed\n' "$pass" "$fail"
((fail == 0))
