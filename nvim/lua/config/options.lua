local opt = vim.opt

opt.number = true
opt.signcolumn = "yes"
opt.cursorline = true
opt.termguicolors = true
opt.wrap = false
opt.scrolloff = 8
opt.ignorecase = true
opt.smartcase = true
opt.splitright = true
opt.splitbelow = true
opt.clipboard = "unnamedplus"

-- Khoảng trống ứng với dòng bị thêm/xóa ở phía bên kia của diff.
opt.fillchars:append({ diff = "╱" })
