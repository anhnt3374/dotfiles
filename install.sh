#!/usr/bin/env bash
# Cài dotfiles: tạo symlink từ $HOME vào repo này và tải plugin zsh.
# Chạy lại nhiều lần được. File cũ được chuyển vào ~/.dotfiles-backup/<thời gian>/.
set -euo pipefail

REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
CLAUDE_HOOKS=0

case "${1:-}" in
    "") ;;
    --claude-hooks) CLAUDE_HOOKS=1 ;;
    *) echo "Dùng: ./install.sh [--claude-hooks]"; [[ $1 == -h || $1 == --help ]] && exit 0; exit 1 ;;
esac

backup() { # đường dẫn tương đối với $HOME
    mkdir -p "$BACKUP/$(dirname "$1")"
    mv "$HOME/$1" "$BACKUP/$1"
    echo "  sao lưu  ~/$1 -> $BACKUP/$1"
}

link() { # file trong repo, đường dẫn tương đối với $HOME
    local src="$REPO/$1" dst="$HOME/$2"
    if [[ -L $dst && $(readlink -f "$dst") == "$(readlink -f "$src")" ]]; then
        echo "  đã có    ~/$2"
        return
    fi
    if [[ -e $dst || -L $dst ]]; then backup "$2"; fi
    mkdir -p "$(dirname "$dst")"
    ln -s "$src" "$dst"
    echo "  link     ~/$2"
}

echo "== Symlink"
link nvim                     .config/nvim
link tmux/tmux.conf           .tmux.conf
link tmux/status.zsh          .config/tmux/status.zsh
link tmux/agent-state         .config/tmux/agent-state
link alacritty/alacritty.toml .config/alacritty/alacritty.toml
link zsh/zshrc                .zshrc
link zsh/p10k.zsh             .p10k.zsh

echo "== Plugin zsh"
clone() {
    local dst="$HOME/.local/share/zsh/${1#*/}"
    if [[ -d $dst ]]; then echo "  đã có    $1"; return; fi
    echo "  tải      $1"
    git clone --quiet --depth 1 "https://github.com/$1.git" "$dst"
}
command -v git >/dev/null || { echo "Cần cài git trước."; exit 1; }
clone romkatv/powerlevel10k
clone zsh-users/zsh-autosuggestions
clone zsh-users/zsh-completions
clone zsh-users/zsh-syntax-highlighting

if (( CLAUDE_HOOKS )); then
    echo "== Hook Claude Code"
    command -v jq >/dev/null || { echo "Cần cài jq trước."; exit 1; }
    settings="$HOME/.claude/settings.json"
    mkdir -p "$HOME/.claude"
    [[ -s $settings ]] || echo '{}' > "$settings"
    # Bỏ hook agent-state cũ rồi thêm lại, giữ nguyên mọi cấu hình khác.
    merged=$(jq --slurpfile new "$REPO/claude/hooks.json" '
        .hooks = (reduce ($new[0].hooks | to_entries[]) as $e (.hooks // {};
            .[$e.key] = ([.[$e.key][]? | select(any(.hooks[]?; .command // "" | contains("tmux/agent-state")) | not)] + $e.value)))
    ' "$settings")
    if [[ $merged == "$(jq . "$settings")" ]]; then
        echo "  đã có    ~/.claude/settings.json"
    else
        mkdir -p "$BACKUP/.claude"
        cp -p "$settings" "$BACKUP/.claude/settings.json"
        printf '%s\n' "$merged" > "$settings"
        echo "  cập nhật ~/.claude/settings.json (bản cũ ở $BACKUP/.claude)"
    fi
fi

echo "== Kiểm tra chương trình cần có"
missing=0
need() { command -v "$1" >/dev/null || { echo "  thiếu    $1: $2"; missing=1; }; }
older() { [[ $1 != "$2" && $(printf '%s\n%s\n' "$1" "$2" | sort -V | head -1) == "$1" ]]; }
need zsh         "shell"
need tmux        "bản 3.4 trở lên"
need nvim        "bản 0.12 trở lên"
need alacritty   "terminal"
need tree-sitter "tree-sitter-cli 0.26.1 trở lên, để Neovim biên dịch parser (không cài qua npm)"
need cc          "trình biên dịch C, cho parser của Neovim"
need curl        "Neovim dùng để tải parser"
need fzf         "bản 0.48 trở lên, cho Ctrl-R"
if command -v nvim >/dev/null; then
    v=$(nvim --version | sed -n '1s/^NVIM v//p')
    if older "${v%%-*}" 0.12.0; then echo "  quá cũ   nvim $v (cần 0.12)"; missing=1; fi
fi
if command -v tmux >/dev/null; then
    v=$(tmux -V | sed 's/^tmux //')
    if older "$v" 3.4; then echo "  quá cũ   tmux $v (đã kiểm tra với 3.4)"; missing=1; fi
fi
if command -v fzf >/dev/null; then
    v=$(fzf --version | awk '{print $1}')
    if older "$v" 0.48.0; then echo "  quá cũ   fzf $v (cần 0.48 để có Ctrl-R)"; missing=1; fi
fi
if [[ $(fc-list 2>/dev/null) != *'JetBrainsMono Nerd Font'* ]]; then
    echo "  thiếu    font JetBrainsMono Nerd Font (https://www.nerdfonts.com)"; missing=1
fi
(( missing )) || echo "  đủ cả"

echo
echo "Xong. Mở terminal mới; nếu tmux đang chạy thì gõ: tmux source-file ~/.tmux.conf"
