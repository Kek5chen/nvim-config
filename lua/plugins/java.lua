local native_lsp = require("plugins.native-lsp")
local is_win = vim.fn.has("win32") == 1
local java_exe = is_win and "java.exe" or "java"

local function read_java_major(home)
  local release = vim.fs.joinpath(home, "release")
  local ok, lines = pcall(vim.fn.readfile, release)
  if not ok then
    return nil
  end
  for _, line in ipairs(lines) do
    local ver = line:match('^JAVA_VERSION="([^"]+)"')
    if ver then
      local major = ver:match("^1%.(%d+)") or ver:match("^(%d+)")
      return tonumber(major)
    end
  end
end

local function discover_jdks()
  local candidates = {}
  local seen = {}

  local function add_home(path)
    if not path or path == "" then
      return
    end
    local real = vim.uv.fs_realpath(path) or path
    if seen[real] then
      return
    end
    local bin = vim.fs.joinpath(real, "bin", java_exe)
    if vim.fn.executable(bin) ~= 1 then
      return
    end
    seen[real] = true
    local major = read_java_major(real)
    candidates[#candidates + 1] = {
      home = real,
      java = bin,
      major = major or 0,
    }
  end

  add_home(vim.env.JAVA_HOME)

  local on_path = vim.fn.exepath("java")
  if on_path ~= "" then
    add_home(vim.fn.fnamemodify(on_path, ":p:h:h"))
  end

  local home = vim.uv.os_homedir() or vim.fn.expand("~")
  local search_roots = {
    vim.fs.joinpath(home, ".gradle", "jdks"),
    vim.fs.joinpath(home, ".jdks"),
    vim.fs.joinpath(home, ".sdkman", "candidates", "java"),
  }
  if is_win then
    vim.list_extend(search_roots, {
      "C:/Program Files/Eclipse Adoptium",
      "C:/Program Files/Java",
      "C:/Program Files/Microsoft",
      "C:/Program Files/Zulu",
      "C:/Program Files/BellSoft",
      "C:/Program Files/Amazon Corretto",
    })
  end

  for _, dir in ipairs(search_roots) do
    local handle = vim.uv.fs_scandir(dir)
    if handle then
      while true do
        local name, kind = vim.uv.fs_scandir_next(handle)
        if not name then
          break
        end
        if kind == "directory" or kind == "link" then
          add_home(vim.fs.joinpath(dir, name))
        end
      end
    end
  end

  table.sort(candidates, function(a, b)
    return a.major > b.major
  end)

  local runtimes = {}
  local seen_major = {}
  local server_jdk = nil

  for _, jdk in ipairs(candidates) do
    if jdk.major > 0 and not seen_major[jdk.major] then
      seen_major[jdk.major] = true
      local name = jdk.major == 8 and "JavaSE-1.8" or ("JavaSE-" .. jdk.major)
      runtimes[#runtimes + 1] = {
        name = name,
        path = jdk.home,
      }
    end
  end

  -- Candidates are sorted descending by major version; use the newest installed JDK for jdtls.
  server_jdk = candidates[1]
  return server_jdk, runtimes
end

local function jdtls_config_dir(install_dir)
  if is_win then
    return vim.fs.joinpath(install_dir, "config_win")
  elseif vim.fn.has("mac") == 1 then
    local arch = vim.uv.os_uname().machine
    local arm_dir = vim.fs.joinpath(install_dir, "config_mac_arm")
    if (arch == "arm64" or arch == "aarch64") and vim.uv.fs_stat(arm_dir) then
      return arm_dir
    end
    return vim.fs.joinpath(install_dir, "config_mac")
  end
  return vim.fs.joinpath(install_dir, "config_linux")
end

local function mason_pkg(name)
  return vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "packages", name)
end

local function collect_bundles()
  local bundles = {}

  local debug_jars = vim.fn.glob(
    vim.fs.joinpath(mason_pkg("java-debug-adapter"), "extension", "server", "com.microsoft.java.debug.plugin-*.jar"),
    true,
    true
  )
  vim.list_extend(bundles, debug_jars)

  local test_jars = vim.fn.glob(
    vim.fs.joinpath(mason_pkg("java-test"), "extension", "server", "*.jar"),
    true,
    true
  )
  local excluded = {
    ["com.microsoft.java.test.runner-jar-with-dependencies.jar"] = true,
    ["jacocoagent.jar"] = true,
  }
  for _, jar in ipairs(test_jars) do
    local basename = vim.fs.basename(jar)
    if not excluded[basename] then
      bundles[#bundles + 1] = jar
    end
  end

  return bundles
end

local function build_cmd(workspace_dir, server_jdk)
  local jdtls_dir = mason_pkg("jdtls")
  local launcher = vim.fs.joinpath(jdtls_dir, "plugins", "org.eclipse.equinox.launcher.jar")
  if not vim.uv.fs_stat(launcher) then
    launcher = vim.fn.glob(vim.fs.joinpath(jdtls_dir, "plugins", "org.eclipse.equinox.launcher_*.jar"), true, true)[1]
  end

  if launcher and server_jdk then
    local cmd = { server_jdk.java }

    if server_jdk.major >= 24 then
      vim.list_extend(cmd, {
        "-Djdk.xml.maxGeneralEntitySizeLimit=0",
        "-Djdk.xml.totalEntitySizeLimit=0",
      })
    end

    vim.list_extend(cmd, {
      "-Declipse.application=org.eclipse.jdt.ls.core.id1",
      "-Dosgi.bundles.defaultStartLevel=4",
      "-Declipse.product=org.eclipse.jdt.ls.core.product",
      "-Dosgi.checkConfiguration=true",
      "-Dosgi.sharedConfiguration.area=" .. jdtls_config_dir(jdtls_dir),
      "-Dosgi.sharedConfiguration.area.readOnly=true",
      "-Dosgi.configuration.cascaded=true",
      "-Dlog.protocol=true",
      "-Dlog.level=ALL",
      "-Xmx1g",
      "--add-modules=ALL-SYSTEM",
      "--add-opens", "java.base/java.util=ALL-UNNAMED",
      "--add-opens", "java.base/java.lang=ALL-UNNAMED",
    })

    local lombok = vim.fs.joinpath(jdtls_dir, "lombok.jar")
    if vim.uv.fs_stat(lombok) then
      cmd[#cmd + 1] = "-javaagent:" .. lombok
    end

    vim.list_extend(cmd, {
      "-jar", launcher,
      "-data", workspace_dir,
    })
    return cmd
  end

  if vim.fn.executable("jdtls") == 1 then
    return { "jdtls", "-data", workspace_dir }
  end
end

local function attach(client, bufnr, has_dap)
  local jdtls = require("jdtls")
  native_lsp.attach(client, bufnr)

  local function map(mode, lhs, rhs, desc)
    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
  end

  vim.api.nvim_buf_create_user_command(bufnr, "OR", function()
    jdtls.organize_imports()
  end, { desc = "Organize Java imports" })

  map("n", "<leader>jo", jdtls.organize_imports, "Organize Java imports")
  map("n", "<leader>jv", jdtls.extract_variable, "Extract variable")
  map("x", "<leader>jv", function() jdtls.extract_variable(true) end, "Extract variable")
  map("n", "<leader>jc", jdtls.extract_constant, "Extract constant")
  map("x", "<leader>jc", function() jdtls.extract_constant(true) end, "Extract constant")
  map("x", "<leader>jm", function() jdtls.extract_method(true) end, "Extract method")
  map("n", "<leader>ju", jdtls.update_project_config, "Update Java project config")

  require("jdtls.setup").add_commands()

  if has_dap then
    jdtls.setup_dap({ hotcodereplace = "auto" })
    map("n", "<leader>jt", jdtls.test_nearest_method, "Test nearest Java method")
    map("n", "<leader>jT", jdtls.test_class, "Test Java class")
    map("n", "<leader>jd", function()
      require("jdtls.dap").setup_dap_main_class_configs({
        on_ready = function() require("dap").continue() end,
      })
    end, "Debug Java main class")
  end
end

local function start_jdtls(bufnr)
  native_lsp.disable_coc(bufnr)

  local ok, jdtls = pcall(require, "jdtls")
  if not ok then
    return
  end

  local root_dir = vim.fs.root(bufnr, {
    "settings.gradle",
    "settings.gradle.kts",
    "gradlew",
    "build.gradle",
    "build.gradle.kts",
    "mvnw",
    "pom.xml",
    ".git",
  }) or vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ":p:h")

  local project_id = vim.fn.fnamemodify(root_dir, ":t") .. "-" .. vim.fn.sha256(root_dir):sub(1, 8)
  local workspace_dir = vim.fs.joinpath(vim.fn.stdpath("cache"), "jdtls", "workspaces", project_id)
  vim.fn.mkdir(workspace_dir, "p")

  local server_jdk, runtimes = discover_jdks()
  local cmd = build_cmd(workspace_dir, server_jdk)
  if not cmd then
    vim.notify("jdtls not found. Install it with :MasonInstall jdtls java-debug-adapter java-test", vim.log.levels.WARN)
    return
  end

  local bundles = collect_bundles()
  local extended = jdtls.extendedClientCapabilities
  extended.resolveAdditionalTextEditsSupport = true

  local config = {
    cmd = cmd,
    cmd_env = server_jdk and { JAVA_HOME = server_jdk.home } or nil,
    capabilities = native_lsp.capabilities(),
    root_dir = root_dir,
    settings = {
      java = {
        eclipse = { downloadSources = true },
        maven = { downloadSources = true },
        import = {
          gradle = {
            enabled = true,
            java = server_jdk and { home = server_jdk.home } or nil,
          },
          maven = { enabled = true },
        },
        configuration = {
          updateBuildConfiguration = "interactive",
          runtimes = runtimes,
        },
        implementationsCodeLens = { enabled = true },
        referencesCodeLens = { enabled = true },
        references = { includeDecompiledSources = true },
        inlayHints = {
          parameterNames = { enabled = "all" },
        },
        format = { enabled = true },
        signatureHelp = { enabled = true },
        completion = {
          favoriteStaticMembers = {
            "org.junit.jupiter.api.Assertions.*",
            "org.mockito.Mockito.*",
            "java.util.Objects.requireNonNull",
            "java.util.Objects.requireNonNullElse",
          },
        },
        sources = {
          organizeImports = {
            starThreshold = 9999,
            staticStarThreshold = 9999,
          },
        },
      },
    },
    init_options = {
      bundles = bundles,
      extendedClientCapabilities = extended,
    },
    on_attach = function(client, attach_bufnr)
      attach(client, attach_bufnr, #bundles > 0)
    end,
  }

  jdtls.start_or_attach(config)
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("JavaJdtls", { clear = true }),
  pattern = "java",
  callback = function(args)
    start_jdtls(args.buf)
  end,
})
