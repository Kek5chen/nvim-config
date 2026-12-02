local function attach(client, bufnr)
  require("plugins.native-lsp").attach(client, bufnr)

  local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
  end

  map("n", "<leader>rr", "<cmd>RustLsp runnables<cr>", "Run Rust target")
  map("n", "<leader>rt", "<cmd>RustLsp testables<cr>", "Run Rust test")
  map("n", "<leader>rd", "<cmd>RustLsp debuggables<cr>", "Debug Rust target")
  map("n", "<leader>rm", "<cmd>RustLsp expandMacro<cr>", "Expand Rust macro")
end

local function debugger()
  if vim.fn.has("win32") ~= 1 then
    return
  end
  local root = vim.fs.joinpath(vim.fn.stdpath("data"), "tools", "codelldb")
  local adapter = vim.fs.joinpath(root, "adapter", "codelldb.exe")
  local library = vim.fs.joinpath(root, "lldb", "bin", "liblldb.dll")
  if vim.fn.executable(adapter) == 1 and vim.uv.fs_stat(library) then
    return { adapter = require("rustaceanvim.config").get_codelldb_adapter(adapter, library) }
  end
end

vim.g.rustaceanvim = function()
  return {
    server = {
      capabilities = require("plugins.native-lsp").capabilities(),
      on_attach = attach,
      default_settings = {
        ["rust-analyzer"] = {
          assist = { expressionFillDefault = "default" },
        },
      },
    },
    dap = vim.tbl_extend("force", { autoload_configurations = false }, debugger() or {}),
  }
end
