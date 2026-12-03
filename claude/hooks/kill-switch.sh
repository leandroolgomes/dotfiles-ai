#!/usr/bin/env bash
# PreToolUse(all tools): while the kill switch is on, block every tool call (exit 2 = block, stderr goes to Claude).
# Fail closed: if lib/kill-switch.sh can't be loaded, block too. Turn it on/off with `kill-switch on|off`.
lib="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/../../lib/kill-switch.sh"
# shellcheck source=../../lib/kill-switch.sh
. "$lib" 2>/dev/null || { echo "kill-switch.sh: cannot load $lib; blocking all tools until it is fixed." >&2; exit 2; }
why=$(kill_switch_ok 2>&1) && exit 0
echo "Blocked: $why. Stop working and tell the user; only they can turn it off." >&2
exit 2
