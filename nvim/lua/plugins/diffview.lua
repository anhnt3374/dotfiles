-- So sánh branch hiện tại với một branch khác, tính từ điểm rẽ nhánh (giống diff của PR).
local function compare_branch()
    local refs = vim.fn.systemlist({
        "git", "for-each-ref", "--sort=-committerdate",
        "--format=%(refname:short)", "refs/heads", "refs/remotes",
    })
    if vim.v.shell_error ~= 0 then
        vim.notify("Không phải git repo", vim.log.levels.WARN)
        return
    end
    vim.ui.select(refs, { prompt = "So sánh HEAD với branch:" }, function(ref)
        if ref then
            vim.cmd.DiffviewOpen(ref .. "...HEAD")
        end
    end)
end

local function show_commit()
    vim.ui.input({ prompt = "Commit: ", default = "HEAD" }, function(rev)
        if rev and rev ~= "" then
            vim.cmd.DiffviewOpen(rev .. "^!")
        end
    end)
end

local close = { "n", "q", "<cmd>DiffviewClose<CR>", { desc = "Đóng diffview" } }

return {
    -- Fork còn được bảo trì; bản gốc sindrets/diffview.nvim dừng từ 06/2024.
    "dlyongemallo/diffview.nvim",
    version = "*",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    cmd = { "DiffviewOpen", "DiffviewFileHistory" },
    keys = {
        { "<leader>gd", "<cmd>DiffviewOpen<CR>", desc = "Git: thay đổi chưa commit" },
        { "<leader>gb", compare_branch, desc = "Git: so sánh với branch" },
        { "<leader>gc", show_commit, desc = "Git: xem một commit" },
        { "<leader>gl", "<cmd>DiffviewFileHistory<CR>", desc = "Git: lịch sử commit của repo" },
        { "<leader>gf", "<cmd>DiffviewFileHistory %<CR>", desc = "Git: lịch sử file hiện tại" },
    },
    opts = {
        enhanced_diff_hl = true,
        keymaps = {
            view = { close },
            file_panel = { close },
            file_history_panel = { close },
        },
    },
}
