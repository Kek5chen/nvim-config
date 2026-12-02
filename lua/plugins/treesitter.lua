local treesitter = require("nvim-treesitter")

if type(treesitter.install) == "function" then
  treesitter.setup({
    install_dir = vim.fn.stdpath("data") .. "/site",
  })

  treesitter.install({
    "c", "cpp", "lua", "luadoc", "luau", "vim", "nix", "glsl", "rust", "asm",
    "java", "javadoc", "markdown", "markdown_inline", "typst", "yaml",
  })
else
  vim.schedule(function()
    vim.notify(
      "nvim-treesitter is still on legacy master; run :Lazy update nvim-treesitter to switch to main.",
      vim.log.levels.WARN
    )
  end)
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("TreesitterHighlight", { clear = true }),
  callback = function(event)
    local language = vim.treesitter.language.get_lang(vim.bo[event.buf].filetype)
    if language and vim.treesitter.language.add(language) then
      vim.treesitter.start(event.buf, language)
    end
  end,
})
