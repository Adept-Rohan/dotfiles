#!/usr/bin/env bash
# sessionizer.sh — fuzzy-pick an existing tmux session or any directory zoxide knows.
# Picking a directory creates (or reuses) a session named after it and switches to it.

pick=$( {
  tmux list-sessions -F '󰆍  #{session_name}' 2>/dev/null
  zoxide query -l 2>/dev/null | sed "s|^$HOME|~|; s|^|  |"
} | SHELL=/bin/bash fzf --reverse --no-sort --prompt '  session › ' \
        --color 'bg+:#313244,fg+:#cba6f7,hl:#f38ba8,hl+:#f38ba8,pointer:#cba6f7,prompt:#cba6f7,info:#6c7086,border:#cba6f7' \
        --preview 'p={2..}; p="${p/#\~/$HOME}"; if [ -d "$p" ]; then eza --icons -1 --group-directories-first "$p" 2>/dev/null || ls "$p"; else tmux capture-pane -ep -t "$p"; fi' \
        --preview-window 'right:50%' )
[ -z "$pick" ] && exit 0

target=${pick#*  }
case "$pick" in
  󰆍*) tmux switch-client -t "$target"; exit 0 ;;
esac

dir=${target/#\~/$HOME}
name=$(basename "$dir" | tr '.: ' '___')
tmux has-session -t "=$name" 2>/dev/null || tmux new-session -ds "$name" -c "$dir"
zoxide add "$dir"
tmux switch-client -t "=$name"
