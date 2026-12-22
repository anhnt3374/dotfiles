# dotfiles

Config terminal cho Linux: **Neovim, tmux, Alacritty, zsh**, dùng chung một bảng màu tối theo phong cách Claude.

## Cài đặt

```sh
git clone <url-repo> ~/dotfiles
cd ~/dotfiles
./install.sh                  # hoặc: ./install.sh --claude-hooks
```

`install.sh` làm ba việc:

1. Tạo symlink từ `$HOME` vào repo. File cũ được chuyển vào `~/.dotfiles-backup/<thời gian>/`, không bị xóa.
2. Tải plugin zsh vào `~/.local/share/zsh/`.
3. Liệt kê chương trình còn thiếu hoặc quá cũ. Script không tự cài các chương trình này.

Thêm `--claude-hooks` nếu dùng Claude Code và muốn tab tmux hiện trạng thái của nó. Lệnh này thêm hook vào `~/.claude/settings.json` và giữ nguyên các cấu hình khác. Cần có `jq`.

Script chạy lại nhiều lần được. Repo phải nằm yên sau khi cài; nếu chuyển chỗ thì chạy lại `install.sh`.

Sau khi cài:

- Đặt zsh làm shell mặc định: `chsh -s "$(command -v zsh)"`, rồi đăng nhập lại.
- Mở `nvim` lần đầu và chờ plugin, parser tải xong.

### Cần có sẵn

| Chương trình | Ghi chú |
|---|---|
| git, curl, trình biên dịch C | tải plugin, biên dịch parser |
| zsh | đã kiểm tra với 5.9 |
| tmux | đã kiểm tra với 3.4 |
| Neovim ≥ 0.12 | bản trong kho của distro thường cũ hơn |
| tree-sitter-cli ≥ 0.26.1 | không cài qua npm |
| Alacritty | đã kiểm tra với 0.17 |
| [JetBrainsMono Nerd Font](https://www.nerdfonts.com) | thiếu thì icon bị vỡ |
| fzf ≥ 0.48 | cho `Ctrl-R`; bản cũ hơn thì `Ctrl-R` là tìm kiếm thường của zsh |
| `wl-clipboard` hoặc `xclip` | tùy chọn, để Neovim chép ra clipboard khi ở ngoài tmux |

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
cd ~/dotfiles
git diff                      # xem đã đổi gì
git commit -am "..."          # lưu lại
git pull && ./install.sh      # lấy bản mới trên máy khác
```

`nvim/lazy-lock.json` ghi phiên bản plugin Neovim. Lần cài đầu có thể đổi dòng `lazy.nvim` trong file này; bỏ thay đổi đó bằng `git checkout nvim/lazy-lock.json`.

## Gỡ

Xóa các symlink rồi chép file cũ từ `~/.dotfiles-backup/` về chỗ cũ.
