-- nvim/lua/keymaps.lua


-- Set space as leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

local map = vim.keymap.set

--- Move current line up / down -----------------------------------------------
map("n",    "<leader>k",    ":m .-2<CR>==",         { desc = "Move line up" })
map("n",    "<leader>j",    ":m .+1<CR>==",         { desc = "Move line down" })

-- Visual mode (preserves visual block selection and auto-indents)
map("v",    "<leader>k",    ":m '<-2<CR>gv=gv",     { desc = "Move selection up" })
map("v",    "<leader>j",    ":m '>+1<CR>gv=gv",     { desc = "Move selection down" })

--- Duplicate line / selection -----------------------------------------------
map("n",    "<leader>l",    ":t.<CR>",              { desc = "Duplicate line down" })
map("n",    "<leader>h",    ":t-1<CR>",             { desc = "Duplicate line up" })
map("v",    "<leader>l",    ":t'><CR>gv",           { desc = "Duplicate selection down" })
map("v",    "<leader>h",    ":t'<-1<CR>gv",         { desc = "Duplicate selection up" })

--- Selection & Clipboard -----------------------------------------------------
map("v",    "<leader>y",    '"+y',                  { desc = "Yank to system clipboard" })

--- Indent / un-indent --------------------------------------------------------
map("v",    "<Tab>",        ">gv",                  { desc = "Indent selection" })
map("v",    "<S-Tab>",      "<gv",                  { desc = "Un-indent selection" })

--- Window navigation ---------------------------------------------------------
-- Standard pane navigation
map("n",    "<C-h>",        "<C-w>h",               { desc = "Focus left window" })
map("n",    "<C-j>",        "<C-w>j",               { desc = "Focus bottom window" })
map("n",    "<C-k>",        "<C-w>k",               { desc = "Focus top window" })
map("n",    "<C-l>",        "<C-w>l",               { desc = "Focus right window" })
map("t",    "<C-h>",        "<C-\\><C-n><C-w>h",    { desc = "Focus left (terminal)" })

-- Saving and exiting
map({ "i", "n", "v" },  "<C-s>",    "<cmd>w<CR>",   { desc = "Save file" })
map({ "n", "v" },       "<C-q>",    "<cmd>q<CR>",   { desc = "Quit window" })
map({ "n", "v" },       "<C-x>",    "<cmd>x<CR>",   { desc = "Save file and quit window" })

--- Terminal ------------------------------------------------------------------
map("n",    "<leader>t",    "<cmd>split | resize 10 | term<CR>i",            { desc = "Open terminal" })

-- Move "set mark" from m to M, freeing m for multicursor
map({ "n", "v" }, "m", "<Nop>", { desc = "Disabled (multicursor prefix)" })
map("n", "<leader>m", function()
    local char = vim.fn.getcharstr()
    if char:match("%u") then
        vim.notify("Uppercase (global) marks are disabled, use a lowercase letter", vim.log.levels.WARN)
        return
    end
    vim.cmd("normal! m" .. char)
end, { desc = "Set mark (lowercase only)" })

vim.keymap.set({ "n", "v" }, "gm", function()
    local char = vim.fn.getcharstr()
    vim.cmd("normal! `" .. char)
end, { desc = "Jump to mark (exact position)" })

-- Clear multicursors and search highlight with Esc
local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
local function has_cursors()
    return #vim.api.nvim_buf_get_extmarks(0, mc_ns, 0, -1, { limit = 1 }) > 0
end

map("n", "<Esc>", function()
    vim.cmd("normal! 2q=") -- follow mode off
    vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
    vim.cmd.nohlsearch()
end, { desc = "Clear cursors / search highlight" })

--- Multicursor (native) -----------------------------------------------------
map("n", "<A-j>", "1Qj1q=", { desc = "Add cursor, move down" })
map("n", "<A-k>", "1Qk1q=", { desc = "Add cursor, move up" })
map("n", "md", function() return has_cursors() and "1Qn1q=" or "*N1Qn1q=" end,
    { expr = true, desc = "Add cursor, go to next match" })
map("n", "mD", "2q=n1q=", { desc = "Skip match" })
map("n", "mA", "zq*1q=",  { desc = "Cursors on all matches" })
map("x", "md", "*N1Qn1q=",  { remap = true, desc = "Add cursor on next match" })
map("x", "mA", "*Nzqgn1q=", { remap = true, desc = "Cursors on all matches" })
map("x", "ms", "Q",         { desc = "Cursor on each selected line" })
map("n", "mf", "q=",        { desc = "Toggle follow mode" })

--- Quickfix list keybinds
vim.api.nvim_create_autocmd("FileType", {
    pattern = "qf",
    callback = function()
        map("n",    "<Esc>",    ":cclose<CR>",      { buffer = true, desc = "Close quickfix" })
        map("n",    "q",        "<cmd>close<CR>",   { buffer = true, desc = "Close quickfix" })
        map("n",    "l",        "<CR><C-w>p",       { buffer = true, desc = "Open entry and return" })
    end,
})

--- Diagnostics --------------------------------------------------------------
map("n",    "gl",   vim.diagnostic.open_float,                          { desc = "Show line diagnostics" })

--- Git tools (floating terminal) --------------------------------------------
local function open_floating_terminal(cmd)
    local width = math.floor(vim.o.columns * 0.9)
    local height = math.floor(vim.o.lines * 0.9)
    local buf = vim.api.nvim_create_buf(false, true)
    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor",
        width = width,
        height = height,
        row = math.floor((vim.o.lines - height) / 2),
        col = math.floor((vim.o.columns - width) / 2),
        style = "minimal",
        border = "rounded",
    })

    vim.fn.jobstart(cmd, {
        term = true,
        on_exit = function()
            if vim.api.nvim_win_is_valid(win) then
                vim.api.nvim_win_close(win, true)
            end
        end,
    })

    vim.cmd("startinsert")
end

map("n", "<leader>gg", function() open_floating_terminal("lazygit") end, { desc = "LazyGit" })

map("n", "<leader>gd", function()
    open_floating_terminal("cd " .. vim.fn.expand("~") .. " && gh-dash")
end, { desc = "Open gh-dash" })

map("n", "<leader>gb", function()
    vim.fn.jobstart({ "gh", "repo", "view", "--json", "owner", "-q", ".owner.login" }, {
        stdout_buffered = true,
        on_stdout = function(_, data)
            local owner = data and data[1]
            if not owner or owner == "" then
                open_floating_terminal("gh board")
                return
            end

            local query = [[
                query($login: String!) {
                    repositoryOwner(login: $login) {
                        ... on ProjectV2Owner {
                            projectsV2(first: 20) {
                                nodes {
                                    number
                                    title
                                    items(first: 1, query: "assignee:@me") {
                                        totalCount
                                    }
                                }
                            }
                        }
                    }
                }
            ]]

            vim.fn.jobstart({
                "gh", "api", "graphql",
                "-f", "query=" .. query,
                "-f", "login=" .. owner,
                "--jq", ".data.repositoryOwner.projectsV2.nodes[]? | select(.items.totalCount > 0) | \"\\(.number)\\t\\(.title)\"",
            }, {
                stdout_buffered = true,
                on_stdout = function(_, lines)
                    lines = vim.tbl_filter(function(l) return l ~= "" end, lines or {})

                    -- keep only lines that actually match "<number>\t<title>" — drop anything malformed
                    local parsed = {}
                    for _, line in ipairs(lines) do
                        local number, title = line:match("^(%d+)\t(.*)$")
                        if number then
                            table.insert(parsed, { number = number, title = title })
                        end
                    end

                    if #parsed == 0 then
                        vim.notify("No projects with items assigned to you under " .. owner, vim.log.levels.WARN)
                        open_floating_terminal("gh board --owner " .. owner)
                    elseif #parsed == 1 then
                        open_floating_terminal("gh board " .. parsed[1].number .. " --owner " .. owner)
                    else
                        local choices, numbers = {}, {}
                        for _, p in ipairs(parsed) do
                            local label = p.number .. " — " .. p.title
                            table.insert(choices, label)
                            numbers[label] = p.number
                        end
                        vim.ui.select(choices, { prompt = "Select a project" }, function(choice)
                            if choice then
                                open_floating_terminal("gh board " .. numbers[choice] .. " --owner " .. owner)
                            end
                        end)
                    end
                end,
                on_stderr = function() end,
            })
        end,
        on_stderr = function() end,
    })
end, { desc = "Open project board with gh-board" })

-- User overrides (optional): lua/user/keymaps.lua
if #vim.api.nvim_get_runtime_file("lua/user/keymaps.lua", false) > 0 then
    require("user.keymaps")
end
