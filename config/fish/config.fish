# ── environment ───────────────────────────────────────────────────
set -g fish_greeting
fish_add_path -g ~/.local/bin ~/.cargo/bin
set -gx EDITOR (command -q nvim; and echo nvim; or echo vim)
set -gx VISUAL $EDITOR
set -gx MANPAGER "sh -c 'col -bx | batcat -l man -p'"
set -gx MANROFFOPT -c

# fzf look (Catppuccin Mocha) + fd as the file source
set -gx FZF_DEFAULT_OPTS "--height 40% --layout reverse --border rounded \
  --color bg+:#313244,bg:-1,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#f38ba8 \
  --color info:#cba6f7,pointer:#f5e0dc,marker:#b4befe,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8,border:#6c7086"
set -gx FZF_DEFAULT_COMMAND 'fdfind --type f --hidden --follow --exclude .git'
set -gx FZF_CTRL_T_COMMAND $FZF_DEFAULT_COMMAND
set -gx FZF_ALT_C_COMMAND 'fdfind --type d --hidden --exclude .git'

if status is-interactive
    # ── tools ─────────────────────────────────────────────────────
    command -q zoxide;   and zoxide init fish | source      # z <dir>, zi = interactive
    command -q starship; and starship init fish | source
    command -q fzf;      and fzf --fish | source            # Ctrl-R history, Ctrl-T files, Alt-C dirs

    # ── abbreviations (expand as you type) ────────────────────────
    abbr -a g    git
    abbr -a gs   git status -sb
    abbr -a ga   git add
    abbr -a gc   git commit -m
    abbr -a gp   git push
    abbr -a gl   git log --oneline --graph --decorate -20
    abbr -a gd   git diff
    abbr -a ..   'cd ..'
    abbr -a ...  'cd ../..'
    abbr -a ta   'tmux attach -t'
    abbr -a tn   'tmux new -s'

    # ── aliases ───────────────────────────────────────────────────
    if command -q eza
        alias ls 'eza --icons --group-directories-first'
        alias ll 'eza -l --icons --git --group-directories-first'
        alias la 'eza -la --icons --git --group-directories-first'
        alias lt 'eza --tree --level 2 --icons'
    end
    command -q batcat; and alias cat 'batcat --paging=never --style=plain'
    command -q fdfind; and alias fd fdfind
    alias reload 'source ~/.config/fish/config.fish'
    alias dots 'cd (dirname (dirname (readlink -f ~/.config/fish/config.fish)))'

    alias ff fastfetch

    # ── auto-start tmux, only inside kitty (not in VS Code, ttys or ssh) ─
    if not set -q TMUX; and set -q KITTY_WINDOW_ID; and not set -q SSH_CONNECTION
        tmux
    end

    # ── welcome art: every new terminal = first pane of a fresh tmux session ─
    # (not on splits or extra tmux windows, and only when the pane is wide enough)
    if set -q TMUX; and command -q fastfetch; and test $COLUMNS -ge 100
        if test (tmux display-message -p '#{session_windows}:#{window_panes}') = "1:1"
            fastfetch
        end
    end
end
