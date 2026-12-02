-- Bootstrap lazy.nvim

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local output = vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", -- latest stable release
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    error("Could not install lazy.nvim:\n" .. output)
  end
end
vim.opt.rtp:prepend(lazypath)

-- Plugin Installation

require("lazy").setup({
  -- utils
  "nvim-lua/plenary.nvim",
  "ryanoasis/vim-devicons",
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
  },


  -- tools
  "mattn/webapi-vim",
  "rootkiter/vim-hexedit",


  -- efficiency
  "tpope/vim-commentary",
  {
    "NeogitOrg/neogit",
    cmd = "Neogit",
  },
  -- "sindrets/diffview.nvim",
  -- "akinsho/toggleterm.nvim",
  "mbbill/undotree",
  -- "pocco81/auto-save.nvim",
  "windwp/nvim-autopairs",
  {
    "saecki/crates.nvim",
    tag = "stable",
    event = { "BufRead Cargo.toml", "BufNewFile Cargo.toml" },
    config = function() require("plugins.crates") end,
  },
  {
    "godlygeek/tabular",
    cmd = "Tabular",
  },

  -- visuals
  "vim-airline/vim-airline",
  "ap/vim-css-color",
  "mhinz/vim-startify",
  "andweeb/presence.nvim",
  "lewis6991/gitsigns.nvim",
  { "catppuccin/nvim", name = "catppuccin", priority = 1000 },


  -- themes
  "rafi/awesome-vim-colorschemes",

  -- finder
  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    config = function() require("plugins.telescope").setup() end,
  },
  {
    "nvim-telescope/telescope-file-browser.nvim",
    dependencies = { "nvim-telescope/telescope.nvim", "nvim-lua/plenary.nvim" }
  },


  -- fun
  {
    "Eandrju/cellular-automaton.nvim",
    cmd = "CellularAutomaton",
  },


  -- integration & build
  "Civitasv/cmake-tools.nvim",
  {
    "mrcjkb/rustaceanvim",
    lazy = false,
    init = function() require("plugins.rustacean") end,
  },
  "stevearc/overseer.nvim",
  {
    "chomosuke/typst-preview.nvim",
    ft = "typst",
    cmd = {
      "TypstPreview",
      "TypstPreviewToggle",
      "TypstPreviewStop",
      "TypstPreviewUpdate",
      "TypstPreviewFollowCursor",
      "TypstPreviewFollowCursorToggle",
      "TypstPreviewSyncCursor",
    },
    version = "1.*",
    opts = function()
      local tinymist = vim.fn.exepath("tinymist")
      if vim.fn.has("win32") == 1 then
        local mason_exe = vim.fn.glob(
          vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "packages", "tinymist", "tinymist*.exe"),
          true,
          true
        )[1]
        if mason_exe and mason_exe ~= "" then
          tinymist = mason_exe
        end
      end
      return {
        invert_colors = '{"rest": "auto", "image": "never"}',
        dependencies_bin = {
          ["tinymist"] = tinymist ~= "" and tinymist or "tinymist",
        },
      }
    end,
  },
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    ft = "markdown",
    cmd = "RenderMarkdown",
    opts = {},
  },
  -- "mrcjkb/haskell-tools.nvim",
  {
    "lucidph3nx/nvim-sops",
    event = { 'BufEnter' }
  },

  -- lsp and completion
  {
    "mason-org/mason.nvim",
    opts = {
      PATH = "append",
    },
  },
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
      enabled = function(root_dir)
        if vim.b.lua_dialect == "cc-tweaked" or vim.g.lua_dialect == "cc-tweaked" then
          return false
        end
        return not vim.uv.fs_stat(root_dir .. "/.luarc.json")
      end,
    },
  },
  {
    "nvim-computercraft/lua-ls-cc-tweaked",
    lazy = true,
  },
  {
    "mfussenegger/nvim-jdtls",
    ft = "java",
  },
  -- "hrsh7th/vim-vsnip",
  -- "hrsh7th/cmp-vsnip",
  -- "hrsh7th/cmp-nvim-lsp",
  -- "hrsh7th/cmp-buffer",
  -- "hrsh7th/cmp-path",
  -- "hrsh7th/cmp-cmdline",
  -- "hrsh7th/nvim-cmp",
  -- {
  --   "dundalek/lazy-lsp.nvim",
  --   dependencies = { "neovim/nvim-lspconfig" },
  -- },
  -- 'stevearc/conform.nvim',
  {
    "neoclide/coc.nvim",
    branch = "release",
  },
  require("plugins.blink"),
  require("plugins.sidekick"),

  -- debugging
  "mfussenegger/nvim-dap",
  "nvim-neotest/nvim-nio",
  "rcarriga/nvim-dap-ui",
  -- "puremourning/vimspector",
})

require "plugins/cmake-tools"
-- require "plugins/haskell-tools"
require "plugins/neogit"
-- require "plugins/nvim-cmp"
require "plugins/nvim-dap-ui"
-- require "plugins/nvim-lspconfig"
require "plugins/overseer"
require "plugins/presence"
require("plugins.telescope").keymaps()
require "plugins/treesitter"
require "plugins/gitsigns"
require("plugins.autopairs").setup()
require "plugins/lua"
require "plugins/luau"
require "plugins/java"
require "plugins/typst"
require "plugins/nix"

