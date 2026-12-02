local overseer = require("overseer")
overseer.setup()

local is_win = vim.fn.has("win32") == 1

local function find_tinymist()
  if is_win then
    local mason_exe = vim.fn.glob(
      vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "packages", "tinymist", "tinymist*.exe"),
      true,
      true
    )[1]
    if mason_exe and mason_exe ~= "" then
      return mason_exe
    end
  end
  local on_path = vim.fn.exepath("tinymist")
  return on_path ~= "" and on_path or "tinymist"
end

local function pandoc_context()
  local bufname = vim.api.nvim_buf_get_name(0)
  local ft = vim.bo.filetype
  local root = vim.fs.root(0, { "pandoc.yaml", "pandoc.yml" })
  local defaults
  if root then
    for _, name in ipairs({ "pandoc.yaml", "pandoc.yml" }) do
      local candidate = vim.fs.joinpath(root, name)
      if vim.uv.fs_stat(candidate) then
        defaults = candidate
        break
      end
    end
  end

  local cwd = root or (bufname ~= "" and vim.fn.fnamemodify(bufname, ":p:h") or vim.fn.getcwd())
  local stem = bufname ~= "" and vim.fn.fnamemodify(bufname, ":p:r") or vim.fs.joinpath(cwd, "book")

  -- Default output path (reads `output-file:` from pandoc.yaml if present)
  local pdf_path = stem .. ".pdf"
  if defaults then
    pdf_path = vim.fs.joinpath(cwd, "build", "book.pdf")
    local ok, lines = pcall(vim.fn.readfile, defaults)
    if ok then
      for _, line in ipairs(lines) do
        local out = line:match("^output%-file:%s*['\"]?([^'\"#]+)['\"]?")
        if out then
          out = vim.trim(out)
          pdf_path = (out:match("^%a:[/\\]") or out:sub(1, 1) == "/") and out or vim.fs.joinpath(cwd, out)
          break
        end
      end
    end
  end

  return {
    bufname = bufname,
    ft = ft,
    cwd = cwd,
    defaults = defaults,
    pdf_path = vim.fs.normalize(pdf_path),
    epub_path = vim.fs.normalize(pdf_path:gsub("%.[^./\\]+$", "") .. ".epub"),
    preview_typ = vim.fs.normalize(vim.fs.joinpath(cwd, ".pandoc-preview.typ")),
  }
end

local function pandoc_cmd(ctx, format)
  if ctx.defaults then
    if format == "pdf" then
      vim.fn.mkdir(vim.fn.fnamemodify(ctx.pdf_path, ":h"), "p")
      return { "pandoc", "--defaults=" .. ctx.defaults }
    elseif format == "epub" then
      vim.fn.mkdir(vim.fn.fnamemodify(ctx.epub_path, ":h"), "p")
      return { "pandoc", "--defaults=" .. ctx.defaults, "--to=epub", "--output=" .. ctx.epub_path }
    elseif format == "typ" then
      return { "pandoc", "--defaults=" .. ctx.defaults, "--to=typst", "--standalone", "--output=" .. ctx.preview_typ }
    end
  end

  if ctx.ft == "typst" then
    return { "typst", "compile", ctx.bufname, ctx.pdf_path }
  end

  local cmd = { "pandoc", ctx.bufname }
  if format ~= "epub" and vim.uv.fs_stat(vim.fs.joinpath(ctx.cwd, "book.typ")) then
    vim.list_extend(cmd, { "-V", "template=book.typ" })
  end
  if format == "pdf" then
    vim.list_extend(cmd, { "--pdf-engine=typst", "--output=" .. ctx.pdf_path })
  elseif format == "epub" then
    vim.list_extend(cmd, { "--to=epub", "--output=" .. ctx.epub_path })
  elseif format == "typ" then
    vim.list_extend(cmd, { "--to=typst", "--standalone", "--output=" .. ctx.preview_typ })
  end
  return cmd
end

local doc_condition = { filetype = { "markdown", "typst" } }

overseer.register_template({
  name = "Pandoc: Build PDF (Typst)",
  tags = { overseer.TAG.BUILD },
  condition = doc_condition,
  builder = function()
    local ctx = pandoc_context()
    return {
      cmd = pandoc_cmd(ctx, "pdf"),
      cwd = ctx.cwd,
      components = { { "on_output_quickfix", open_on_exit = "failure" }, "default" },
    }
  end,
})

overseer.register_template({
  name = "Pandoc: Watch PDF (Typst)",
  condition = doc_condition,
  builder = function()
    local ctx = pandoc_context()
    return {
      cmd = pandoc_cmd(ctx, "pdf"),
      cwd = ctx.cwd,
      components = {
        { "restart_on_save", paths = { ctx.cwd }, delay = 250 },
        { "unique", replace = true },
        { "on_complete_notify", on_change = true },
        "on_exit_set_status",
      },
    }
  end,
})

overseer.register_template({
  name = "Pandoc: Build EPUB",
  condition = { filetype = { "markdown" } },
  builder = function()
    local ctx = pandoc_context()
    return {
      cmd = pandoc_cmd(ctx, "epub"),
      cwd = ctx.cwd,
      components = { { "on_output_quickfix", open_on_exit = "failure" }, "default" },
    }
  end,
})

overseer.register_template({
  name = "Pandoc: Live Preview (Typst)",
  condition = { filetype = { "markdown" } },
  builder = function()
    local ctx = pandoc_context()
    local build_typ = pandoc_cmd(ctx, "typ")
    return {
      name = "Pandoc: Live Preview (Typst)",
      strategy = {
        "orchestrator",
        tasks = {
          { name = "Pandoc: Initial Typst export", cmd = build_typ, cwd = ctx.cwd },
          {
            {
              name = "Tinymist Preview Server",
              cmd = {
                find_tinymist(),
                "preview",
                "--open",
                "--invert-colors",
                '{"rest": "auto", "image": "never"}',
                "--root",
                ctx.cwd,
                ctx.preview_typ,
              },
              cwd = ctx.cwd,
            },
            {
              name = "Pandoc: Watch Typst export",
              cmd = build_typ,
              cwd = ctx.cwd,
              components = {
                { "restart_on_save", paths = { ctx.cwd }, delay = 200 },
                { "on_complete_notify", statuses = { "FAILURE" } },
                "on_exit_set_status",
              },
            },
          },
        },
      },
      components = { { "unique", replace = true }, "default" },
    }
  end,
})
