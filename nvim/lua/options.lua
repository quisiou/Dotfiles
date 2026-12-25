-- nvim/lua/options.lua


local opt = vim.opt

-- Set color theme
vim.cmd.colorscheme("elysian")

-- Don't auto-insert comment leader on new lines
vim.api.nvim_create_autocmd("FileType", {
    pattern = "*",
    callback = function()
        opt.formatoptions:remove({ "r", "o", "t" })
    end,
})

-- Goto definitions
opt.previewpopup = "height:25,width:120,border:rounded"

vim.api.nvim_create_autocmd("LspAttach", {
    callback = function(args)
        vim.keymap.set("n", "gd", function()
            vim.lsp.buf.definition({ on_list = function(list)
                local item = list.items[1]
                if not item then return end
                if item.filename == vim.api.nvim_buf_get_name(0) then
                    -- same file: just jump (Ctrl-O goes back)
                    vim.cmd("normal! m'")
                    vim.api.nvim_win_set_cursor(0, { item.lnum, item.col - 1 })
                else
                    -- other file: open in a floating preview and focus it
                    vim.cmd(("pedit +%d %s"):format(item.lnum, vim.fn.fnameescape(item.filename)))
                    vim.cmd.wincmd("P")
                    local width = math.min(120, vim.o.columns - 4)
                    local height = math.min(25, vim.o.lines - 4)
                    vim.api.nvim_win_set_config(0, {
                        relative = "editor",
                        width = width,
                        height = height,
                        row = math.floor((vim.o.lines - height) / 2) - 1,
                        col = math.floor((vim.o.columns - width) / 2),
                    })
                end
            end })
        end, { buffer = args.buf, desc = "Go to / preview definition" })
    end,
})

-- Line numbers
opt.number          = true
opt.relativenumber  = true
opt.numberwidth     = 5

-- Tabs / indentation
opt.expandtab   = true
opt.tabstop     = 4
opt.softtabstop = 4
opt.shiftwidth  = 4
opt.shiftround  = true
opt.smartindent = true

-- Appearance
opt.termguicolors   = true
opt.cursorline      = true
opt.showmode        = false
opt.signcolumn      = "yes"
opt.updatetime      = 250       -- how long the cursor rests before the inline diagnostic updates

-- Indentation markers
opt.list        = true
opt.listchars   = { leadmultispace = "¦   ", trail = "·" }

-- Folding
opt.foldmethod  = "expr"
opt.foldexpr    = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel   = 99

-- Encoding & file format
opt.fileformat  = "unix"

-- Wrapping
opt.textwidth   = 90
opt.wrap        = true
opt.linebreak   = true
opt.breakindent = true
opt.showbreak   = "↳ "

-- No swap files
opt.swapfile    = false

-- Window management
opt.splitbelow = true

-- Remove trailing whitespace on save
vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = "*",
    callback = function()
        local pos = vim.api.nvim_win_get_cursor(0)
        vim.cmd([[%s/\s\+$//e]])
        vim.api.nvim_win_set_cursor(0, pos)
    end,
})

-- User overrides (optional): lua/user/options.lua
if #vim.api.nvim_get_runtime_file("lua/user/options.lua", false) > 0 then
    require("user.options")
end
