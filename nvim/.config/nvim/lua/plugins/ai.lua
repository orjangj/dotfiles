return {
    {
        -- Claude Code IDE integration (the protocol the VS Code extension uses): the
        -- CLI sees the selection and open files, and proposed edits open as diffs.
        -- Loaded at startup so its server is up for a claude running elsewhere
        -- (tmux pane, other terminal): connect from there with /ide.
        "coder/claudecode.nvim",
        lazy = false,
        opts = {
            terminal = {
                provider = "native",
                split_side = "right",
                split_width_percentage = 0.4,
            },
        },
        -- stylua: ignore
        keys = {
            { "<C-,>",      "<cmd>ClaudeCode<cr>",               mode = { "n", "t" }, desc = "Toggle Claude" },
            { "<leader>a",  nil,                                 desc = "AI/Claude Code" },
            { "<leader>ac", "<cmd>ClaudeCode<cr>",               desc = "Toggle Claude" },
            { "<leader>af", "<cmd>ClaudeCodeFocus<cr>",          desc = "Focus Claude" },
            { "<leader>ar", "<cmd>ClaudeCode --resume<cr>",      desc = "Resume Claude" },
            { "<leader>aC", "<cmd>ClaudeCode --continue<cr>",    desc = "Continue Claude" },
            { "<leader>am", "<cmd>ClaudeCodeSelectModel<cr>",    desc = "Select Claude model" },
            { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>",          desc = "Add current buffer" },
            { "<leader>as", "<cmd>ClaudeCodeSend<cr>",           mode = "v", desc = "Send to Claude" },
            { "<leader>as", "<cmd>ClaudeCodeTreeAdd<cr>",        desc = "Add file", ft = { "oil" } },
            { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>",     desc = "Accept diff" },
            { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>",       desc = "Deny diff" },
        },
    },
}
