-- nvim/lua/plugins/jupytext.lua


return {
    "GCBallesteros/jupytext.nvim",
    lazy = false,
    opts = {
        custom_language_formatting = {
            python = {
                extension = "qmd",
                style = "quarto",
                force_ft = "quarto",
            },
        },
    },
}
