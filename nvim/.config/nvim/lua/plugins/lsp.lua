return {
    {
        "neovim/nvim-lspconfig",
        version = "*",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = {
            { "mason-org/mason.nvim", version = "*" },
            { "WhoIsSethDaniel/mason-tool-installer.nvim" },
            {
                "folke/lazydev.nvim",
                version = "*",
                ft = "lua",
                opts = {
                    library = { "neotest", "nvim-treesitter", "plenary.nvim" },
                },
            },
            { "folke/trouble.nvim", version = "*" },
            {
                "j-hui/fidget.nvim",
                version = "*",
                opts = {},
            },
        },
    -- stylua: ignore
    keys = {
      { "<leader>la", function() vim.lsp.buf.code_action() end,                   desc = "Code Action" },
      { "<leader>lA", function() vim.lsp.codelens.run() end,                      desc = "CodeLens Action" },
      { "<leader>ld", "<cmd>Telescope diagnostics bufnr=0 previewer=false<cr>",   desc = "Buffer Diagnostics" },
      { "<leader>lD", "<cmd>Telescope diagnostics<cr>",                           desc = "Workspace Diagnostics" },
      { "<leader>lf", function() vim.lsp.buf.format({ async = true }) end,        desc = "Format Buffer" },
      { "<leader>li", "<cmd>checkhealth vim.lsp<cr>",                             desc = "List LSP Clients" },
      { "<leader>lI", "<cmd>Mason<cr>",                                           desc = "LSP Installer" },
      { "<leader>lj", function() vim.diagnostic.jump({ count = 1, float = true }) end, desc = "Next Diagnostic" },
      { "<leader>lk", function() vim.diagnostic.jump({ count = -1, float = true }) end, desc = "Prev Diagnostic" },
      { "<leader>lr", "<cmd>Telescope lsp_references<cr>",                        desc = "References" },
      { "<leader>lR", function() vim.lsp.buf.rename() end,                        desc = "Rename" },
      { "<leader>ls", "<cmd>Telescope lsp_document_symbols<cr>",                  desc = "Document Symbols" },
      { "<leader>lS", "<cmd>Telescope lsp_dynamic_workspace_symbols<cr>",         desc = "Workspace Symbols" },
      { "<leader>lt", "<cmd>Trouble diagnostics toggle<cr>",                      desc = "Trouble Diagnostics" },
    },
        config = function()
            local servers = {
                bashls = {},
                clangd = {
                    cmd = {
                        "clangd",
                        -- FIX: Doesn't seem to work (look into overriding capabilities)
                        --      Seem to be fixed in nvim v0.10.0 though? See https://github.com/neovim/neovim/commit/15641f38cf4b489a7c83e2c3aa6efc4c63009f00
                        -- "--offset-encoding=utf-16",
                        "--background-index",
                        "--clang-tidy",
                        "--completion-style=bundled",
                        "--cross-file-rename",
                        "--header-insertion=iwyu",
                    },
                },
                -- cmake = {},
                -- cpptools = {}, -- TODO: Check it out
                lua_ls = {
                    settings = {
                        Lua = {
                            runtime = {
                                version = "LuaJIT",
                            },
                            diagnostics = {
                                globals = { "vim", "describe", "it" },
                            },
                            telemetry = { enable = false },
                            workspace = {
                                library = { vim.env.VIMRUNTIME },
                                checkThirdParty = false,
                            },
                        },
                    },
                },
                ruff = {},
                pyright = {
                    settings = {
                        python = {
                            analysis = {
                                typeCheckingMode = "strict", -- Change to "strict" for intense typing
                                autoSearchPaths = true,
                                useLibraryCodeForTypes = true,
                                -- This helps autocompleting the parentheses and arguments
                                autoImportCompletions = true,
                            },
                        },
                    },
                },
            }

            -- Append: a project's own tools (venv, direnv) and system binaries win over Mason's
            require("mason").setup({ PATH = "append", ui = { border = "rounded" } })
            -- Mason package names for tools not packaged in Fedora (the workstation
            -- playbook installs the rest: clangd, ruff, tree-sitter-cli, hadolint,
            -- pytest, coverage). Servers are enabled below with vim.lsp.enable.
            require("mason-tool-installer").setup({
                ensure_installed = {
                    "bash-language-server",
                    "lua-language-server",
                    "pyright",
                    "codelldb",
                    "prettier",
                    "stylua",
                    "cmakelang",
                },
            })

            local capabilities = nil
            if pcall(require, "cmp_nvim_lsp") then
                capabilities = require("cmp_nvim_lsp").default_capabilities()
            end

            for server, settings in pairs(servers) do
                -- Merge capabilities with server config
                local server_config = vim.tbl_deep_extend("force", settings, {
                    capabilities = capabilities,
                })
                vim.lsp.config[server] = server_config
                vim.lsp.enable(server)
            end

            -- note: diagnostics are not exclusive to lsp servers
            -- so these can be global keybindings
            vim.keymap.set("n", "gl", "<cmd>lua vim.diagnostic.open_float()<cr>")
            -- [d and ]d are Neovim defaults (0.11+)

            vim.api.nvim_create_autocmd("LspAttach", {
                desc = "LSP actions",
                callback = function(event)
                    local opts = { buffer = event.buf }

                    -- these will be buffer-local keybindings
                    -- because they only work if you have an active language server

                    vim.keymap.set("n", "K", "<cmd>lua vim.lsp.buf.hover({ border = 'rounded' })<cr>", opts)
                    vim.keymap.set("n", "gd", "<cmd>lua vim.lsp.buf.definition()<cr>", opts)
                    vim.keymap.set("n", "gD", "<cmd>lua vim.lsp.buf.declaration()<cr>", opts)
                    vim.keymap.set("n", "gi", "<cmd>lua vim.lsp.buf.implementation()<cr>", opts)
                    vim.keymap.set("n", "go", "<cmd>lua vim.lsp.buf.type_definition()<cr>", opts)
                    vim.keymap.set("n", "gr", "<cmd>lua vim.lsp.buf.references()<cr>", opts)
                    vim.keymap.set("n", "gs", "<cmd>lua vim.lsp.buf.signature_help({ border = 'rounded' })<cr>", opts)
                    vim.keymap.set("n", "<F2>", "<cmd>lua vim.lsp.buf.rename()<cr>", opts)
                    vim.keymap.set({ "n", "x" }, "<F3>", "<cmd>lua vim.lsp.buf.format({async = true})<cr>", opts)
                    vim.keymap.set("n", "<F4>", "<cmd>lua vim.lsp.buf.code_action()<cr>", opts)
                end,
            })

            -- Configure ui/window borders for lsp/diagnostics
            vim.diagnostic.config({
                virtual_text = true,
                float = { border = "rounded" },
                signs = {
                    text = {
                        [vim.diagnostic.severity.ERROR] = "",
                        [vim.diagnostic.severity.WARN] = "",
                        [vim.diagnostic.severity.INFO] = "",
                        [vim.diagnostic.severity.HINT] = "",
                    },
                },
            })

            require("trouble").setup()
        end,
    },
    {
        "nvimtools/none-ls.nvim",
        dependencies = {
            { "nvim-lua/plenary.nvim" },
        },
        event = { "BufReadPre", "BufNewFile" },
        config = function()
            -- null-ls setup
            local null_ls = require("null-ls")
            local formatting = null_ls.builtins.formatting
            local diagnostics = null_ls.builtins.diagnostics
            local code_actions = null_ls.builtins.code_actions

            null_ls.setup({
                debug = false,
                sources = {
                    code_actions.gitsigns,
                    diagnostics.cppcheck.with({
                        extra_args = {
                            "--check-level=exhaustive",
                            "--inconclusive",
                            "--suppress=unusedStructMember",
                            "--suppress=unknownMacro",
                        },
                    }),
                    -- diagnostics.cmake_lint,
                    diagnostics.hadolint.with({ extra_args = { "--ignore", "DL3008" } }),
                    formatting.prettier.with({
                        prefer_local = "node_modules/.bin",
                        filetypes = {
                            "json",
                            "yaml",
                            "markdown",
                            "md",
                            "txt",
                        },
                    }),
                    -- formatting.black.with({ extra_args = { "--fast", "--line-length", "100" } }),
                    -- Style comes from the project config, else ~/.config/stylua/stylua.toml (stylua package)
                    formatting.stylua,
                    -- Style comes from the project config (.cmake-format.yaml), else defaults
                    formatting.cmake_format,
                },
            })
        end,
    },
}
