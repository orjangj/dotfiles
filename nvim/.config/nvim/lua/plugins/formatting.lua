return {
    {
        -- Formatters run from the project (node_modules, venv) or PATH; style comes
        -- from the project's own config files. Languages without a formatter here
        -- fall back to the LSP server (clangd, ruff).
        "stevearc/conform.nvim",
        event = "BufWritePre",
        cmd = "ConformInfo",
        keys = {
            {
                "<leader>lf",
                function()
                    require("conform").format({ async = true })
                end,
                mode = { "n", "x" },
                desc = "Format Buffer",
            },
        },
        opts = {
            formatters_by_ft = {
                lua = { "stylua" },
                cmake = { "cmake_format" },
                json = { "prettier" },
                yaml = { "prettier" },
                markdown = { "prettier" },
            },
            default_format_opts = {
                lsp_format = "fallback",
            },
        },
    },
    {
        "mfussenegger/nvim-lint",
        event = { "BufReadPost", "BufWritePost", "BufNewFile" },
        config = function()
            local lint = require("lint")

            lint.linters_by_ft = {
                c = { "cppcheck" },
                cpp = { "cppcheck" },
                dockerfile = { "hadolint" },
            }

            vim.list_extend(lint.linters.cppcheck.args, {
                "--check-level=exhaustive",
                "--inconclusive",
                "--suppress=unusedStructMember",
                "--suppress=unknownMacro",
            })
            -- hadolint reads stdin ("-" is the last argument): options go before it
            table.insert(lint.linters.hadolint.args, 1, "--ignore=DL3008")

            vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
                group = vim.api.nvim_create_augroup("nvimLint", { clear = true }),
                callback = function()
                    lint.try_lint()
                end,
            })
            lint.try_lint()
        end,
    },
}
