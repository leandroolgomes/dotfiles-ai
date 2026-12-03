#!/usr/bin/env bash
# The kill switch: one flag file that stops every agent this repo runs. Sourced, not run.
# Checked by the kill-switch PreToolUse hook (every tool call, interactive or claude -p) and at job pickup by
# issue-triage, review-fanout and skill-eval. Turned on and off with bin/kill-switch.
#
# kill_switch_file: the flag's path.
# kill_switch_ok:   exit 0 if agents may run; otherwise print why to stderr and exit 1.
#                   Fails closed: if the flag's state can't be read, agents may not run.

kill_switch_file() { echo "${XDG_STATE_HOME:-${HOME:?}/.local/state}/dotfiles-ai/STOP"; }

kill_switch_ok() {
  local f reason
  f=$(kill_switch_file) || { echo "kill switch: cannot locate the flag (HOME unset); refusing to run" >&2; return 1; }
  if [[ -e "$f" || -L "$f" ]]; then
    reason=$(head -c 300 "$f" 2>/dev/null | tr -s '\n' ' ' | sed 's/ *$//')
    echo "kill switch is on${reason:+: $reason} (turn off with: kill-switch off)" >&2
    return 1
  fi
  # A parent that exists but can't be searched hides the flag; treat that as on.
  if [[ -e "${f%/*}" && ! -x "${f%/*}" ]]; then
    echo "kill switch: cannot read ${f%/*}; refusing to run" >&2
    return 1
  fi
  return 0
}
