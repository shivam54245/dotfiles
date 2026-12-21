-- ==========================================================================
-- 1. Core Options & Settings
-- ==========================================================================
vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.wrap = false
vim.opt.signcolumn = "yes"
vim.opt.termguicolors = true
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300

vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.autoindent = true
vim.opt.smartindent = true

vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel = 99      -- Keep everything open by default; press `zM` or `zm` when you want to collapse
vim.opt.foldlevelstart = 99

-- MY OPTIONS:
vim.opt.clipboard = "unnamedplus"
vim.opt.undofile = true
vim.keymap.set("i", "<S-CR>", "<C-o>o", { desc = "New line below in insert mode" })
vim.keymap.set("i", "<M-;>", "<C-o>$", { desc = "Jump to end of line in insert mode" })
-- NEED TO FIX LATER
-- vim.keymap.set("v", "<C-c>", '"+y', { desc = "Copy selection to system clipboard" })

-- ==========================================================================
-- 2. Bootstrap lazy.nvim
-- ==========================================================================
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- ==========================================================================
-- 3. Plugins Setup
-- ==========================================================================
require("lazy").setup({
  -- Catppuccin Theme (transparent + pink accents)
  {
    "catppuccin/nvim",
    name = "catppuccin",
    priority = 1000,
    config = function()
      require("catppuccin").setup({
        flavour = "mocha",
        transparent_background = true,
        term_colors = true,
        integrations = {
          cmp = true,
          treesitter = true,
          mason = true,
        },
        custom_highlights = function(colors)
          return {
            NormalFloat = { bg = "NONE" },
            FloatBorder = { fg = colors.pink, bg = "NONE" },
            CursorLineNr = { fg = colors.pink, bold = true },
            LineNr = { fg = colors.overlay0 },
            Visual = { bg = colors.surface1 },
            WinSeparator = { fg = colors.surface1 },
            -- Pinkish syntax accents
            ["@keyword"] = { fg = colors.pink, italic = true },
            ["@keyword.import"] = { fg = colors.mauve },
            ["@function"] = { fg = colors.flamingo },
            ["@type"] = { fg = colors.mauve },
            ["@comment"] = { fg = colors.overlay1, italic = true },
          }
        end,
      })
      vim.cmd.colorscheme("catppuccin")
      vim.opt.fillchars:append({ eob = " " }) -- hides trailing '~'
    end,
  }, 

  -- Images and Webp support
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    ---@type snacks.Config
    opts = {
      image = {
        enabled = true,
        doc = {
          enabled = true, -- render images inline in markdown/html
          inline = true,
          float = true,   -- fallback floating window if inline is disabled
        },
      },
    },
  },

  -- Database View support
  {
    "kristijanhusak/vim-dadbod-ui",
    dependencies = {
      { "tpope/vim-dadbod", lazy = true },
      { "kristijanhusak/vim-dadbod-completion", ft = { "sql", "mysql", "plsql" }, lazy = true },
    },
    cmd = {
      "DBUI",
      "DBUIToggle",
      "DBUIAddConnection",
      "DBUIFindBuffer",
    },
    keys = {
      { "<leader>db", "<cmd>DBUIToggle<cr>", desc = "Toggle Database UI" },
    },
    init = function()
      vim.g.db_ui_use_nerd_fonts = 1
      vim.g.db_ui_winwidth = 35
    end,
    config = function()
      -- Enable dadbod SQL autocomplete in nvim-cmp only for SQL buffers
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "sql", "mysql", "plsql" },
        callback = function()
          local ok, cmp = pcall(require, "cmp")
          if ok then
            cmp.setup.buffer({
              sources = {
                { name = "vim-dadbod-completion" },
                { name = "buffer" },
              },
            })
          end
        end,
      })
    end,
  },

  -- Text buffer based File Explorer
  {
    "stevearc/oil.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    lazy = false,
    opts = {
      default_file_explorer = true,
        columns = { "icon" },
        view_options = { show_hidden = false },
        float = { padding = 2, max_width = 90, max_height = 30, border = "rounded" },
        keymaps = {
        ["q"] = "actions.close",
        ["-"] = "actions.parent",
        ["_"] = "actions.open_cwd",
        ["g."] = "actions.toggle_hidden",
        ["<CR>"] = "actions.select",
        },
      },
    keys = {
      { "-", "<cmd>Oil<CR>", desc = "Open parent directory (Oil)" },
      { "<leader>e", "<cmd>Oil --float<CR>", desc = "Open Oil floating window" },
    },
  },

  -- Treesitter
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    lazy = false,
  },

  -- Auto-close delimiters
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function()
      require("nvim-autopairs").setup({})
      local cmp_autopairs = require("nvim-autopairs.completion.cmp")
      local cmp = require("cmp")
      cmp.event:on("confirm_done", cmp_autopairs.on_confirm_done())
    end,
  },

  -- Auto-close HTML/JSX tags
  {
    "windwp/nvim-ts-autotag",
    opts = {},
  },

  -- LSP Management (Mason + LSPConfig)
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      "williamboman/mason.nvim",
      "williamboman/mason-lspconfig.nvim",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      require("mason").setup({ ui = { border = "rounded" } })
      local mason_lspconfig = require("mason-lspconfig")
      local lspconfig = require("lspconfig")
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspConfig", {}),
        callback = function(ev)
          local opts = { buffer = ev.buf }
          vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
          vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
          vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
          vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
          vim.keymap.set("n", "[d", vim.diagnostic.goto_prev, opts)
          vim.keymap.set("n", "]d", vim.diagnostic.goto_next, opts)
        end,
      })

      mason_lspconfig.setup({
        ensure_installed = { "clangd", "pyright", "jdtls", "html", "ts_ls" },
        handlers = {
          function(server_name)
            lspconfig[server_name].setup({
              capabilities = capabilities,
            })
          end,
        },
      })
    end,
  },

  -- Autocompletion Engine
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "rafamadriz/friendly-snippets",
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")

      require("luasnip.loaders.from_vscode").lazy_load()

      cmp.setup({
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        window = {
          completion = cmp.config.window.bordered(),
          documentation = cmp.config.window.bordered(),
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<CR>"] = cmp.mapping.confirm({ select = true}),
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item()
            elseif luasnip.expand_or_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item()
            elseif luasnip.jumpable(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, { "i", "s" }),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },
          { name = "luasnip" },
          { name = "path" },
        }, {
          { name = "buffer" },
        }),
      })
    end,
  },
})

-- ==========================================================================
-- 4. Enable Native Treesitter Highlighting
-- ==========================================================================
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "c", "cpp", "python", "java", "lua", "html", "javascript" },
  callback = function()
    pcall(vim.treesitter.start)
  end,
})

-- ==========================================================================
-- 5. Auto-Create Parent Directories on Save
-- ==========================================================================
vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("AutoCreateDir", { clear = true }),
  callback = function(event)
    if event.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = (vim.uv or vim.loop).fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})


-- ==========================================================================
-- 5. Launch DBUI on opening a Database
-- ==========================================================================
vim.api.nvim_create_autocmd("BufReadPost", {
  pattern = { "*.db", "*.sqlite", "*.sqlite3" },
  callback = function(args)
    local path = vim.fn.fnamemodify(args.file, ":p")
    local name = vim.fn.fnamemodify(args.file, ":t:r")
    vim.g.dbs = vim.tbl_extend("force", vim.g.dbs or {}, {
      [name] = "sqlite:" .. path,
    })
    vim.schedule(function()
      vim.cmd("bwipeout! " .. args.buf)
      vim.cmd("DBUI")
    end)
  end,
})
