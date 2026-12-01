local languages = {
    "bash",
    "c",
    "cmake",
    "cpp",
    "css",
    "diff",
    "dockerfile",
    "groovy",
    "doxygen",
    "html",
    "javascript",
    "json",
    "json5",
    "kconfig",
    "kotlin",
    "lua",
    "make",
    "markdown",
    "markdown_inline",
    "meson",
    "python",
    "query",
    "regex",
    "rst",
    "rust",
    "toml",
    "vim",
    "vimdoc",
    "xml",
    "yaml",
}

vim.filetype.add({ filename = { Jenkinsfile = "groovy" } })

vim.api.nvim_create_autocmd("FileType", {
    pattern = languages,
    callback = function()
        vim.treesitter.start()
    end,
})

return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        build = ":TSUpdate",
        lazy = false, -- the main branch does not support lazy-loading
        config = function()
            require("nvim-treesitter").install(languages)
        end,
    },
}
