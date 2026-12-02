local native_lsp = require("plugins.native-lsp")

local M = {}

local root_markers = {
  "flake.nix",
  "home.nix",
  "default.nix",
  "shell.nix",
  ".git",
}

local statix_ns = vim.api.nvim_create_namespace("nix_statix")
local deadnix_ns = vim.api.nvim_create_namespace("nix_deadnix")

local selected_targets = {}
local statix_seq = {}
local deadnix_seq = {}

local function nix_escape(str)
  return (str:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("%$", "\\$"))
end

local function detect_formatter()
  if vim.fn.executable("nixfmt") == 1 then
    return { "nixfmt" }
  end
  if vim.fn.executable("alejandra") == 1 then
    return { "alejandra", "-qq" }
  end
  if vim.fn.executable("nixpkgs-fmt") == 1 then
    return { "nixpkgs-fmt" }
  end
  return nil
end

local function read_home_state_version(home_nix)
  local ok, lines = pcall(vim.fn.readfile, home_nix)
  if ok then
    for _, line in ipairs(lines) do
      local ver = line:match('home%.stateVersion%s*=%s*"([^"]+)"')
      if ver then
        return ver
      end
    end
  end
  return "25.05"
end

local function discover_flake_targets(flake_root)
  local targets = {
    nixos = {},
    home = {},
    darwin = {},
  }
  if not flake_root or flake_root == "" then
    return targets
  end

  local seen = { nixos = {}, home = {}, darwin = {} }
  local function add(kind, name)
    if name and name ~= "" and not seen[kind][name] then
      seen[kind][name] = true
      targets[kind][#targets[kind] + 1] = name
    end
  end

  local flake_file = vim.fs.joinpath(flake_root, "flake.nix")
  local ok, lines = pcall(vim.fn.readfile, flake_file)
  if ok then
    for _, line in ipairs(lines) do
      local trimmed = vim.trim(line)
      if not vim.startswith(trimmed, "#") then
        local nixos_name = line:match('nixosConfigurations%.%"([^"]+)%"%s*=')
          or line:match("nixosConfigurations%.([%w%-_]+)%s*=")
        add("nixos", nixos_name)

        local home_name = line:match('homeConfigurations%.%"([^"]+)%"%s*=')
          or line:match("homeConfigurations%.([%w%-_@]+)%s*=")
        add("home", home_name)

        local darwin_name = line:match('darwinConfigurations%.%"([^"]+)%"%s*=')
          or line:match("darwinConfigurations%.([%w%-_]+)%s*=")
        add("darwin", darwin_name)
      end
    end
  end

  local hosts_dir = vim.fs.joinpath(flake_root, "hosts")
  local handle = vim.uv.fs_scandir(hosts_dir)
  if handle then
    local extra = {}
    while true do
      local name, kind = vim.uv.fs_scandir_next(handle)
      if not name then
        break
      end
      if (kind == "directory" or kind == "link") and not seen.nixos[name] then
        extra[#extra + 1] = name
      end
    end
    table.sort(extra)
    for _, name in ipairs(extra) do
      add("nixos", name)
    end
  end

  return targets
end

local function infer_host_from_path(buf_path, flake_root, nixos_hosts)
  if not buf_path or buf_path == "" or not flake_root or flake_root == "" then
    return nil
  end
  local norm_buf = vim.fs.normalize(buf_path)
  local norm_root = vim.fs.normalize(flake_root)
  if not vim.startswith(norm_buf, norm_root .. "/") then
    return nil
  end
  local rel = norm_buf:sub(#norm_root + 2)
  local host = rel:match("^hosts/([^/]+)/")
  if not host then
    return nil
  end
  for _, candidate in ipairs(nixos_hosts) do
    if candidate == host then
      return host
    end
  end
  return nil
end

local function default_nixos_host(buf_path, flake_root, nixos_hosts)
  if #nixos_hosts == 0 then
    return nil
  end

  local path_host = infer_host_from_path(buf_path, flake_root, nixos_hosts)
  if path_host then
    return path_host
  end

  local hostname = (vim.uv.os_gethostname() or ""):gsub("%..*$", "")
  for _, host in ipairs(nixos_hosts) do
    if host == hostname then
      return host
    end
  end

  return nixos_hosts[1]
end

function M.context(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local buf_path = vim.api.nvim_buf_get_name(bufnr)
  local buf_dir = buf_path ~= "" and vim.fn.fnamemodify(buf_path, ":p:h") or vim.fn.getcwd()
  local flake_root = vim.fs.root(bufnr, { "flake.nix" })
  local hm_root = vim.fs.root(bufnr, { "home.nix" })
  local home_nix = hm_root and vim.fs.joinpath(hm_root, "home.nix") or nil
  local targets = discover_flake_targets(flake_root)

  local override = flake_root and selected_targets[flake_root] or selected_targets[hm_root or buf_dir]
  local host = nil
  if flake_root then
    if override and override ~= "default" and override ~= "home-manager" then
      host = override
    else
      host = default_nixos_host(buf_path, flake_root, targets.nixos)
    end
  end

  return {
    buf_path = buf_path,
    buf_dir = buf_dir,
    cwd = flake_root or hm_root or buf_dir,
    flake_root = flake_root,
    hm_root = hm_root,
    home_nix = home_nix,
    is_home_manager = home_nix ~= nil and flake_root == nil,
    targets = targets,
    host = host,
    override = override,
  }
end

local function hm_channel_options_expr(home_nix)
  local state_version = home_nix and read_home_state_version(home_nix) or "25.05"
  return string.format(
    '(import <home-manager/modules> { configuration = { home.username = "user"; home.homeDirectory = "/tmp"; home.stateVersion = "%s"; }; pkgs = import <nixpkgs> {}; check = false; }).options',
    nix_escape(state_version)
  )
end

local function nixd_settings_for(root_dir, buf_path, override)
  local formatter = detect_formatter()
  local flake_root = root_dir and vim.uv.fs_stat(vim.fs.joinpath(root_dir, "flake.nix")) and root_dir
    or (buf_path ~= "" and vim.fs.root(buf_path, { "flake.nix" }) or nil)
  local hm_root = root_dir and vim.uv.fs_stat(vim.fs.joinpath(root_dir, "home.nix")) and root_dir
    or (buf_path ~= "" and vim.fs.root(buf_path, { "home.nix" }) or nil)
  local home_nix = hm_root and vim.fs.joinpath(hm_root, "home.nix") or nil

  local key = flake_root or hm_root or root_dir or ""
  override = override or selected_targets[key]

  local nixd = {
    nixpkgs = {
      expr = flake_root
          and string.format(
            'let flake = builtins.getFlake "%s"; in import (flake.inputs.nixpkgs or <nixpkgs>) { }',
            nix_escape(vim.fs.normalize(flake_root))
          )
        or "import <nixpkgs> { }",
    },
    options = {},
  }

  if formatter then
    nixd.formatting = { command = formatter }
  end

  if override == "default" then
    return { nixd = nixd }
  end

  if override == "home-manager" then
    nixd.options.home_manager = { expr = hm_channel_options_expr(home_nix) }
    return { nixd = nixd }
  end

  if flake_root then
    local norm_flake = nix_escape(vim.fs.normalize(flake_root))
    local targets = discover_flake_targets(flake_root)
    local host = (override and override ~= "") and override or default_nixos_host(buf_path, flake_root, targets.nixos)
    if host then
      nixd.options.nixos = {
        expr = string.format('(builtins.getFlake "%s").nixosConfigurations."%s".options', norm_flake, nix_escape(host)),
      }
    end
    if targets.home[1] then
      nixd.options.home_manager = {
        expr = string.format(
          '(builtins.getFlake "%s").homeConfigurations."%s".options',
          norm_flake,
          nix_escape(targets.home[1])
        ),
      }
    end
    if targets.darwin[1] then
      nixd.options.darwin = {
        expr = string.format(
          '(builtins.getFlake "%s").darwinConfigurations."%s".options',
          norm_flake,
          nix_escape(targets.darwin[1])
        ),
      }
    end
  elseif home_nix then
    nixd.options.home_manager = { expr = hm_channel_options_expr(home_nix) }
  end

  return { nixd = nixd }
end

local function update_nixd_client(client, new_settings)
  client.settings = new_settings
  client.config.settings = new_settings
  client:notify("workspace/didChangeConfiguration", { settings = new_settings })
end

local function apply_target(target, bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  local ctx = M.context(bufnr)
  local key = ctx.flake_root or ctx.hm_root or ctx.cwd

  if target == "auto" then
    selected_targets[key] = nil
  else
    selected_targets[key] = target
  end

  local clients = vim.lsp.get_clients({ bufnr = bufnr, name = "nixd" })
  if #clients == 0 then
    clients = vim.lsp.get_clients({ name = "nixd" })
  end

  for _, client in ipairs(clients) do
    local new_settings = nixd_settings_for(client.root_dir or ctx.cwd, ctx.buf_path, selected_targets[key])
    update_nixd_client(client, new_settings)
  end

  vim.notify("Nixd target set to: " .. target, vim.log.levels.INFO)
end

vim.api.nvim_create_user_command("NixTarget", function(opts)
  local arg = vim.trim(opts.args)
  local ctx = M.context(0)

  if arg == "" then
    local choices = {}
    for _, host in ipairs(ctx.targets.nixos) do
      choices[#choices + 1] = host
    end
    choices[#choices + 1] = "home-manager"
    choices[#choices + 1] = "default"
    choices[#choices + 1] = "auto"

    local current = ctx.override or ctx.host or (ctx.is_home_manager and "home-manager" or "default")
    vim.ui.select(choices, {
      prompt = "Select nixd option target (current: " .. current .. "):",
    }, function(choice)
      if choice then
        apply_target(choice, 0)
      end
    end)
    return
  end

  apply_target(arg, 0)
end, {
  nargs = "?",
  desc = "Switch nixd option evaluation target (host, home-manager, default, auto)",
  complete = function(arglead)
    local ctx = M.context(0)
    local candidates = vim.list_extend(vim.deepcopy(ctx.targets.nixos), { "home-manager", "default", "auto" })
    return vim.tbl_filter(function(item)
      return vim.startswith(item, arglead)
    end, candidates)
  end,
})

local function statix_severity(sev)
  if sev == "Error" then
    return vim.diagnostic.severity.ERROR
  elseif sev == "Warn" then
    return vim.diagnostic.severity.WARN
  elseif sev == "Hint" then
    return vim.diagnostic.severity.HINT
  end
  return vim.diagnostic.severity.INFO
end

local function run_statix(bufnr)
  if vim.fn.executable("statix") ~= 1 or not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end
  if vim.bo[bufnr].buftype ~= "" or vim.bo[bufnr].filetype ~= "nix" then
    return
  end

  local seq = (statix_seq[bufnr] or 0) + 1
  statix_seq[bufnr] = seq

  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local content = table.concat(lines, "\n") .. "\n"
  local ctx = M.context(bufnr)

  vim.system(
    { "statix", "check", "-o", "json", "--stdin" },
    { cwd = ctx.cwd, stdin = content, text = true },
    function(obj)
      vim.schedule(function()
        if not vim.api.nvim_buf_is_valid(bufnr) or statix_seq[bufnr] ~= seq then
          return
        end

        local diagnostics = {}
        local stdout = vim.trim(obj.stdout or "")
        if stdout ~= "" then
          local ok, decoded = pcall(vim.json.decode, stdout)
          if ok and type(decoded) == "table" and type(decoded.report) == "table" then
            for _, item in ipairs(decoded.report) do
              local sev = statix_severity(item.severity)
              for _, diag in ipairs(item.diagnostics or {}) do
                local at = diag.at or {}
                local from = at.from or {}
                local to = at.to or from
                local lnum = math.max((from.line or 1) - 1, 0)
                local col = math.max((from.column or 1) - 1, 0)
                local end_lnum = math.max((to.line or from.line or 1) - 1, lnum)
                local end_col = math.max((to.column or from.column or 1) - 1, col)
                diagnostics[#diagnostics + 1] = {
                  lnum = lnum,
                  col = col,
                  end_lnum = end_lnum,
                  end_col = end_col,
                  severity = sev,
                  source = "statix",
                  code = item.name,
                  message = diag.message or item.note or item.name,
                }
              end
            end
          end
        end

        vim.diagnostic.set(statix_ns, bufnr, diagnostics)
      end)
    end
  )
end

local function run_deadnix(bufnr)
  if vim.fn.executable("deadnix") ~= 1 or not vim.api.nvim_buf_is_valid(bufnr) then
    return
  end
  if vim.bo[bufnr].buftype ~= "" or vim.bo[bufnr].filetype ~= "nix" then
    return
  end

  local buf_path = vim.api.nvim_buf_get_name(bufnr)
  if buf_path == "" or not vim.uv.fs_stat(buf_path) then
    return
  end

  local seq = (deadnix_seq[bufnr] or 0) + 1
  deadnix_seq[bufnr] = seq

  vim.system({ "deadnix", "-o", "json", buf_path }, { text = true }, function(obj)
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(bufnr) or deadnix_seq[bufnr] ~= seq then
        return
      end

      local diagnostics = {}
      local stdout = vim.trim(obj.stdout or "")
      if stdout ~= "" then
        local ok, decoded = pcall(vim.json.decode, stdout)
        if ok and type(decoded) == "table" and type(decoded.results) == "table" then
          for _, item in ipairs(decoded.results) do
            local lnum = math.max((item.line or 1) - 1, 0)
            local col = math.max((item.column or 1) - 1, 0)
            local end_col = math.max((item.endColumn or item.column or 1) - 1, col)
            diagnostics[#diagnostics + 1] = {
              lnum = lnum,
              col = col,
              end_lnum = lnum,
              end_col = end_col,
              severity = vim.diagnostic.severity.WARN,
              source = "deadnix",
              message = item.message or "Unused Nix binding",
            }
          end
        end
      end

      vim.diagnostic.set(deadnix_ns, bufnr, diagnostics)
    end)
  end)
end

function M.lint(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  run_statix(bufnr)
  run_deadnix(bufnr)
end

vim.api.nvim_create_user_command("NixLint", function()
  M.lint(0)
end, { desc = "Run statix and deadnix on the current Nix buffer" })

local function run_overseer(name, guard)
  return function()
    if guard then
      local ok, reason = guard(M.context(0))
      if not ok then
        vim.notify(reason, vim.log.levels.WARN)
        return
      end
    end
    if vim.bo.modified and vim.api.nvim_buf_get_name(0) ~= "" then
      vim.cmd("silent write")
    end
    require("overseer").run_task({ name = name })
  end
end

local nix_group = vim.api.nvim_create_augroup("NixNativeLsp", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = nix_group,
  pattern = "nix",
  callback = function(args)
    local bufnr = args.buf
    native_lsp.disable_coc(bufnr)

    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
    end

    map("n", "<leader>nt", "<cmd>NixTarget<cr>", "Select nixd evaluation target")
    map("n", "<leader>nl", "<cmd>NixLint<cr>", "Run Nix linters (statix + deadnix)")
    map("n", "<leader>ne", run_overseer("Nix: Eval Host", function(ctx)
      if not ctx.flake_root then
        return false, "No flake.nix found for current buffer."
      end
      if not ctx.host then
        return false, "No nixosConfigurations target detected in flake.nix."
      end
      return true
    end), "Evaluate NixOS host configuration")
    map("n", "<leader>nc", run_overseer("Nix: Flake Check", function(ctx)
      if not ctx.flake_root then
        return false, "No flake.nix found for current buffer."
      end
      return true
    end), "Run nix flake check (--no-build)")
    map("n", "<leader>nh", run_overseer("Home Manager: Dry-Run Build", function()
      if vim.fn.executable("home-manager") ~= 1 then
        return false, "home-manager is not available on PATH."
      end
      return true
    end), "Dry-run Home Manager build")
    map("n", "<leader>no", "<cmd>OverseerToggle<cr>", "Toggle Overseer task list")

    M.lint(bufnr)
  end,
})

vim.api.nvim_create_autocmd({ "BufWritePost" }, {
  group = nix_group,
  pattern = "*.nix",
  callback = function(args)
    M.lint(args.buf)
  end,
})

vim.api.nvim_create_autocmd("InsertLeave", {
  group = nix_group,
  pattern = "*.nix",
  callback = function(args)
    run_statix(args.buf)
  end,
})

vim.api.nvim_create_autocmd({ "BufDelete", "BufWipeout" }, {
  group = nix_group,
  callback = function(args)
    statix_seq[args.buf] = nil
    deadnix_seq[args.buf] = nil
  end,
})

local formatter = detect_formatter()

vim.lsp.config("nixd", {
  cmd = { "nixd" },
  filetypes = { "nix" },
  capabilities = native_lsp.capabilities(),
  root_markers = root_markers,
  before_init = function(_, config)
    local buf_path = vim.api.nvim_buf_get_name(0)
    local computed = nixd_settings_for(config.root_dir, buf_path)
    config.settings = config.settings or {}
    for k in pairs(config.settings) do
      config.settings[k] = nil
    end
    for k, v in pairs(computed) do
      config.settings[k] = v
    end
  end,
  on_attach = native_lsp.attach,
  settings = {
    nixd = {
      nixpkgs = { expr = "import <nixpkgs> { }" },
      formatting = formatter and { command = formatter } or nil,
    },
  },
})

vim.lsp.config("nil_ls", {
  cmd = { "nil" },
  filetypes = { "nix" },
  capabilities = native_lsp.capabilities(),
  root_markers = root_markers,
  on_attach = native_lsp.attach,
  settings = {
    ["nil"] = {
      formatting = formatter and { command = formatter } or nil,
      nix = {
        flake = {
          autoArchive = true,
          autoEvalInputs = true,
        },
      },
    },
  },
})

if vim.fn.executable("nixd") == 1 then
  vim.lsp.enable("nixd")
elseif vim.fn.executable("nil") == 1 then
  vim.lsp.enable("nil_ls")
end

return M
