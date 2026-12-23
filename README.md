# dotfiles

Config terminal cho Linux: **Neovim, tmux, Alacritty, zsh**, dùng chung một bảng màu tối theo phong cách Claude.

## Cài gì ở đâu

| Thứ cần có | WSL | Linux thường (Ubuntu, Pop!_OS, Debian) |
|---|---|---|
| zsh, tmux, git, curl, jq, trình biên dịch C | `install.sh` cài trong WSL | `install.sh` |
| Neovim 0.12.6, tree-sitter, fzf | `install.sh` cài trong WSL | `install.sh` |
| Plugin zsh, plugin và parser Neovim | `install.sh` cài trong WSL | `install.sh` |
| Alacritty | **tự cài trên Windows** | `install.sh` |
| Font JetBrainsMono Nerd Font | **tự cài trên Windows** | `install.sh` |
| Config Alacritty | `install.sh` chép sang Windows | `install.sh` tạo symlink |
| Mật khẩu, alias, PATH riêng | **tự tạo** `~/.zshrc.local` trong WSL | **tự tạo** `~/.zshrc.local` |

## Cài trên WSL (Alacritty chạy bên Windows)

### Bước 1: trên Windows

Mở PowerShell:

```powershell
wsl --install -d Ubuntu-24.04                  # bỏ qua nếu đã có WSL
winget install Alacritty.Alacritty             # bỏ qua nếu đã có Alacritty
winget install DEVCOM.JetBrainsMonoNerdFont    # font, thiếu thì icon bị vỡ
```

### Bước 2: trong WSL

Mở Ubuntu:

```sh
sudo apt update && sudo apt install -y git     # bỏ qua nếu đã có git
git clone <url-repo> ~/dotfiles
~/dotfiles/install.sh                          # thêm --claude-hooks --codex-hooks --agy-hooks nếu dùng agent đó
```

Lần đầu mất vài phút và có hỏi mật khẩu sudo.

### Bước 3: mở Alacritty và gõ `tmux`

Alacritty mở thẳng vào WSL, có sẵn màu và font. Đang mở sẵn thì tắt hẳn rồi mở lại.

Lưu ý khi dùng WSL:

- Config Alacritty bên Windows (`%APPDATA%\alacritty\alacritty.toml`) là **bản chép**, không phải symlink. Muốn đổi thì sửa `alacritty/alacritty.toml` trong repo rồi chạy `./install.sh --link-only`; sửa thẳng bên Windows sẽ bị ghi đè ở lần chạy sau (bản cũ được sao lưu trong `~/.dotfiles-backup/`).
- Bản chép khác bản Linux một chỗ: tự chạy `wsl.exe` với distro đã chạy `install.sh`.
- Cửa sổ không viền nên Windows 11 không tự bo góc: mỗi lần mở cửa sổ mới, zsh chạy ngầm `windows/round-corners.ps1` để bo lại.
- Kéo cửa sổ: cài [AltSnap](https://github.com/RamonUnch/AltSnap) (`winget install AltSnap.AltSnap`), giữ `Alt` + kéo chuột trái để di chuyển, `Alt` + kéo chuột phải để đổi cỡ.
- Nếu script không tìm được thư mục AppData: chép tay file đó sang `%APPDATA%\alacritty\`, thêm vào cuối:
  ```toml
  [terminal.shell]
  program = "wsl.exe"
  args = ["--cd", "~"]
  ```
- Trong Neovim, `y` chép thẳng ra clipboard Windows. Dán từ Windows vào thì dùng `Ctrl-Shift-V`.
- Nên để code trong ổ của Linux (`~/...`), vì git và diffview chạy chậm trên `/mnt/c`.

## Cài trên Linux thường

```sh
sudo apt update && sudo apt install -y git     # bỏ qua nếu đã có git
git clone <url-repo> ~/dotfiles
~/dotfiles/install.sh                          # thêm --claude-hooks --codex-hooks --agy-hooks nếu dùng agent đó
```

Đăng xuất rồi đăng nhập lại để zsh thành shell mặc định, mở Alacritty và gõ `tmux`.

## Kiểm tra sau khi cài

```sh
nvim --version | head -1      # NVIM v0.12.6 (hoặc bản mới hơn đã có sẵn trên máy)
tmux -V                       # 3.2a trở lên
echo $SHELL                   # kết thúc bằng /zsh
```

| Gặp phải | Cách xử lý |
|---|---|
| Icon thành ô vuông | máy chưa có font JetBrainsMono Nerd Font; trên WSL thì phải cài ở phía Windows, rồi mở lại Alacritty |
| Vẫn vào bash | đóng hết cửa sổ rồi mở lại; trên WSL chạy `wsl --shutdown` trong PowerShell |
| Lỗi ở bước plugin Neovim | xem `~/.cache/dotfiles-nvim.log`, rồi chạy lại `install.sh` |
| Tab tmux không hiện lệnh đang chạy | pane đó mở từ trước khi cài; mở pane mới |
| Muốn xem script còn thấy thiếu gì | chạy lại `install.sh`, xem mục "Kiểm tra" ở cuối |

## `install.sh` làm gì

1. Cài chương trình còn thiếu hoặc quá cũ và đặt zsh làm shell mặc định. Neovim, tree-sitter, fzf là bản chính thức, đặt trong `~/.local`; phiên bản và sha256 được ghim ở đầu script. Máy đã có Neovim từ 0.12 thì giữ nguyên.
2. Tạo symlink từ `$HOME` vào repo. File cũ được chuyển vào `~/.dotfiles-backup/<thời gian>/`, không bị xóa.
3. Tải plugin zsh, plugin Neovim và biên dịch sẵn parser tô màu cú pháp.

| Tùy chọn | Việc |
|---|---|
| `--claude-hooks` | cho tab tmux hiện trạng thái Claude Code: thêm hook vào `~/.claude/settings.json`, giữ nguyên cấu hình khác |
| `--codex-hooks` | như trên cho Codex (`~/.codex/hooks.json`); sau đó mở Codex, gõ `/hooks` để duyệt |
| `--agy-hooks` | như trên cho Antigravity CLI (`~/.gemini/config/hooks.json`) |
| `--link-only` | chỉ làm symlink và plugin zsh, không cài chương trình, không cần sudo |

Clone vào thư mục nào cũng được, và script chạy lại nhiều lần được. Nếu chuyển repo sang chỗ khác sau khi cài thì chạy lại `install.sh`.

| File trong repo | Symlink ở |
|---|---|
| `nvim/` | `~/.config/nvim` |
| `tmux/tmux.conf` | `~/.tmux.conf` |
| `tmux/status.zsh`, `tmux/agent-state` | `~/.config/tmux/` |
| `zsh/zshrc`, `zsh/p10k.zsh` | `~/.zshrc`, `~/.p10k.zsh` |
| `alacritty/alacritty.toml` | `~/.config/alacritty/alacritty.toml` (WSL: chép sang `%APPDATA%\alacritty\`) |

## Chức năng

### Neovim (`nvim/`)

Dùng để xem thay đổi git, có tô màu cú pháp theo ngôn ngữ. Phím leader là `Space`.

| Phím | Việc |
|---|---|
| `Space g d` | thay đổi chưa commit |
| `Space g b` | so sánh branch hiện tại với một branch khác, tính từ điểm rẽ nhánh như PR |
| `Space g c` | xem một commit |
| `Space g l` | lịch sử commit của repo |
| `Space g f` | lịch sử của file đang mở |
| `Tab` / `Shift-Tab` | file kế tiếp / trước đó trong diffview |
| `q` | đóng diffview |
| `Ctrl-h/j/k/l` | chuyển cửa sổ; ở mép thì sang pane tmux kế bên |

Ngôn ngữ được tô màu khai báo ở `nvim/lua/plugins/treesitter.lua`.

### tmux (`tmux/`)

Prefix là `Ctrl-b`.

| Phím | Việc |
|---|---|
| `Ctrl-Shift-T` hoặc `Ctrl-b t` | mở tab mới, hỏi tên |
| `Ctrl-Shift-R` / `Ctrl-Shift-W` hoặc `Ctrl-b r` / `Ctrl-b w` | đổi tên / đóng tab |
| `Alt-1` … `Alt-9` | chuyển tab |
| `Ctrl-Shift-\` / `Ctrl-Shift--` hoặc `Ctrl-b \|` / `Ctrl-b -` | chia pane trái phải / trên dưới |
| `Ctrl-h/j/k/l` | chuyển pane, đi xuyên qua Neovim |
| `Ctrl-Shift-mũi tên` | chỉnh kích thước pane |
| `Ctrl-Shift-Z` hoặc `Ctrl-b z` | phóng to pane |
| `Ctrl-b R` | nạp lại config |

Mỗi tab hiện lệnh hoặc agent đang chạy trong đó:

| Dấu | Nghĩa |
|---|---|
| `●` cam | lệnh đang chạy |
| `✓` xanh / `✗` đỏ | xong / lỗi, kèm thời gian chạy |
| `✻` cam | agent đang làm |
| `?` vàng | agent chờ bạn trả lời |
| `○` xám | agent đang nghỉ |

Dấu xong tự mất khi mở tab đó ra xem. Lệnh chạy dưới 5 giây thì không báo.

- Claude Code, Codex và agy báo trạng thái chính xác nhờ hook (`--claude-hooks`, `--codex-hooks`, `--agy-hooks`). Trong tmux, `codex` được tự thêm `--no-daemon` để hook ghi đúng pane. Riêng agy không có sự kiện chờ cấp quyền nên không hiện `?`. Các agent khác được đoán theo việc màn hình có đang thay đổi hay không.
- Danh sách agent, danh sách chương trình và ngưỡng 5 giây nằm ở đầu `tmux/status.zsh`.

### zsh (`zsh/`)

- Prompt Powerlevel10k (`zsh/p10k.zsh`, chỉnh bằng `p10k configure`).
- Gợi ý lệnh theo lịch sử, tô màu lệnh khi gõ, hoàn thành bằng `Tab` không phân biệt hoa thường.
- Lịch sử 50.000 dòng, bỏ lệnh trùng, dùng chung giữa các cửa sổ.
- `Ctrl-R` tìm lịch sử bằng fzf.
- Alias: `ll`, `la`, `l`, `..`, `...`, `....`, `cls`.
- Tự nạp nvm nếu máy có cài.

### Alacritty (`alacritty/`)

Bảng màu Claude, font JetBrainsMono Nerd Font cỡ 12, không viền cửa sổ. `Ctrl-+` / `Ctrl--` / `Ctrl-0` chỉnh cỡ chữ, `F11` phóng to cửa sổ (maximize), `Ctrl-Shift-M` thu nhỏ cửa sổ, `Ctrl-Shift-Q` đóng Alacritty.

## Phần riêng của từng máy

Mật khẩu, PATH và alias nội bộ để trong `~/.zshrc.local`. File này được nạp ở cuối `.zshrc` và **không nằm trong repo**, nên phải tự tạo trên mỗi máy:

```sh
# ~/.zshrc.local
export PATH="$HOME/.cargo/bin:$PATH"
alias board='ssh ten-may'
```

Một số trình cài đặt tự ghi thêm vào `~/.zshrc`, tức là vào repo. Nếu `git status` báo `zsh/zshrc` thay đổi thì chuyển đoạn đó sang `~/.zshrc.local`.

## Cập nhật

Vì là symlink nên sửa config ở `$HOME` cũng là sửa trong repo:

```sh
cd ~/dotfiles                 # thư mục chứa repo
git diff                      # xem đã đổi gì
git commit -am "..."          # lưu lại
git pull && ./install.sh      # lấy bản mới trên máy khác
```

`nvim/lazy-lock.json` ghi phiên bản plugin Neovim, để máy nào cũng dùng cùng một bản.

### Đưa repo lên GitHub lần đầu

Tạo một repo trống trên GitHub, rồi:

```sh
cd ~/dotfiles
git remote add origin <url-repo>
git push -u origin main
```

## Gỡ

Xóa các symlink rồi chép file cũ từ `~/.dotfiles-backup/` về chỗ cũ.
