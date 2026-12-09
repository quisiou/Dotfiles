-- nvim/lua/plugins/noice.lua


return {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = {
        -- already pulled in by neo-tree; listed so noice doesn't silently
        -- break if neo-tree is ever removed
        "MunifTanjim/nui.nvim",
        -- nvim-notify intentionally omitted: without it noice falls back to
        -- its built-in "mini" view for notifications. Add "rcarriga/nvim-notify"
        -- here if you'd rather have stacked popup notifications.
    },
    opts = {
        lsp = {
            -- Render hover / signature docs with treesitter markdown.
            -- (cmp.entry.get_documentation is left off: you use blink.cmp,
            -- which renders its own docs.)
            override = {
                ["vim.lsp.util.convert_input_to_markdown_lines"] = true,
                ["vim.lsp.util.stylize_markdown"] = true,
            },
        },
        presets = {
            bottom_search = true,         -- classic bottom bar for / and ?
            command_palette = true,       -- cmdline + popupmenu grouped at the top
            long_message_to_split = true, -- long output (e.g. :messages, :!cmd) goes to a split
            lsp_doc_border = true,        -- rounded border on hover / signature help (matches diagnostics float)
        },
    },
    keys = {
        { "<leader>nl", function() require("noice").cmd("last") end,    desc = "Noice: last message" },
        { "<leader>nh", function() require("noice").cmd("history") end, desc = "Noice: message history" },
        { "<leader>nd", function() require("noice").cmd("dismiss") end, desc = "Noice: dismiss all" },
        { "<leader>ne", function() require("noice").cmd("errors") end,  desc = "Noice: errors" },
    },
}
