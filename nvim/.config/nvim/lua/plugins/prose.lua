return {
    {
        -- Browser preview with live reload, Mermaid and KaTeX; pure Lua, no Node
        "brianhuster/live-preview.nvim",
        dependencies = { "nvim-telescope/telescope.nvim" },
        cmd = "LivePreview",
        keys = {
            { "<leader>mp", "<cmd>LivePreview start<cr>", desc = "Markdown preview (browser)" },
            { "<leader>mP", "<cmd>LivePreview close<cr>", desc = "Close markdown preview" },
        },
    },
    {
        "MeanderingProgrammer/render-markdown.nvim",
        version = "*",
        dependencies = {
            "nvim-treesitter/nvim-treesitter",
            "nvim-tree/nvim-web-devicons",
        },
        opts = {
            file_types = { "markdown" },
            heading = {
                sign = false,
            },
            code = {
                border = "thin",
                sign = false,
                highlight_language = "Comment",
            },
        },
        ft = { "markdown" },
    },
}
