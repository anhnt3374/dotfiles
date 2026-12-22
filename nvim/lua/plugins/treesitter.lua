local parsers = {
    "c", "cpp", "cmake", "make", "rust", "python", "bash", "lua",
    "javascript", "typescript", "tsx", "vue", "html", "css",
    "json", "yaml", "toml", "xml", "ini", "sql", "dockerfile",
    "markdown", "markdown_inline", "vim", "vimdoc", "diff",
}

return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
        local task = require("nvim-treesitter").install(parsers)
        -- install.sh chờ biên dịch xong rồi mới thoát.
        if vim.env.DOTFILES_INSTALL then
            task:wait(600000)
        end

        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("config_treesitter", { clear = true }),
            callback = function(event)
                -- Filetype chưa có parser thì giữ syntax mặc định của Vim.
                pcall(vim.treesitter.start, event.buf)
            end,
        })
    end,
}
