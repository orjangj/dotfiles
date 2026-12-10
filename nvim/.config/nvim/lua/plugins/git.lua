-- Pick a worktree of the current repository and make it nvim's working
-- directory. Claude Code puts its worktrees in <repo>/.claude/worktrees/<name>;
-- after switching, :Review shows the changes in that worktree.
local function pick_worktree()
    local result = vim.system({ "git", "worktree", "list", "--porcelain" }, { text = true }):wait()
    if result.code ~= 0 then
        vim.notify("Not in a git repository", vim.log.levels.WARN)
        return
    end

    local worktrees = {}
    for line in result.stdout:gmatch("[^\n]+") do
        local path = line:match("^worktree (.+)$")
        local branch = line:match("^branch refs/heads/(.+)$")
        if path then
            table.insert(worktrees, { path = path, branch = "(detached)" })
        elseif branch then
            worktrees[#worktrees].branch = branch
        end
    end

    local actions = require("telescope.actions")
    require("telescope.pickers")
        .new(require("telescope.themes").get_dropdown(), {
            prompt_title = "Git Worktrees",
            finder = require("telescope.finders").new_table({
                results = worktrees,
                entry_maker = function(worktree)
                    local display = worktree.branch .. "  " .. vim.fn.fnamemodify(worktree.path, ":~")
                    return { value = worktree, display = display, ordinal = display }
                end,
            }),
            sorter = require("telescope.config").values.generic_sorter({}),
            attach_mappings = function(prompt_bufnr)
                actions.select_default:replace(function()
                    local entry = require("telescope.actions.state").get_selected_entry()
                    actions.close(prompt_bufnr)
                    if entry then
                        vim.cmd.cd(vim.fn.fnameescape(entry.value.path))
                        vim.notify("Worktree: " .. entry.value.branch)
                    end
                end)
                return true
            end,
        })
        :find()
end

-- The tmux pane review.nvim pastes comments into: the first pane running
-- `claude` in nvim's tmux window, or else anywhere in its session. Returns nil
-- outside tmux and when no pane runs claude.
local function claude_pane()
    if not vim.env.TMUX_PANE then
        return nil
    end
    -- Without -s tmux lists the panes of the window, with it the session's.
    for _, scope in ipairs({ {}, { "-s" } }) do
        local command = vim.list_extend({ "tmux", "list-panes" }, scope)
        vim.list_extend(command, { "-t", vim.env.TMUX_PANE, "-F", "#{pane_id} #{pane_current_command}" })
        local result = vim.system(command, { text = true }):wait()
        if result.code == 0 then
            for line in result.stdout:gmatch("[^\n]+") do
                local pane = line:match("^(%%%d+) claude$")
                if pane then
                    return pane
                end
            end
        end
    end
    return nil
end

-- Give the review the whole tmux window: zoom nvim's pane while the review is
-- open and restore the layout when it closes. The review lives in its own tab
-- and can close from `q`, the toggle key or its exit menu, so the layout is
-- restored on TabClosed. A pane that was already zoomed is left alone.
local function zoom_for_review()
    local pane = vim.env.TMUX_PANE
    if not pane or not require("review").is_open() then
        return
    end

    local function zoomed()
        local result = vim.system(
            { "tmux", "display-message", "-p", "-t", pane, "#{window_zoomed_flag}" },
            { text = true }
        ):wait()
        return vim.trim(result.stdout or "") == "1"
    end
    local function toggle_zoom()
        vim.system({ "tmux", "resize-pane", "-Z", "-t", pane }):wait()
    end

    if zoomed() then
        return
    end
    toggle_zoom()

    local group = vim.api.nvim_create_augroup("ReviewZoom", { clear = true })
    vim.api.nvim_create_autocmd("TabClosed", {
        group = group,
        callback = function()
            -- Deferred: `:Review commit` closes the tab and reopens it at once.
            vim.schedule(function()
                if require("review").is_open() then
                    return
                end
                vim.api.nvim_del_augroup_by_id(group)
                if zoomed() then
                    toggle_zoom()
                end
            end)
        end,
    })
end

-- Toggle :Review on everything the branch changed since it left the remote
-- default branch, the local equivalent of a PR diff. Uncommitted changes and
-- untracked files are included. On the default branch itself the base stays
-- HEAD, where review.nvim also tells staged from unstaged changes.
local function toggle_review()
    local review = require("review")
    if review.is_open() then
        review.close()
        return
    end

    local function rev(args)
        local result = vim.system(vim.list_extend({ "git" }, args), { text = true }):wait()
        return result.code == 0 and vim.trim(result.stdout) or nil
    end

    local base = rev({ "merge-base", "HEAD", "origin/HEAD" })
    if base and base ~= rev({ "rev-parse", "HEAD" }) then
        vim.cmd("Review commit " .. base)
    end
    review.open()
    zoom_for_review()
end

return {
    -- {{{ Review
    {
        -- Review a diff, comment on lines, and send the comments to the Claude
        -- pane as markdown. Git operations stay in gitsigns and the shell.
        -- Local clone of the fork (orjangj/review.nvim), branch
        -- fix/diff-line-numbers: file line numbers in the diff pane and export
        -- context kept inside the comment's hunk. Back to "vuki656/review.nvim"
        -- once upstream has the fix.
        "vuki656/review.nvim",
        dir = "~/projects/git/review.nvim",
        -- Loaded at startup so the gutter signs of saved quick comments show.
        lazy = false,
        keys = {
            { "<leader>rr", toggle_review, desc = "Toggle review (branch vs origin/HEAD)" },
            { "<leader>gw", pick_worktree, desc = "Switch worktree" },
        },
        opts = {
            -- Sidebar width in percent of the columns (default 33).
            ui = { file_tree_width = 25 },
            -- Quick comments attach to any line of a normal buffer, outside
            -- the review tab. `add` also works on a visual selection.
            quick_comments = {
                keymaps = {
                    add = "<leader>rc",
                    toggle_panel = "<leader>rp",
                    send = "<leader>rs",
                },
            },
        },
        config = function(_, opts)
            require("review").setup(opts)

            -- Look for the Claude pane on every send, so a pane opened or
            -- restarted after nvim is still found. Comments are submitted
            -- right away when Claude is found. Otherwise they are pasted into
            -- the last active pane ("!") and left unsent, since that pane may
            -- be a shell.
            local export = require("review.export.markdown")
            local send_to_tmux = export.send_to_tmux
            export.send_to_tmux = function(...)
                local claude = claude_pane()
                local tmux = require("review.config").get().tmux
                tmux.target = claude or "!"
                tmux.auto_enter = claude ~= nil
                return send_to_tmux(...)
            end
        end,
    },
    -- }}}
    -- {{{ Gitsigns
    {
        "lewis6991/gitsigns.nvim",
        version = "*",
        event = { "BufReadPost", "BufNewFile" },
        init = function()
            local augroup = vim.api.nvim_create_augroup
            local autocmd = vim.api.nvim_create_autocmd

            -- NOTE: Not sure if this can have any side-effects, but it seems to work :D
            -- Go back to original window with <q> after calling gitsigns.diffthis()
            augroup("closeDiffWithQ", { clear = true })
            autocmd("DiffUpdated", {
                group = "closeDiffWithQ",
                callback = function(event)
                    -- Ensure we're actually in a diff (might be redundant, but why not?)
                    if vim.opt.diff:get() then
                        -- make <q> a oneshot keymap that closes the diff view
                        -- and goes back to the original winndow
                        vim.keymap.set("n", "q", function()
                            vim.cmd("wincmd p | q")
                            vim.keymap.del("n", "q", { buffer = event.buf })
                        end, { buffer = event.buf, silent = true })
                    end
                end,
            })
        end,
    -- stylua: ignore
    keys = {
      { "<leader>gb", "<cmd>Telescope git_branches<cr>",                              desc = "Checkout branch" },
      { "<leader>gc", "<cmd>Telescope git_commits<cr>",                               desc = "Checkout commit" },
      { "<leader>gd", function() require('gitsigns').diffthis("HEAD") end,            desc = "Show Diff" },
      { "<leader>gj", function() require('gitsigns').nav_hunk("next") end,            desc = "Next Hunk" },
      { "<leader>gk", function() require('gitsigns').nav_hunk("prev") end,            desc = "Prev Hunk" },
      { "<leader>gl", function() require('gitsigns').blame_line() end,                desc = "Blame Line" },
      { "<leader>gL", function() require('gitsigns').toggle_current_line_blame() end, desc = "Blame Toggle" },
      { "<leader>go", "<cmd>Telescope git_status<cr>",                                desc = "Open changed file" },
      { "<leader>gp", function() require('gitsigns').preview_hunk() end,              desc = "Preview Hunk" },
      { "<leader>gr", function() require('gitsigns').reset_hunk() end,                desc = "Reset Hunk" },
      { "<leader>gR", function() require('gitsigns').reset_buffer() end,              desc = "Reset Buffer" },
      { "<leader>gs", function() require('gitsigns').stage_hunk() end,                desc = "Stage/unstage Hunk" },
      { "<leader>gS", function() require('gitsigns').stage_buffer() end,              desc = "Stage buffer" },
      { "<leader>gU", function() require('gitsigns').reset_buffer_index() end,        desc = "Undo Stage Buffer" },
    },
        opts = {
            signs = {
                add = { text = "│" },
                change = { text = "│" },
                delete = { text = "_" },
                topdelete = { text = "‾" },
                changedelete = { text = "│" },
                untracked = { text = "┆" },
            },
            signcolumn = true, -- Toggle with `:Gitsigns toggle_signs`
            numhl = false, -- Toggle with `:Gitsigns toggle_numhl`
            linehl = false, -- Toggle with `:Gitsigns toggle_linehl`
            word_diff = false, -- Toggle with `:Gitsigns toggle_word_diff`
            watch_gitdir = {
                follow_files = true,
            },
            attach_to_untracked = true,
            current_line_blame = false, -- Toggle with `:Gitsigns toggle_current_line_blame`
            current_line_blame_opts = {
                virt_text = true,
                virt_text_pos = "eol", -- 'eol' | 'overlay' | 'right_align'
                delay = 50,
                ignore_whitespace = false,
            },
            current_line_blame_formatter = "<author>, <author_time:%Y-%m-%d> - <summary>",
            sign_priority = 6,
            update_debounce = 100,
            status_formatter = nil, -- Use default
            max_file_length = 40000,
            preview_config = {
                -- Options passed to nvim_open_win
                border = "single",
                style = "minimal",
                relative = "cursor",
                row = 0,
                col = 1,
            },
        },
    },
    -- }}}
}
