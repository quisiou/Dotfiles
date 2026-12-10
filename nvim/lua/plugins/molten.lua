-- nvim/lua/plugins/molten.lua


return {
    "benlubas/molten-nvim",
    version = "^1.0.0",
    lazy = false, -- the notebook autocmds below call Molten functions at startup
    dependencies = { "3rd/image.nvim" },
    build = ":UpdateRemotePlugins",
    init = function()
        vim.g.molten_image_provider = "image.nvim"
        vim.g.molten_image_location = "float"     -- images only in the popup
        vim.g.molten_virt_text_output = true      -- text stays under the cell
        vim.g.molten_virt_text_max_lines = 20
        vim.g.molten_wrap_output = false
        vim.g.molten_output_win_cover_gutter = false
        vim.g.molten_output_win_max_height = 60   -- room for several scores in the popup
        vim.g.molten_output_win_max_width = 120   -- may not exist in every version, harmless otherwise
        vim.g.molten_output_show_more = true
        vim.g.molten_output_win_border = { "", "━", "", "" }

        local function init_notebook()
            vim.schedule(function()
                local kernels = vim.fn.MoltenAvailableKernels()
                local project = vim.fn.fnamemodify(vim.fn.getcwd(), ":t"):lower()

                if vim.tbl_contains(kernels, project) then
                    vim.cmd(("MoltenInit %s"):format(project))
                    vim.cmd("MoltenImportOutput")
                end
            end)
        end

        vim.api.nvim_create_autocmd("BufAdd", { pattern = "*.ipynb", callback = init_notebook })
        vim.api.nvim_create_autocmd("BufEnter", {
            pattern = "*.ipynb",
            callback = function()
                if vim.v.vim_did_enter ~= 1 then init_notebook() end
            end,
        })

        vim.api.nvim_create_autocmd("BufWritePost", {
            pattern = "*.ipynb",
            callback = function()
                if require("molten.status").initialized() == "Molten" then
                    vim.cmd("MoltenExportOutput!")
                end
            end,
        })
    end,
    keys = {
        { "<leader>ii", ":MoltenInit<CR>", desc = "Molten init" },
        { "<leader>ie", ":MoltenEvaluateOperator<CR>", desc = "Evaluate operator" },
        { "<leader>io", ":noautocmd MoltenEnterOutput<CR>", desc = "Enter output" },
        { "<leader>ih", ":MoltenHideOutput<CR>", desc = "Hide output" },
        { "<leader>iv", ":<C-u>MoltenEvaluateVisual<CR>gv", mode = "v", desc = "Evaluate selection" },
    },
}
