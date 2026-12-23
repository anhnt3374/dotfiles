#!/usr/bin/env bash
# Cài mọi thứ để dùng được ngay: chương trình còn thiếu, symlink config, plugin.
# Dùng cho Ubuntu / Pop!_OS / Debian, kể cả trong WSL.
# Chạy lại nhiều lần được. File cũ được chuyển vào ~/.dotfiles-backup/<thời gian>/.
set -euo pipefail

REPO=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
CLAUDE_HOOKS=0 CODEX_HOOKS=0 AGY_HOOKS=0
PACKAGES=1

for arg in "$@"; do
    case $arg in
        --claude-hooks) CLAUDE_HOOKS=1 ;;
        --codex-hooks) CODEX_HOOKS=1 ;;
        --agy-hooks) AGY_HOOKS=1 ;;
        --link-only) PACKAGES=0 ;;
        *)
            echo "Dùng: ./install.sh [--link-only] [--claude-hooks] [--codex-hooks] [--agy-hooks]"
            echo "  --link-only     chỉ tạo symlink và tải plugin zsh, không cài chương trình"
            echo "  --claude-hooks  thêm hook báo trạng thái Claude Code lên tab tmux"
            echo "  --codex-hooks   như trên, cho Codex (sau đó gõ /hooks trong Codex để duyệt)"
            echo "  --agy-hooks     như trên, cho Antigravity CLI (agy)"
            [[ $arg == -h || $arg == --help ]] && exit 0
            exit 1 ;;
    esac
done

export PATH="$HOME/.local/bin:$PATH"
WSL=0
if grep -qi microsoft /proc/sys/kernel/osrelease; then WSL=1; fi

have() { command -v "$1" >/dev/null; }
older() { [[ $1 != "$2" && $(printf '%s\n%s\n' "$1" "$2" | sort -V | head -1) == "$1" ]]; }
nvim_v() { nvim --version | sed -n '1s/^NVIM v\([0-9.]*\).*/\1/p'; }
fzf_v() { fzf --version | awk '{print $1}'; }
ts_v() { tree-sitter --version 2>/dev/null | awk '{print $2}'; }
has_font() { [[ $(fc-list 2>/dev/null) == *'JetBrainsMono Nerd Font'* ]]; }

# Phiên bản ghim cứng kèm sha256, để máy nào cũng giống nhau.
NVIM=0.12.6 TREE_SITTER=0.27.2 FZF=0.76.0 FONT=3.5.1
case $(uname -m) in
    x86_64)
        nvim_arch=x86_64 nvim_sum=474430d53e6264f6d6dd18db42d6dc9df3a1b56ca9e88a325bbf860e1a811d87
        ts_arch=x64 ts_sum=7ed56d152c52437397b9fcaa43cf341f49933cecc1ca291843f0d347c6e2cb3a
        fzf_arch=amd64 fzf_sum=7eb7b8db41cd3d996979cc816e79221613aa841ab895943b4156fca44177d4a5 ;;
    aarch64)
        nvim_arch=arm64 nvim_sum=8f1f64a0bdb97247034038c3823c6cbad5bdf9ecd5751b85494b71c3ee04c815
        ts_arch=arm64 ts_sum=34fcc5c4fa7bdd2058a2a45a03b6eb9a49b03a93b6d52ec750f99b1516d98d33
        fzf_arch=arm64 fzf_sum=1c392676742a34bbadbfd8d8b5223836016a6da9afdc35e6785e32d57d5e85b4 ;;
    *) nvim_arch= ;;
esac
font_sum=04d5e8f903693f9dd13e16f867e994834e681eb3c72c0d337a770dcda09010cf

fetch() { # đường dẫn trên github.com, sha256, file đích
    curl -fsSL --retry 3 -o "$3" "https://github.com/$1"
    echo "$2  $3" | sha256sum --check --quiet
}

if (( PACKAGES )); then
    echo "== Chương trình"
    pkgs=()
    want() { have "$1" || pkgs+=("$2"); }
    want git git; want curl curl; want zsh zsh; want tmux tmux; want jq jq; want cc build-essential
    [[ -e /etc/ssl/certs/ca-certificates.crt ]] || pkgs+=(ca-certificates)
    if (( ! WSL )); then
        want alacritty alacritty; want fc-list fontconfig; want xz xz-utils
    fi
    sudo=(); (( EUID == 0 )) || sudo=(sudo)
    if (( ${#pkgs[@]} )); then
        have apt-get || { echo "Không có apt. Hãy tự cài: ${pkgs[*]}, rồi chạy lại."; exit 1; }
        echo "  apt      ${pkgs[*]}"
        "${sudo[@]}" apt-get update -qq
        "${sudo[@]}" env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "${pkgs[@]}" >/dev/null
    fi

    [[ -n $nvim_arch ]] || { echo "Chưa hỗ trợ CPU $(uname -m). Tự cài Neovim, tree-sitter, fzf rồi dùng --link-only."; exit 1; }
    tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
    mkdir -p "$HOME/.local/bin" "$HOME/.local/opt"
    if ! have nvim || older "$(nvim_v)" 0.12.0; then
        echo "  tải      Neovim $NVIM"
        fetch "neovim/neovim/releases/download/v$NVIM/nvim-linux-$nvim_arch.tar.gz" "$nvim_sum" "$tmp/nvim.tar.gz"
        tar -xzf "$tmp/nvim.tar.gz" -C "$tmp"
        rm -rf "$HOME/.local/opt/nvim-$NVIM"
        mv "$tmp/nvim-linux-$nvim_arch" "$HOME/.local/opt/nvim-$NVIM"
        ln -sfn "$HOME/.local/opt/nvim-$NVIM/bin/nvim" "$HOME/.local/bin/nvim"
    fi
    if ! have tree-sitter || older "$(ts_v)" 0.26.1; then
        echo "  tải      tree-sitter $TREE_SITTER"
        fetch "tree-sitter/tree-sitter/releases/download/v$TREE_SITTER/tree-sitter-linux-$ts_arch.gz" "$ts_sum" "$tmp/ts.gz"
        gunzip "$tmp/ts.gz"
        install -m 755 "$tmp/ts" "$HOME/.local/bin/tree-sitter"
    fi
    if ! have fzf || older "$(fzf_v)" 0.48.0; then
        echo "  tải      fzf $FZF"
        fetch "junegunn/fzf/releases/download/v$FZF/fzf-$FZF-linux_$fzf_arch.tar.gz" "$fzf_sum" "$tmp/fzf.tar.gz"
        tar -xzf "$tmp/fzf.tar.gz" -C "$tmp" fzf
        install -m 755 "$tmp/fzf" "$HOME/.local/bin/fzf"
    fi
    if (( ! WSL )) && ! has_font; then
        echo "  tải      font JetBrainsMono Nerd Font"
        fetch "ryanoasis/nerd-fonts/releases/download/v$FONT/JetBrainsMono.tar.xz" "$font_sum" "$tmp/font.tar.xz"
        mkdir -p "$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
        tar -xJf "$tmp/font.tar.xz" -C "$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
        fc-cache -f
    fi

    user=$(id -un)
    if [[ $(getent passwd "$user" | cut -d: -f7) != */zsh ]]; then
        echo "  shell    đặt zsh làm shell mặc định"
        "${sudo[@]}" chsh -s "$(command -v zsh)" "$user"
    fi
fi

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
if (( ! WSL )); then link alacritty/alacritty.toml .config/alacritty/alacritty.toml; fi
link zsh/zshrc                .zshrc
link zsh/p10k.zsh             .p10k.zsh

if (( WSL )); then
    # Alacritty chạy bên Windows nên không dùng symlink được: chép config sang,
    # thêm phần mở thẳng vào WSL.
    echo "== Alacritty trên Windows"
    cmd=$(command -v cmd.exe || echo /mnt/c/Windows/System32/cmd.exe)
    appdata=$(cd /mnt/c 2>/dev/null && "$cmd" /c 'echo %APPDATA%' 2>/dev/null </dev/null | tr -d '\r') || appdata=
    if [[ $appdata == ?:\\* ]]; then
        dst="$(wslpath -u "$appdata")/alacritty/alacritty.toml"
        new=$(cat "$REPO/alacritty/alacritty.toml"
              printf '\n# Mở thẳng vào WSL\n[terminal.shell]\nprogram = "wsl.exe"\nargs = ["-d", "%s", "--cd", "~"]\n' "$WSL_DISTRO_NAME")
        if [[ -f $dst && $(<"$dst") == "$new" ]]; then
            echo "  đã có    $dst"
        else
            if [[ -f $dst ]]; then
                mkdir -p "$BACKUP/windows"
                cp "$dst" "$BACKUP/windows/alacritty.toml"
                echo "  sao lưu  $dst -> $BACKUP/windows/alacritty.toml"
            fi
            mkdir -p "$(dirname "$dst")"
            printf '%s\n' "$new" > "$dst"
            echo "  chép     $dst"
        fi
    else
        echo "  không tìm được thư mục AppData, hãy chép tay theo README.md"
    fi
fi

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

if (( PACKAGES )); then
    echo "== Plugin và parser Neovim (lần đầu mất khoảng một phút)"
    # Lấy lazy.nvim đúng bản trong lockfile, để lockfile của repo không bị đổi.
    lazy="$HOME/.local/share/nvim/lazy/lazy.nvim"
    if [[ ! -d $lazy ]]; then
        git clone --quiet --filter=blob:none https://github.com/folke/lazy.nvim.git "$lazy"
        git -C "$lazy" -c advice.detachedHead=false checkout --quiet "$(jq -r '."lazy.nvim".commit' "$REPO/nvim/lazy-lock.json")"
    fi
    mkdir -p "$HOME/.cache"
    if ! DOTFILES_INSTALL=1 nvim --headless +qa >"$HOME/.cache/dotfiles-nvim.log" 2>&1; then
        echo "  lỗi, xem ~/.cache/dotfiles-nvim.log"; exit 1
    fi
    echo "  $(find "$HOME/.local/share/nvim/site/parser" -name '*.so' | wc -l) parser"
fi

# add_hooks <tên> <file đích, tính từ $HOME> <file hook trong repo> <bộ lọc jq>
add_hooks() {
    local dst="$HOME/$2" merged cur='{}'
    echo "== Hook $1"
    command -v jq >/dev/null || { echo "Cần cài jq trước."; exit 1; }
    mkdir -p "$(dirname "$dst")"
    [[ ! -s $dst ]] || cur=$(jq . "$dst")
    merged=$(jq --slurpfile new "$REPO/$3" "$4" <<<"$cur")
    if [[ -s $dst && $merged == "$cur" ]]; then
        echo "  đã có    ~/$2"
        return
    fi
    if [[ -s $dst ]]; then
        mkdir -p "$BACKUP/$(dirname "$2")"
        cp -p "$dst" "$BACKUP/$2"
        echo "  bản cũ ở $BACKUP/$2"
    fi
    printf '%s\n' "$merged" > "$dst"
    echo "  cập nhật ~/$2"
}
# Bỏ hook agent-state cũ rồi thêm lại, giữ nguyên mọi cấu hình khác.
merge_hooks='.hooks = (reduce ($new[0].hooks | to_entries[]) as $e (.hooks // {};
    .[$e.key] = ([.[$e.key][]? | select(any(.hooks[]?; .command // "" | contains("tmux/agent-state")) | not)] + $e.value)))'

if (( CLAUDE_HOOKS )); then add_hooks "Claude Code" .claude/settings.json claude/hooks.json "$merge_hooks"; fi
if (( CODEX_HOOKS )); then
    add_hooks Codex .codex/hooks.json codex/hooks.json "$merge_hooks"
    echo "  mở codex rồi gõ /hooks để duyệt, chưa duyệt thì hook không chạy"
fi
if (( AGY_HOOKS )); then add_hooks "Antigravity CLI" .gemini/config/hooks.json agy/hooks.json '. + $new[0]'; fi

echo "== Kiểm tra"
missing=0
bad() { echo "  $*"; missing=1; }
for c in zsh tmux nvim tree-sitter cc curl fzf; do have "$c" || bad "thiếu    $c"; done
if have nvim && older "$(nvim_v)" 0.12.0; then bad "quá cũ   nvim $(nvim_v), cần 0.12"; fi
if have fzf && older "$(fzf_v)" 0.48.0; then bad "quá cũ   fzf $(fzf_v), cần 0.48 để có Ctrl-R"; fi
if (( ! WSL )); then
    have alacritty || bad "thiếu    alacritty"
    has_font || bad "thiếu    font JetBrainsMono Nerd Font"
fi
(( missing )) || echo "  đủ cả"

echo
echo "Xong. Mở terminal mới rồi gõ: tmux"
if (( WSL )); then echo "Nếu chưa có Alacritty và font bên Windows: xem mục WSL trong README.md."; fi
