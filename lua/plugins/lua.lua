local native_lsp = require("plugins.native-lsp")

local cc_root = vim.fs.joinpath(vim.fn.stdpath("data"), "lazy", "lua-ls-cc-tweaked")
local cc_library = vim.fs.joinpath(cc_root, "library")
local ap_library = vim.fs.joinpath(vim.fn.stdpath("config"), "lua-libs", "advanced-peripherals")
local config_dir = vim.fs.normalize(vim.fn.stdpath("config"))

local base_settings = {
  runtime = {
    version = "LuaJIT",
  },
  workspace = {
    checkThirdParty = false,
    library = {},
  },
  completion = {
    callSnippet = "Replace",
  },
  hint = {
    enable = true,
    arrayIndex = "Disable",
  },
  format = {
    enable = true,
    defaultConfig = {
      indent_style = "space",
      indent_size = "2",
    },
  },
  telemetry = {
    enable = false,
  },
}

local function load_cc_globals()
  local globals = { "rs", "colours" }
  local seen = { rs = true, colours = true }
  local cfg_path = vim.fs.joinpath(cc_root, "config.json")
  local ok, lines = pcall(vim.fn.readfile, cfg_path)
  if ok then
    local decoded_ok, decoded = pcall(vim.json.decode, table.concat(lines, "\n"))
    if decoded_ok and type(decoded) == "table" and type(decoded.configs) == "table" then
      for _, entry in ipairs(decoded.configs) do
        if entry.key == "Lua.diagnostics.globals" and type(entry.value) == "string" and not seen[entry.value] then
          seen[entry.value] = true
          globals[#globals + 1] = entry.value
        end
      end
    end
  end
  return globals
end

local function settings_for(dialect)
  local lua_settings = vim.deepcopy(base_settings)
  if dialect == "cc-tweaked" then
    lua_settings.runtime = {
      version = "Lua 5.3",
      builtin = {
        io = "disable",
        os = "disable",
      },
    }
    lua_settings.diagnostics = {
      globals = load_cc_globals(),
    }
    local libs = {}
    if vim.uv.fs_stat(cc_library) then
      libs[#libs + 1] = cc_library
    end
    if vim.uv.fs_stat(ap_library) then
      libs[#libs + 1] = ap_library
    end
    lua_settings.workspace.library = libs
  else
    lua_settings.runtime = {
      version = "LuaJIT",
      builtin = {
        io = "default",
        os = "default",
      },
    }
    lua_settings.diagnostics = {
      globals = {},
    }
  end
  return { Lua = lua_settings }
end

local function is_cc_project(root_dir)
  if not root_dir or root_dir == "" then
    return false
  end
  local norm_root = vim.fs.normalize(root_dir)
  if norm_root == config_dir then
    return false
  end
  if vim.uv.fs_stat(vim.fs.joinpath(root_dir, ".luarc.json"))
    or vim.uv.fs_stat(vim.fs.joinpath(root_dir, ".luarc.jsonc")) then
    return false
  end
  return vim.uv.fs_stat(vim.fs.joinpath(root_dir, ".cc-tweaked")) ~= nil
    or vim.uv.fs_stat(vim.fs.joinpath(root_dir, "startup.lua")) ~= nil
end

local function update_client_settings(client, dialect)
  local new_settings = settings_for(dialect)
  client.settings = vim.tbl_extend("force", client.settings or {}, new_settings)
  client.config.settings = client.settings
  client:notify("workspace/didChangeConfiguration", { settings = client.settings })
end

local function apply_dialect(dialect, bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  vim.b[bufnr].lua_dialect = dialect

  local clients = vim.lsp.get_clients({ bufnr = bufnr, name = "lua_ls" })
  if #clients == 0 then
    clients = vim.lsp.get_clients({ name = "lua_ls" })
  end

  for _, client in ipairs(clients) do
    update_client_settings(client, dialect)
  end

  vim.notify("Lua dialect set to: " .. dialect, vim.log.levels.INFO)
end

local function save_luarc(dialect, bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local root = vim.fs.root(bufnr, { ".luarc.json", ".luarc.jsonc", ".git", "startup.lua" })
    or vim.fn.getcwd()
  local path = vim.fs.joinpath(root, ".luarc.json")
  local cfg = settings_for(dialect).Lua
  local lines = {
    "{",
    '  "$schema": "https://raw.githubusercontent.com/LuaLS/vscode-lua/master/setting/schema.json",',
    '  "runtime.version": ' .. vim.json.encode(cfg.runtime.version) .. ",",
    '  "runtime.builtin": ' .. vim.json.encode(cfg.runtime.builtin) .. ",",
    '  "workspace.checkThirdParty": false,',
    '  "workspace.library": ' .. vim.json.encode(cfg.workspace.library) .. ",",
    '  "diagnostics.globals": ' .. vim.json.encode(cfg.diagnostics.globals),
    "}",
  }
  vim.fn.writefile(lines, path)
  apply_dialect(dialect, bufnr)
  vim.notify("Saved " .. path, vim.log.levels.INFO)
end

vim.api.nvim_create_user_command("LuaDialect", function(opts)
  local args = vim.split(vim.trim(opts.args), "%s+", { trimempty = true })
  if #args == 0 then
    vim.ui.select(
      { "default", "cc-tweaked", "save cc-tweaked (.luarc.json)" },
      { prompt = "Select Lua dialect:" },
      function(choice)
        if choice == "default" or choice == "cc-tweaked" then
          apply_dialect(choice)
        elseif choice and vim.startswith(choice, "save ") then
          save_luarc("cc-tweaked")
        end
      end
    )
    return
  end

  if args[1] == "save" then
    local target = args[2] or "cc-tweaked"
    if target ~= "default" and target ~= "cc-tweaked" then
      vim.notify("Unknown Lua dialect: " .. target, vim.log.levels.ERROR)
      return
    end
    save_luarc(target)
    return
  end

  local dialect = args[1]
  if dialect ~= "default" and dialect ~= "cc-tweaked" then
    vim.notify("Unknown Lua dialect: " .. dialect .. " (expected: default, cc-tweaked)", vim.log.levels.ERROR)
    return
  end
  apply_dialect(dialect)
end, {
  nargs = "*",
  desc = "Switch LuaLS dialect (default, cc-tweaked, save cc-tweaked)",
  complete = function(arglead, cmdline)
    local parts = vim.split(cmdline, "%s+", { trimempty = true })
    local candidates = {}
    if #parts <= 2 and not cmdline:match("%s$") or #parts == 1 then
      candidates = { "default", "cc-tweaked", "save" }
    elseif parts[2] == "save" then
      candidates = { "cc-tweaked", "default" }
    end
    return vim.tbl_filter(function(item)
      return vim.startswith(item, arglead)
    end, candidates)
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("LuaNativeLsp", { clear = true }),
  pattern = "lua",
  callback = function(args)
    native_lsp.disable_coc(args.buf)
  end,
})

vim.lsp.config("lua_ls", {
  cmd = { "lua-language-server" },
  filetypes = { "lua" },
  capabilities = native_lsp.capabilities(),
  root_markers = {
    ".luarc.json",
    ".luarc.jsonc",
    ".cc-tweaked",
    "startup.lua",
    ".luacheckrc",
    ".stylua.toml",
    "stylua.toml",
    "selene.toml",
    "selene.yml",
    ".git",
  },
  on_init = function(client)
    local root_dir = client.root_dir
    if vim.g.lua_dialect == "cc-tweaked" or is_cc_project(root_dir) then
      update_client_settings(client, "cc-tweaked")
    end
  end,
  on_attach = native_lsp.attach,
  settings = settings_for("default"),
})

if vim.fn.executable("lua-language-server") == 1 then
  vim.lsp.enable("lua_ls")
end
