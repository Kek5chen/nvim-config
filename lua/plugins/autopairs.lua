local pairs = require("nvim-autopairs")
local M = {}

function M.setup()
  pairs.setup({ map_cr = false })
  vim.keymap.set("i", "<CR>", function()
    if vim.fn["coc#pum#visible"]() == 1 then
      return vim.fn["coc#pum#confirm"]()
    end
    return pairs.autopairs_cr()
  end, { expr = true, replace_keycodes = false, desc = "Confirm completion or insert newline" })
end

return M
