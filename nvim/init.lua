-- nvim/init.lua


if vim.fn.has("nvim-0.13") == 0 then
    error("These dotfiles require Neovim 0.13 or newer")
end

require("options")
require("keymaps")
require("lazy-config")
