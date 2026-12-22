-- Ctrl-h/j/k/l: chuyển cửa sổ; ở mép Neovim thì sang pane tmux kế bên.
-- Đi cùng các phím C-h/j/k/l trong ~/.tmux.conf.
for key, tmux_dir in pairs({ h = "L", j = "D", k = "U", l = "R" }) do
    vim.keymap.set("n", "<C-" .. key .. ">", function()
        local win = vim.api.nvim_get_current_win()
        vim.cmd.wincmd(key)
        if vim.api.nvim_get_current_win() == win and vim.env.TMUX then
            vim.system({ "tmux", "select-pane", "-t", vim.env.TMUX_PANE, "-" .. tmux_dir })
        end
    end, { desc = "Chuyển cửa sổ / pane: " .. key })
end
