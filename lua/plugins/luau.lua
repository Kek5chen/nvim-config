local native_lsp = require("plugins.native-lsp")

local cc_defs = vim.fs.joinpath(vim.fn.stdpath("config"), "types", "cc-tweaked.d.luau")
local cc_docs = vim.fs.joinpath(vim.fn.stdpath("config"), "types", "cc-tweaked.docs.json")
local ap_defs = vim.fs.joinpath(vim.fn.stdpath("config"), "types", "advanced-peripherals.d.luau")
local ap_docs = vim.fs.joinpath(vim.fn.stdpath("config"), "types", "advanced-peripherals.docs.json")
local pu_defs = vim.fs.joinpath(vim.fn.stdpath("config"), "types", "pocket-unlimited.d.luau")
local pu_docs = vim.fs.joinpath(vim.fn.stdpath("config"), "types", "pocket-unlimited.docs.json")

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("LuauNativeLsp", { clear = true }),
  pattern = "luau",
  callback = function(args)
    native_lsp.disable_coc(args.buf)
  end,
})

local cmd = { "luau-lsp", "lsp" }
if vim.uv.fs_stat(ap_defs) then
  cmd[#cmd + 1] = "--definitions=@advancedperipherals=" .. ap_defs
end
if vim.uv.fs_stat(ap_docs) then
  cmd[#cmd + 1] = "--docs=" .. ap_docs
end
if vim.uv.fs_stat(cc_defs) then
  cmd[#cmd + 1] = "--definitions=@cctweaked=" .. cc_defs
end
if vim.uv.fs_stat(cc_docs) then
  cmd[#cmd + 1] = "--docs=" .. cc_docs
end
if vim.uv.fs_stat(pu_defs) then
  cmd[#cmd + 1] = "--definitions=@pocketunlimited=" .. pu_defs
end
if vim.uv.fs_stat(pu_docs) then
  cmd[#cmd + 1] = "--docs=" .. pu_docs
end

vim.lsp.config("luau_lsp", {
  cmd = cmd,
  filetypes = { "luau" },
  capabilities = native_lsp.capabilities(),
  root_markers = {
    ".luaurc",
    ".darklua.json",
    ".darklua.json5",
    "stylua.toml",
    ".stylua.toml",
    ".git",
  },
  on_attach = native_lsp.attach,
  settings = {
    ["luau-lsp"] = {
      platform = {
        type = "standard",
      },
      completion = {
        imports = {
          enabled = true,
        },
      },
      inlayHints = {
        parameterNames = "literals",
        variableTypes = false,
        parameterTypes = true,
        functionReturnTypes = true,
      },
    },
  },
})

if vim.fn.executable("luau-lsp") == 1 then
  vim.lsp.enable("luau_lsp")
end

vim.api.nvim_create_user_command("CCLuauInit", function()
  local root = vim.fs.root(0, { ".luaurc", ".darklua.json", ".git" }) or vim.fn.getcwd()
  local luaurc = vim.fs.joinpath(root, ".luaurc")
  local darklua = vim.fs.joinpath(root, ".darklua.json")

  if not vim.uv.fs_stat(luaurc) then
    vim.fn.writefile({
      "{",
      '  "languageMode": "strict"',
      "}",
    }, luaurc)
  end

  if not vim.uv.fs_stat(darklua) then
    vim.fn.writefile({
      "{",
      '  "rules": [',
      '    "remove_types",',
      '    "remove_compound_assignment",',
      '    "remove_interpolated_string",',
      '    "remove_if_expression",',
      '    "remove_floor_division",',
      '    "remove_continue"',
      "  ]",
      "}",
    }, darklua)
  end

  vim.notify("Initialized .luaurc and .darklua.json in " .. root, vim.log.levels.INFO)
end, { desc = "Create .luaurc and .darklua.json for a CC: Tweaked Luau project" })
