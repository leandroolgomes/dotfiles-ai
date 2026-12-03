#!/usr/bin/env bash
# The symlinks install.sh creates, in one place so bin/dotfiles-check can tell what drifted.
# Sourced, not run.
#
# dotfiles_links <repo>: one line per link, <repo-relative source><TAB><absolute target>.
# dotfiles_state_file: where install.sh records the links it made (stale ones are found from it).

dotfiles_state_file() { echo "${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles-ai/links.tsv"; }

dotfiles_links() {
  local repo="$1" f d
  printf '%s\t%s\n' \
    ghostty/config          "$HOME/.config/ghostty/config" \
    tmux/tmux.conf          "$HOME/.config/tmux/tmux.conf" \
    starship/starship.toml  "$HOME/.config/starship.toml" \
    mise-global/config.toml "$HOME/.config/mise/config.toml" \
    nvim                    "$HOME/.config/nvim" \
    atuin/config.toml       "$HOME/.atuin/config.toml" \
    git/gitconfig           "$HOME/.gitconfig" \
    git/ignore              "$HOME/.config/git/ignore" \
    claude/settings.json    "$HOME/.claude/settings.json" \
    claude/CLAUDE.md        "$HOME/.claude/CLAUDE.md" \
    agents/AGENTS.md        "$HOME/.codex/AGENTS.md" \
    claude/hooks            "$HOME/.claude/hooks"
  # Per-entry links: ~/.claude/{agents,skills} also hold agents/skills installed by other tools.
  for f in "$repo"/claude/agents/*.md; do printf '%s\t%s\n' "claude/agents/${f##*/}" "$HOME/.claude/agents/${f##*/}"; done
  for d in "$repo"/claude/skills/*/; do d="${d%/}"; printf '%s\t%s\n' "claude/skills/${d##*/}" "$HOME/.claude/skills/${d##*/}"; done
  printf '%s\t%s\n' \
    vscode/settings.json    "$HOME/Library/Application Support/Code/User/settings.json" \
    ssh/config              "$HOME/.ssh/config" \
    bin/review-fanout       "$HOME/.local/bin/review-fanout" \
    bin/agent-inbox         "$HOME/.local/bin/agent-inbox" \
    bin/dotfiles-check      "$HOME/.local/bin/dotfiles-check" \
    bin/skill-eval          "$HOME/.local/bin/skill-eval" \
    bin/issue-triage        "$HOME/.local/bin/issue-triage" \
    bin/agent-metrics       "$HOME/.local/bin/agent-metrics" \
    bin/kill-switch         "$HOME/.local/bin/kill-switch"
}
