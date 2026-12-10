-- nvim/lua/plugins/multicursor.lua


return {
    "jake-stewart/multicursor.nvim",
    branch = "1.0",
    config = function()
        local mc = require("multicursor-nvim")
        mc.setup()

        local set = vim.keymap.set

        -- Add cursor above/below current cursor's column, one line at a time
        set({ "n", "v" }, "<A-k>", function() mc.lineAddCursor(-1) end, { desc = "Add cursor above" })
        set({ "n", "v" }, "<A-j>", function() mc.lineAddCursor(1) end, { desc = "Add cursor below" })

        -- Add/skip cursor by matching word under cursor
        set({ "n", "v" }, "md", function() mc.matchAddCursor(1) end, { desc = "Add cursor on next match" })
        set({ "n", "v" }, "mD", function() mc.matchSkipCursor(1) end, { desc = "Skip to next match" })

        -- Add all matches of word under cursor at once
        set({ "n", "v" }, "mA", function() mc.matchAllAddCursors() end, { desc = "Add cursor on all matches" })

        -- Split visual selection into one cursor per line
        set("v", "ms", mc.splitCursors, { desc = "Split selection into cursors" })

        -- Align cursor columns
        set("v", "ma", mc.alignCursors, { desc = "Align cursors" })

        -- Match new cursors within visual selection by regex
        set("v", "mm", mc.matchCursors, { desc = "Match cursors by regex in selection" })

        -- Clear cursors, falling back to your original Esc behavior
        set("n", "<Esc>", function()
            if not mc.cursorsEnabled() then
                mc.enableCursors()
            elseif mc.hasCursors() then
                mc.clearCursors()
            else
                vim.cmd("nohlsearch")
            end
        end, { desc = "Clear search highlight / multicursor" })

        -- Cursor counter, shown at the end of the main cursor's line:
        --   [3/4] (2/4)
        --   [i/n]  which occurrence of the word/selection the main cursor is on,
        --          out of all n occurrences in the buffer (like the search counter)
        --   (k/n)  how many of those n occurrences already have a cursor
        -- The pattern mirrors what `md` matches: the keyword under the cursor
        -- (whole word), the selected text in visual mode, or the single char.
        local counter_ns = vim.api.nvim_create_namespace("multicursor-counter")

        local function clear_counter()
            for _, buf in ipairs(vim.api.nvim_list_bufs()) do
                if vim.api.nvim_buf_is_loaded(buf) then
                    vim.api.nvim_buf_clear_namespace(buf, counter_ns, 0, -1)
                end
            end
        end

        -- Returns a vim regex for what `md` would search for from `cursor`,
        -- or nil when it can't be counted (multi-line selection).
        local function match_regex(cursor)
            if cursor:hasSelection() then
                local lines = cursor:getVisualLines()
                if #lines ~= 1 then return nil end
                return "\\C\\V" .. vim.fn.escape(lines[1], "\\")
            end
            local c = cursor:col()
            local char = string.sub(cursor:getLine(), c, c)
            if char == "" then return "\\v^$" end
            local word = cursor:getCursorWord()
            if vim.fn.match(char, "\\v^\\k+$") >= 0 and word:find(char, 1, true) then
                return "\\v<\\C\\V" .. vim.fn.escape(word, "\\") .. "\\v>"
            end
            return "\\C\\V" .. vim.fn.escape(char, "\\")
        end

        -- Start position of a cursor (selection start in visual mode).
        local function start_pos(cursor)
            local pos = cursor:getPos()
            if cursor:hasSelection() then
                local anchor = cursor:getVisualAnchor()
                if anchor and (anchor[1] < pos[1] or (anchor[1] == pos[1] and anchor[2] < pos[2])) then
                    pos = anchor
                end
            end
            return pos
        end

        -- Index (1-based) of the last match starting at or before pos, and
        -- whether pos actually lies inside that match.
        local function locate(matches, pos)
            local idx
            for i, m in ipairs(matches) do
                if m.lnum < pos[1] or (m.lnum == pos[1] and m.byteidx + 1 <= pos[2]) then
                    idx = i
                else
                    break
                end
            end
            if not idx then return nil, false end
            local m = matches[idx]
            local inside = m.lnum == pos[1] and pos[2] <= m.byteidx + math.max(#m.text, 1)
            return idx, inside
        end

        local function update_counter()
            clear_counter()
            if not mc.hasCursors() then return end

            local buf = vim.api.nvim_get_current_buf()
            mc.action(function(ctx)
                local cursors = ctx:getCursors() -- enabled cursors, sorted by position
                local main = ctx:mainCursor()
                local line = main:line() - 1
                if line < 0 or line >= vim.api.nvim_buf_line_count(buf) then return end

                local chunks
                local regex = match_regex(main)
                if regex then
                    local ok, matches = pcall(vim.fn.matchbufline, buf, regex, 1, "$")
                    if ok and #matches > 0 then
                        local main_idx = locate(matches, start_pos(main))
                        local selected = 0
                        for _, cursor in ipairs(cursors) do
                            local _, inside = locate(matches, start_pos(cursor))
                            if inside then selected = selected + 1 end
                        end
                        chunks = {
                            { string.format(" [%s/%d]", main_idx or "?", #matches), "MultiCursorCounter" },
                            { string.format(" (%d/%d) ", selected, #matches), "MultiCursorSelected" },
                        }
                    end
                end
                -- Fallback (multi-line selection, etc.): just the cursor count.
                chunks = chunks or { { string.format(" (%d) ", #cursors), "MultiCursorSelected" } }

                vim.api.nvim_buf_set_extmark(buf, counter_ns, line, 0, {
                    virt_text = chunks,
                    virt_text_pos = "eol",
                    hl_mode = "combine",
                })
            end)
        end

        -- Runs after every multicursor-handled keypress, so it also updates
        -- when you add/skip/delete cursors or move the main cursor.
        mc.onSafeState(update_counter)

        -- Highlights
        vim.api.nvim_set_hl(0, "MultiCursorCounter", { link = "DiagnosticInfo", default = true })
        vim.api.nvim_set_hl(0, "MultiCursorSelected", { link = "DiagnosticWarn", default = true })
        vim.api.nvim_set_hl(0, "MultiCursorCursor", { link = "Cursor" })
        vim.api.nvim_set_hl(0, "MultiCursorVisual", { link = "Visual" })
        vim.api.nvim_set_hl(0, "MultiCursorSign", { link = "SignColumn" })
        vim.api.nvim_set_hl(0, "MultiCursorMatchPreview", { link = "Search" })
        vim.api.nvim_set_hl(0, "MultiCursorDisabledCursor", { link = "Visual" })
        vim.api.nvim_set_hl(0, "MultiCursorDisabledVisual", { link = "Visual" })
        vim.api.nvim_set_hl(0, "MultiCursorDisabledSign", { link = "SignColumn" })
    end,
}
