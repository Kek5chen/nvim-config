local M = {}
local references = vim.api.nvim_create_augroup("LspReferences", { clear = true })

function M.capabilities(extra)
  local ok, blink = pcall(require, "blink.cmp")
  if ok then
    return blink.get_lsp_capabilities(extra)
  end
  return extra
end

function M.disable_coc(bufnr)
  vim.b[bufnr].native_lsp = true
  vim.b[bufnr].coc_suggest_disable = 1
end

function M.attach(client, bufnr)
  M.disable_coc(bufnr)

  local function map(mode, lhs, rhs, desc, opts)
    vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", {
      buffer = bufnr,
      silent = true,
      desc = desc,
    }, opts or {}))
  end

  local function format()
    vim.lsp.buf.format({ bufnr = bufnr, id = client.id })
  end

  map("n", "[g", function() vim.diagnostic.jump({ count = -1, float = true }) end, "Previous diagnostic")
  map("n", "]g", function() vim.diagnostic.jump({ count = 1, float = true }) end, "Next diagnostic")
  map("n", "gd", vim.lsp.buf.definition, "Go to definition")
  map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
  map("n", "gy", vim.lsp.buf.type_definition, "Go to type definition")
  map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
  map("n", "grr", vim.lsp.buf.references, "Find references")
  map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
  map({ "n", "x" }, "<leader>lf", format, "Format code")
  vim.api.nvim_buf_create_user_command(bufnr, "Format", format, { desc = "Format code" })
  map({ "n", "x" }, "<leader>a", vim.lsp.buf.code_action, "Code actions")
  map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code actions for selection")
  map("n", "<leader>qf", function()
    vim.lsp.buf.code_action({ context = { only = { "quickfix" } }, apply = true })
  end, "Quick fix")
  map({ "n", "x" }, "<leader>re", function()
    vim.lsp.buf.code_action({ context = { only = { "refactor" } } })
  end, "Refactor code")
  map("n", "<leader>sa", function()
    vim.lsp.buf.code_action({ context = { only = { "source" } } })
  end, "Source actions")
  map("n", "<leader>cl", vim.lsp.codelens.run, "Run code lens action")
  map("n", "<leader>ri", function()
    local filter = { bufnr = bufnr }
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
  end, "Toggle inlay hints")
  map("n", "K", vim.lsp.buf.hover, "Hover documentation")
  map("n", "<leader>ld", vim.diagnostic.open_float, "Show line diagnostics")

  if client:supports_method("textDocument/documentHighlight") then
    vim.api.nvim_clear_autocmds({ group = references, buffer = bufnr })
    vim.api.nvim_create_autocmd("CursorHold", {
      buffer = bufnr,
      group = references,
      callback = vim.lsp.buf.document_highlight,
    })
    vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI", "BufLeave" }, {
      buffer = bufnr,
      group = references,
      callback = vim.lsp.buf.clear_references,
    })
  end
end

return M
