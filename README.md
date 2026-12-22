# dotfiles

Config terminal cho Linux: **Neovim, tmux, Alacritty, zsh**, dùng chung một bảng màu tối theo phong cách Claude.

## Cài đặt

```sh
git clone <url-repo> ~/dotfiles
cd ~/dotfiles
./install.sh                  # hoặc: ./install.sh --claude-hooks
```

Dùng cho Ubuntu, Pop!_OS, Debian, kể cả trong WSL. Clone vào thư mục nào cũng được. Lần đầu mất vài phút và có hỏi mật khẩu sudo. Xong thì mở terminal mới và gõ `tmux`.

`install.sh` làm các việc sau:

1. Cài chương trình còn thiếu hoặc quá cũ (bảng dưới) và đặt zsh làm shell mặc định.
2. Tạo symlink từ `$HOME` vào repo. File cũ được chuyển vào `~/.dotfiles-backup/<thời gian>/`, không bị xóa.
3. Tải plugin zsh, plugin Neovim và biên dịch sẵn parser tô màu cú pháp.

| Tùy chọn | Việc |
|---|---|
| `--claude-hooks` | cho tab tmux hiện trạng thái Claude Code: thêm hook vào `~/.claude/settings.json`, giữ nguyên cấu hình khác |
| `--link-only` | chỉ làm symlink và plugin zsh, không cài chương trình, không cần sudo |

Script chạy lại nhiều lần được. Nếu chuyển repo sang chỗ khác sau khi cài thì chạy lại `install.sh`.

| Chương trình | Nguồn |
|---|---|
| zsh, tmux, git, curl, jq, trình biên dịch C | `apt` |
| Neovim 0.12.6 | bản chính thức, vào `~/.local/opt`; chỉ tải khi máy chưa có bản ≥ 0.12 |
| tree-sitter 0.27.2, fzf 0.76.0 | bản chính thức, vào `~/.local/bin` |
| Alacritty, font JetBrainsMono Nerd Font | chỉ cài trên Linux thường, WSL thì xem bên dưới |

Các bản tải trực tiếp được ghim phiên bản và kiểm tra sha256 ở đầu `install.sh`.

### WSL

`install.sh` lo toàn bộ phần bên trong WSL. Font và màu nền thuộc về terminal trên Windows nên phải làm tay một lần:

1. Cài font, trong PowerShell: `winget install DEVCOM.JetBrainsMonoNerdFont`
2. Windows Terminal: mở Settings → *Open JSON file*, chép nội dung [`windows/claude-dark.json`](windows/claude-dark.json) vào danh sách `"schemes"`.
3. Settings → profile Ubuntu → *Appearance*: chọn color scheme **Claude Dark**, font **JetBrainsMono Nerd Font**.

Nếu dùng Alacritty trên Windows thì thay bước 2 và 3 bằng cách chép `alacritty/alacritty.toml` vào `%APPDATA%\alacritty\`.

Trong Neovim, `y` chép thẳng ra clipboard Windows. Dán từ Windows vào thì dùng `Ctrl-Shift-V`.

Nên để code trong ổ của Linux (`~/...`), vì git và diffview chạy chậm trên `/mnt/c`.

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
| `Ctrl-b t` | mở tab mới, hỏi tên |
| `Ctrl-b r` / `Ctrl-b w` | đổi tên / đóng tab |
| `Alt-1` … `Alt-9` | chuyển tab |
| `Ctrl-b \|` / `Ctrl-b -` | chia pane trái phải / trên dưới |
| `Ctrl-h/j/k/l` | chuyển pane, đi xuyên qua Neovim |
| `Ctrl-b z` | phóng to pane |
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

- Claude Code báo trạng thái chính xác nhờ hook (`--claude-hooks`). Các agent khác được đoán theo việc màn hình có đang thay đổi hay không.
- Danh sách agent, danh sách chương trình và ngưỡng 5 giây nằm ở đầu `tmux/status.zsh`.

### zsh (`zsh/`)

- Prompt Powerlevel10k (`zsh/p10k.zsh`, chỉnh bằng `p10k configure`).
- Gợi ý lệnh theo lịch sử, tô màu lệnh khi gõ, hoàn thành bằng `Tab` không phân biệt hoa thường.
- Lịch sử 50.000 dòng, bỏ lệnh trùng, dùng chung giữa các cửa sổ.
- `Ctrl-R` tìm lịch sử bằng fzf.
- Alias: `ll`, `la`, `l`, `..`, `...`, `....`, `cls`.
- Tự nạp nvm nếu máy có cài.

### Alacritty (`alacritty/`)

Bảng màu Claude, font JetBrainsMono Nerd Font cỡ 12, không viền cửa sổ. `Ctrl-+` / `Ctrl--` / `Ctrl-0` chỉnh cỡ chữ, `F11` toàn màn hình.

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

## Gỡ

Xóa các symlink rồi chép file cũ từ `~/.dotfiles-backup/` về chỗ cũ.
