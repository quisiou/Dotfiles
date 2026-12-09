-- nvim/lua/plugins/image.lua


return {
    "3rd/image.nvim",
    build = false, -- skip luarocks
    opts = {
        backend = "kitty",
        processor = "magick_cli",
        max_width = 100,
        max_height = 30,
        max_height_window_percentage = math.huge,
        max_width_window_percentage = math.huge,
        window_overlap_clear_enabled = true,
        window_overlap_clear_ft_ignore = { "cmp_menu", "cmp_docs", "" },
    },
}
