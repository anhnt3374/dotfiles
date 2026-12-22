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

-- WSL: chép ra clipboard Windows qua terminal (OSC 52), không cần cài thêm gì.
-- Dán từ Windows vào thì dùng phím dán của terminal (Ctrl-Shift-V).
if vim.fn.has("wsl") == 1 then
    local osc52 = require("vim.ui.clipboard.osc52")
    local function paste()
        return { vim.fn.getreg("", 1, true), vim.fn.getregtype("") }
    end
    vim.g.clipboard = {
        name = "OSC 52",
        copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
        paste = { ["+"] = paste, ["*"] = paste },
    }
end

-- Khoảng trống ứng với dòng bị thêm/xóa ở phía bên kia của diff.
opt.fillchars:append({ diff = "╱" })
