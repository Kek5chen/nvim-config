local native_lsp = require("plugins.native-lsp")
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
  return on_path ~= "" and on_path or nil
end

local function open_pdf()
  local root = vim.fs.root(0, { "pandoc.yaml", "pandoc.yml" })
  local pdf_path = vim.fn.expand("%:p:r") .. ".pdf"
  if root then
    pdf_path = vim.fs.joinpath(root, "build", "book.pdf")
    for _, name in ipairs({ "pandoc.yaml", "pandoc.yml" }) do
      local ok, lines = pcall(vim.fn.readfile, vim.fs.joinpath(root, name))
      if ok then
        for _, line in ipairs(lines) do
          local out = line:match("^output%-file:%s*['\"]?([^'\"#]+)['\"]?")
          if out then
            out = vim.trim(out)
            pdf_path = (out:match("^%a:[/\\]") or out:sub(1, 1) == "/") and out or vim.fs.joinpath(root, out)
            break
          end
        end
        break
      end
    end
  end

  if vim.uv.fs_stat(pdf_path) then
    vim.ui.open(pdf_path)
  else
    vim.notify("PDF not found yet (" .. pdf_path .. "). Build it first with <leader>pb.", vim.log.levels.WARN)
  end
end

local function run_overseer(name)
  return function()
    if vim.bo.modified and vim.api.nvim_buf_get_name(0) ~= "" then
      vim.cmd("silent write")
    end
    require("overseer").run_task({ name = name })
  end
end

-- Markdown writing ergonomics & Overseer keymaps
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("MarkdownWriting", { clear = true }),
  pattern = "markdown",
  callback = function(args)
    local bufnr = args.buf
    vim.b[bufnr].coc_suggest_disable = 1

    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
    vim.opt_local.spelllang = "en_us"

    local function map(mode, lhs, rhs, desc, extra)
      vim.keymap.set(mode, lhs, rhs, vim.tbl_extend("force", {
        buffer = bufnr,
        silent = true,
        desc = desc,
      }, extra or {}))
    end

    map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", "Move down by display line", { expr = true })
    map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", "Move up by display line", { expr = true })

    map("n", "<leader>pb", run_overseer("Pandoc: Build PDF (Typst)"), "Build PDF (Pandoc + Typst)")
    map("n", "<leader>pw", run_overseer("Pandoc: Watch PDF (Typst)"), "Watch & rebuild PDF on save")
    map("n", "<leader>pe", run_overseer("Pandoc: Build EPUB"), "Build EPUB (Pandoc)")
    map("n", "<leader>pp", run_overseer("Pandoc: Live Preview (Typst)"), "Live browser preview (Pandoc + Tinymist)")
    map("n", "<leader>po", open_pdf, "Open compiled PDF")
    map("n", "<leader>pt", "<cmd>OverseerToggle<cr>", "Toggle Overseer task list")
    map("n", "<leader>mr", "<cmd>RenderMarkdown toggle<cr>", "Toggle inline Markdown rendering")
    map("n", "<leader>ps", function()
      vim.opt_local.spell = not vim.opt_local.spell:get()
      vim.notify("Spellcheck: " .. (vim.opt_local.spell:get() and "on" or "off"), vim.log.levels.INFO)
    end, "Toggle spellcheck")
  end,
})

-- Typst native LSP (tinymist), typst-preview.nvim & Overseer keymaps
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("TypstNativeLsp", { clear = true }),
  pattern = "typst",
  callback = function(args)
    local bufnr = args.buf
    native_lsp.disable_coc(bufnr)

    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
    end

    map("n", "<leader>pp", "<cmd>TypstPreviewToggle<cr>", "Toggle Typst live preview")
    map("n", "<leader>pS", "<cmd>TypstPreviewSyncCursor<cr>", "Sync Typst preview to cursor")
    map("n", "<leader>pb", run_overseer("Pandoc: Build PDF (Typst)"), "Build book or Typst PDF")
    map("n", "<leader>pw", run_overseer("Pandoc: Watch PDF (Typst)"), "Watch & rebuild PDF on save")
    map("n", "<leader>po", open_pdf, "Open compiled PDF")
    map("n", "<leader>pt", "<cmd>OverseerToggle<cr>", "Toggle Overseer task list")
  end,
})

local tinymist_bin = find_tinymist()
if tinymist_bin then
  vim.lsp.config("tinymist", {
    cmd = { tinymist_bin },
    filetypes = { "typst" },
    capabilities = native_lsp.capabilities(),
    root_markers = {
      "pandoc.yaml",
      "pandoc.yml",
      "typst.toml",
      ".git",
    },
    on_attach = native_lsp.attach,
    settings = {
      formatterMode = "typstyle",
      exportPdf = "never",
    },
  })

  vim.lsp.enable("tinymist")
end
