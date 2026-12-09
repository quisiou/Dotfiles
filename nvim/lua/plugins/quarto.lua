-- nvim/lua/plugins/quarto.lua


return {
    "quarto-dev/quarto-nvim",
    ft = { "quarto" },
    dependencies = {
        "jmbuhr/otter.nvim",
        "nvim-treesitter/nvim-treesitter",
    },
    opts = {
        lspFeatures = { enabled = true, languages = { "python" } },
        codeRunner = { enabled = true, default_method = "molten" },
    },
    config = function(_, opts)
        require("quarto").setup(opts)
        local runner = require("quarto.runner")
        vim.keymap.set("n", "<leader>rc", runner.run_cell, { desc = "Run cell" })
        vim.keymap.set("n", "<leader>ra", runner.run_above, { desc = "Run cell and above" })
        vim.keymap.set("n", "<leader>rA", runner.run_all, { desc = "Run all cells" })
        vim.keymap.set("n", "<leader>rl", runner.run_line, { desc = "Run line" })
    end,
}
