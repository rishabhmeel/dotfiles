-- ========================================================================== --
--                  1. CORE ENGINE OPTIONS & EXPERT IDE SETTINGS              --
-- ========================================================================== --
vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = "a"
vim.opt.termguicolors = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.clipboard = "unnamedplus"
vim.opt.updatetime = 100
vim.opt.signcolumn = "yes"
vim.opt.scrolloff = 8
vim.opt.cursorline = true
vim.opt.wrap = false
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.undofile = true  -- Persistent undo across sessions

-- ========================================================================== --
--                  2. BOOTSTRAP LAZY.NVIM                                    --
-- ========================================================================== --
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- ========================================================================== --
--                  3. PLUGIN STACK                                           --
-- ========================================================================== --
require("lazy").setup({
--    {
--  "supermaven-inc/supermaven-nvim",
--  event = "InsertEnter",
--  config = function()
--    require("supermaven-nvim").setup({
--    disable_inline_completion = false,
 --     disable_keymaps = false,
 --  })
  --end,
  --},
  -- ======================================================================== --
  -- COLORSCHEME LIBRARY                                                       --
  -- Tons of retro palettes + a modern set. Only the default theme loads at  --
  -- startup; the rest are lazy-loaded when :Theme selects them.              --
  -- ======================================================================== --

  -- Default / active theme
  {
    "olimorris/onedarkpro.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      options = {
        transparency = false,
        italic = true,
      },
    },
    config = function(_, opts)
      require("onedarkpro").setup(opts)
      vim.cmd.colorscheme("onedark")
    end,
  },

  -- =============================== RETRO ================================== --

  -- These are true zero-dependency built-in palettes / classic Vim looks.
  -- They make excellent "I am just here to code" themes.
  -- They do not need plugin entries below.
  { "ellisonleao/gruvbox.nvim",                    lazy = true },
  { "sainnhe/gruvbox-material",                    lazy = true },
  { "sainnhe/sonokai",                             lazy = true },
  { "NLKNguyen/papercolor-theme",                  lazy = true },
  { "lifepillar/vim-solarized8",                   lazy = true },
  { "bluz71/vim-moonfly-colors",                   lazy = true },
  { "bluz71/vim-nightfly-guicolors",               lazy = true },
  { "shaunsingh/nord.nvim",                        lazy = true },
  { "Mofiqul/dracula.nvim",                        lazy = true },
  { "navarasu/onedark.nvim",                       lazy = true },
  { "craftzdog/solarized-osaka.nvim",              lazy = true },
  { "nyoom-engineering/oxocarbon.nvim",            lazy = true },
  { "sainnhe/everforest",                           lazy = true },
  { "sainnhe/edge",                                lazy = true },

  -- ============================== MODERN ================================== --

  { "folke/tokyonight.nvim",                       lazy = true },
  { "catppuccin/nvim", name = "catppuccin",        lazy = true },
  { "rose-pine/neovim", name = "rose-pine",        lazy = true },
  { "rebelot/kanagawa.nvim",                       lazy = true },
  { "scottmckendry/cyberdream.nvim",               lazy = true },
  { "EdenEast/nightfox.nvim",                      lazy = true },
  { "projekt0n/github-nvim-theme",                 lazy = true },
  { "AlexvZyl/nordic.nvim",                        lazy = true },
  { "ribru17/bamboo.nvim",                         lazy = true },
  { "ficcdaf/ashen.nvim",                          lazy = true },
  { "comfysage/evergarden",                        lazy = true },
  { "maxmx03/fluoromachine.nvim",                  lazy = true },
  { "Mofiqul/vscode.nvim",                         lazy = true },
  { "loctvl842/monokai-pro.nvim",                  lazy = true },
  { "savq/melange-nvim",                           lazy = true },
  { "marko-cerovac/material.nvim",                 lazy = true },
  { "oxfist/night-owl.nvim",                       lazy = true },
  { "mcchrish/zenbones.nvim", lazy = true, dependencies = { "rktjmp/lush.nvim" } },

  -- ======================================================================== --
  -- TREESITTER                                                                --
  -- ======================================================================== --
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    lazy = false,
    config = function()
      vim.schedule(function()
      require("nvim-treesitter.config").setup({
        ensure_installed = {
          "c", "cpp", "bash", "python", "java",
          "html", "css", "javascript", "typescript",
          "rust", "lua", "markdown", "markdown_inline",
          "json", "yaml", "toml",
        },
        highlight = { enable = true },
        indent    = { enable = true },
        -- Incremental selection: expand selection by AST node with Enter/Backspace
        incremental_selection = {
          enable = true,
          keymaps = {
            init_selection   = "<Enter>",
            node_incremental = "<Enter>",
            node_decremental = "<Backspace>",
          },
        },
      })
      end)
    end,
  },
  { "nvim-treesitter/nvim-treesitter-context",   event = "VeryLazy", opts = { max_lines = 3 } },
  { "nvim-treesitter/nvim-treesitter-textobjects", event = "VeryLazy" }, -- NEW: select functions, classes as text objects

  -- ======================================================================== --
  -- LSP + MASON                                                               --
  -- ======================================================================== --
  {
    "williamboman/mason.nvim",
    opts = {},
  },
  {
    "williamboman/mason-lspconfig.nvim",
    dependencies = {
      "williamboman/mason.nvim",
      "neovim/nvim-lspconfig",
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function()
      local capabilities = require("cmp_nvim_lsp").default_capabilities()

      require("mason-lspconfig").setup({
        ensure_installed = {
          "clangd", "bashls", "pyright", "jdtls",
          "html", "cssls", "ts_ls", "rust_analyzer", "lua_ls",
        },
        -- This handler runs setup() for every installed server automatically
        handlers = {
          function(server)
            require("lspconfig")[server].setup({ capabilities = capabilities })
          end,
          -- Add this inside your handlers table
          ["clangd"] = function()
            require("lspconfig").clangd.setup({
            capabilities = capabilities,
            cmd = {
                "clangd",
                "--background-index",
                "--clang-tidy",
                "--std=c++23", -- This forces clangd to use the C++23 standard
            },
            })
            end,
          -- lua_ls needs extra config to understand Neovim's globals
          ["lua_ls"] = function()
            require("lspconfig").lua_ls.setup({
              capabilities = capabilities,
              settings = {
                Lua = {
                  diagnostics = { globals = { "vim" } },
                  workspace   = { checkThirdParty = false },
                  telemetry   = { enable = false },
                },
              },
            })
          end,
        },
      })
    end,
  },

  -- ======================================================================== --
  -- COMPLETION                                                                --
  -- ======================================================================== --
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "L3MON4D3/LuaSnip",
      "saadparwaiz1/cmp_luasnip",
      "rafamadriz/friendly-snippets",
    },
    config = function()
      local cmp     = require("cmp")
      local luasnip = require("luasnip")
      require("luasnip.loaders.from_vscode").lazy_load()

      cmp.setup({
        snippet = {
          expand = function(args) luasnip.lsp_expand(args.body) end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-e>"]     = cmp.mapping.abort(),
          ["<CR>"]      = cmp.mapping.confirm({ select = true }),
          ["<Tab>"]     = cmp.mapping.select_next_item(),
          ["<S-Tab>"]   = cmp.mapping.select_prev_item(),
          ["<C-d>"]     = cmp.mapping.scroll_docs(4),
          ["<C-u>"]     = cmp.mapping.scroll_docs(-4),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp" },   -- fixed: underscore not hyphen
          { name = "luasnip" },
          { name = "buffer" },
          { name = "path" },
        }),
        formatting = {
          format = function(_, item)
            -- Trim long completion labels
            local MAX = 40
            if #item.abbr > MAX then item.abbr = item.abbr:sub(1, MAX) .. "…" end
            return item
          end,
        },
      })
    end,
  },

  -- ======================================================================== --
  -- VISUAL & UI                                                               --
  -- ======================================================================== --
  { "karb94/neoscroll.nvim",          event = "VeryLazy", opts = { easing_function = "quadratic" } },
  { "lukas-reineke/indent-blankline.nvim", main = "ibl", event = "VeryLazy",
    opts = { scope = { enabled = true, show_start = true, show_end = false } } },
  { "folke/todo-comments.nvim",       dependencies = { "nvim-lua/plenary.nvim" }, event = "VeryLazy", opts = {} },
  { "HiPhish/rainbow-delimiters.nvim", event = "VeryLazy" },
  { "brenoprata10/nvim-highlight-colors", event = "VeryLazy", opts = { enable_tailwind = true } },
  { "mvllow/modes.nvim",              tag = "v0.2.1",
    opts = { colors = { copy = "#f9e2af", delete = "#f38ba8", insert = "#89b4fa", visual = "#cba6f7" }, line_opacity = 0.20 } },
  { "lewis6991/gitsigns.nvim",        opts = {} },
  { "Bekaboo/dropbar.nvim",           event = "VeryLazy" },
  {
    "folke/noice.nvim",
    event = "VeryLazy",
    dependencies = { "MunifTanjim/nui.nvim", "rcarriga/nvim-notify" },
    config = function()
      require("notify").setup({ background_colour = "#11111b" })
      require("noice").setup({
        presets = { bottom_search = true, command_palette = true, long_message_to_split = true },
      })
    end,
  },
  { "stevearc/dressing.nvim",         event = "VeryLazy", opts = {} },

  -- NEW: shows a pretty dashboard when you open nvim with no file
  {
    "nvimdev/dashboard-nvim",
    event = "VimEnter",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = {
  theme = "doom",
  config = {
    header = {
    },
    center={},

    week_header = { enable = true },
  },
}
  },

  -- NEW: shows pending keybinds in a popup when you pause mid-combo
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = { delay = 500 },
  },

  -- ======================================================================== --
  -- NAVIGATION & FILE MANAGEMENT                                             --
  -- ======================================================================== --
  { "nvim-tree/nvim-web-devicons" },
  { "nvim-tree/nvim-tree.lua",
    config = function() require("nvim-tree").setup({ view = { width = 30 } }) end },
  { "akinsho/bufferline.nvim",    version = "*",
    config = function() require("bufferline").setup() end },
  { "nvim-lualine/lualine.nvim",
    config = function() require("lualine").setup({ options = { theme = "auto" } }) end },
  { "nvim-telescope/telescope.nvim", branch = "master", dependencies = { "nvim-lua/plenary.nvim" } },
  { "stevearc/oil.nvim",          config = function() require("oil").setup() end },
  { "folke/flash.nvim",           event = "VeryLazy", opts = {} },
  { "folke/trouble.nvim",         opts = {}, cmd = "Trouble" },

  -- ======================================================================== --
  -- EDITING UTILITIES                                                        --
  -- ======================================================================== --
  { "windwp/nvim-autopairs",      event = "InsertEnter", opts = {} },
  { "windwp/nvim-ts-autotag",     opts = {} },
  { "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        python     = { "black" },
        javascript = { "prettier" },
        typescript = { "prettier" },
        html       = { "prettier" },
        css        = { "prettier" },
        rust       = { "rustfmt" },
        lua        = { "stylua" },
      },
    },
  },

  -- NEW: gc to comment out lines/motions/selections — works with any language
  {
    "numToStr/Comment.nvim",
    event = "VeryLazy",
    opts = {},
  },

  -- NEW: surrounds — add, change, delete brackets/quotes/tags around text objects
  -- e.g. ysiw" wraps word in quotes, cs"' changes " to ', ds" deletes surrounding "
  {
    "kylechui/nvim-surround",
    version = "*",
    event = "VeryLazy",
    opts = {},
  },

  -- ======================================================================== --
  -- TERMINAL                                                                 --
  -- ======================================================================== --
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    keys = { [[<C-\>]] },
    opts = {
      open_mapping  = [[<C-\>]],
      direction     = "float",
      shade_terminals = false,
      float_opts    = { border = "curved", winblend = 0 },
    },
  },

  -- ======================================================================== --
  -- DEBUGGER (DAP)                                                           --
  -- ======================================================================== --
  {
    "rcarriga/nvim-dap-ui",
    dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
    config = function()
      local dap, dapui = require("dap"), require("dapui")
      dapui.setup()
      dap.listeners.before.attach.dapui_config          = function() dapui.open() end
      dap.listeners.before.event_terminated.dapui_config = function() dapui.close() end
      dap.listeners.before.event_exited.dapui_config     = function() dapui.close() end
    end,
  },

  -- ======================================================================== --
  -- FUN                                                                      --
  -- ======================================================================== --
  { "Eandrju/cellular-automaton.nvim", cmd = "CellularAutomaton" },

}, {
  -- Lazy UI config
  ui = { border = "rounded" },
  performance = {
    rtp = {
      disabled_plugins = {
        "gzip", "tarPlugin", "tohtml", "tutor", "zipPlugin",
      },
    },
  },
})

-- ========================================================================== --
--                  4. KEYMAPS                                                 --
-- ========================================================================== --
local map = vim.keymap.set

-- File tree & navigation
map("n", "<leader>e",  "<CMD>NvimTreeToggle<CR>",  { desc = "Toggle file tree" })
map("n", "-",          "<CMD>Oil<CR>",              { desc = "Open oil directory editor" })

-- Telescope (wrapped in functions so they load lazily)
map("n", "<leader><leader>", function() require("telescope.builtin").find_files() end,  { desc = "Find files" })
map("n", "<leader>fg",       function() require("telescope.builtin").live_grep() end,   { desc = "Live grep" })
map("n", "<leader>fb",       function() require("telescope.builtin").buffers() end,     { desc = "List buffers" })
map("n", "<leader>fh",       function() require("telescope.builtin").help_tags() end,   { desc = "Search help" })
map("n", "<leader>fr",       function() require("telescope.builtin").oldfiles() end,    { desc = "Recent files" })

-- Trouble
map("n", "<leader>xx", "<CMD>Trouble diagnostics toggle<CR>", { desc = "Toggle diagnostics" })
map("n", "<leader>xb", "<CMD>Trouble diagnostics toggle filter.buf=0<CR>", { desc = "Buffer diagnostics" })

-- Formatting
map({ "n", "v" }, "<leader>f", function()
  require("conform").format({ async = true, lsp_fallback = true })
end, { desc = "Format buffer" })

-- DAP
map("n", "<leader>db", function() require("dap").toggle_breakpoint() end, { desc = "DAP: toggle breakpoint" })
map("n", "<leader>dc", function() require("dap").continue() end,          { desc = "DAP: continue" })
map("n", "<leader>di", function() require("dap").step_into() end,         { desc = "DAP: step into" })
map("n", "<leader>do", function() require("dap").step_over() end,         { desc = "DAP: step over" })

-- Buffer navigation
map("n", "<S-l>", "<CMD>bnext<CR>",     { desc = "Next buffer" })
map("n", "<S-h>", "<CMD>bprevious<CR>", { desc = "Prev buffer" })
map("n", "<leader>bd", "<CMD>bdelete<CR>", { desc = "Delete buffer" })

-- Window navigation (faster than <C-w>hjkl)
map("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Move to lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Move to upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })

-- Move lines up/down in visual mode
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })

-- Keep cursor centered when jumping
map("n", "<C-d>", "<C-d>zz", { desc = "Scroll down centered" })
map("n", "<C-u>", "<C-u>zz", { desc = "Scroll up centered" })
map("n", "n",     "nzzzv",   { desc = "Next search result centered" })
map("n", "N",     "Nzzzv",   { desc = "Prev search result centered" })

-- Paste without losing register
map("x", "<leader>p", [["_dP]], { desc = "Paste without overwriting register" })

-- Clear search highlight
map("n", "<Esc>", "<CMD>nohlsearch<CR>", { desc = "Clear search highlight" })

-- Fun
map("n", "<leader>fml", "<CMD>CellularAutomaton make_it_rain<CR>", { desc = "Make it rain" })

-- ========================================================================== --
--                  5. THEME SYSTEM + AUTOCOMMANDS                            --
-- ========================================================================== --
local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Fully opaque Neovim UI. This removes the transparency behavior from the
-- original config while still letting each colorscheme keep its own colors.
vim.opt.winblend = 0
vim.opt.pumblend = 0

-- These are deliberately custom palettes rather than modern themes with
-- "retro" names. They are modeled after the visual language of 1990s/2000s
-- IDEs and terminals: blue DOS screens, grey Win32 chrome, CRT phosphor,
-- Geany/GTK-era editors, Visual Studio 6/2008, Borland, etc.
local vintage_palettes = {
  {
    name = "Turbo C++",
    desc = "DOS blue IDE / white text / cyan keywords",
    bg = "#0000aa", fg = "#ffffff", comment = "#00aaaa",
    keyword = "#ffff55", type = "#55ffff", func = "#ffffff",
    string = "#ffffff", number = "#55ffff", constant = "#ffffff",
    operator = "#ffffff", special = "#55ffff", cursor = "#ffffff",
    cursorfg = "#0000aa", selection = "#5555ff",
  },
  {
    name = "Turbo Vision",
    desc = "Blue DOS panels with bright ANSI accents",
    bg = "#0000aa", fg = "#ffffff", comment = "#00aaaa",
    keyword = "#ffff00", type = "#00ffff", func = "#ffffff",
    string = "#ffffff", number = "#00ffff", constant = "#ffff00",
    operator = "#ffffff", special = "#00ffff", cursor = "#ffff00",
    cursorfg = "#0000aa", selection = "#0000ff",
  },
  {
    name = "Borland C++ 5",
    desc = "Classic Borland blue editor",
    bg = "#000080", fg = "#c0c0c0", comment = "#00c0c0",
    keyword = "#ffff00", type = "#00ffff", func = "#ffffff",
    string = "#ffffff", number = "#00ffff", constant = "#ffff00",
    operator = "#c0c0c0", special = "#00ffff", cursor = "#ffffff",
    cursorfg = "#000080", selection = "#0000c0",
  },
  {
    name = "Borland C++ Builder",
    desc = "Early Win32 IDE grey + navy",
    bg = "#c0c0c0", fg = "#000000", comment = "#008080",
    keyword = "#000080", type = "#800080", func = "#000000",
    string = "#800000", number = "#000080", constant = "#800080",
    operator = "#000000", special = "#008000", cursor = "#000080",
    cursorfg = "#ffffff", selection = "#000080",
  },
  {
    name = "Visual Studio 6",
    desc = "Classic MSVC blue/grey workstation",
    bg = "#ffffff", fg = "#000000", comment = "#008000",
    keyword = "#0000ff", type = "#008080", func = "#000000",
    string = "#800000", number = "#0000ff", constant = "#800080",
    operator = "#000000", special = "#800080", cursor = "#000000",
    cursorfg = "#ffffff", selection = "#000080",
  },
  {
    name = "Visual Studio 2008",
    desc = "Early Visual Studio dark-blue chrome",
    bg = "#ffffff", fg = "#000000", comment = "#008000",
    keyword = "#0000ff", type = "#2b91af", func = "#000000",
    string = "#a31515", number = "#098658", constant = "#800080",
    operator = "#000000", special = "#800000", cursor = "#000000",
    cursorfg = "#ffffff", selection = "#316ac5",
  },
  {
    name = "Geany Classic",
    desc = "GTK-era Geany: plain, blue, compact",
    bg = "#f5f5f5", fg = "#202020", comment = "#777777",
    keyword = "#0000aa", type = "#008080", func = "#000000",
    string = "#aa0000", number = "#aa00aa", constant = "#0000aa",
    operator = "#202020", special = "#008080", cursor = "#202020",
    cursorfg = "#ffffff", selection = "#316ac5",
  },
  {
    name = "Dev-C++",
    desc = "Bloodshed Dev-C++ era blue/grey",
    bg = "#ffffff", fg = "#000000", comment = "#008000",
    keyword = "#0000ff", type = "#008080", func = "#000080",
    string = "#800000", number = "#800080", constant = "#000080",
    operator = "#000000", special = "#800080", cursor = "#000000",
    cursorfg = "#ffffff", selection = "#316ac5",
  },
  {
    name = "Code::Blocks Classic",
    desc = "Classic Win32 C++ IDE aesthetic",
    bg = "#ffffff", fg = "#202020", comment = "#008000",
    keyword = "#0000ff", type = "#008080", func = "#000080",
    string = "#a31515", number = "#800080", constant = "#000080",
    operator = "#202020", special = "#800080", cursor = "#000000",
    cursorfg = "#ffffff", selection = "#3399ff",
  },
  {
    name = "Eclipse 3.x",
    desc = "2000s Java IDE light editor",
    bg = "#ffffff", fg = "#333333", comment = "#3f7f5f",
    keyword = "#7f0055", type = "#0000c0", func = "#000000",
    string = "#2a00ff", number = "#000000", constant = "#990000",
    operator = "#333333", special = "#7f007f", cursor = "#000000",
    cursorfg = "#ffffff", selection = "#c0d6ff",
  },
  {
    name = "NetBeans 6",
    desc = "Classic Java/NetBeans blue selection",
    bg = "#ffffff", fg = "#000000", comment = "#969696",
    keyword = "#0000cc", type = "#2e6da4", func = "#000000",
    string = "#008000", number = "#0000ff", constant = "#800080",
    operator = "#000000", special = "#800080", cursor = "#000000",
    cursorfg = "#ffffff", selection = "#b8cfe5",
  },
  {
    name = "QBasic",
    desc = "Bright blue QBasic-era screen",
    bg = "#0000aa", fg = "#ffffff", comment = "#00aaaa",
    keyword = "#ffff00", type = "#ffffff", func = "#ffffff",
    string = "#ffffff", number = "#ffffff", constant = "#ffff00",
    operator = "#ffffff", special = "#00ffff", cursor = "#ffffff",
    cursorfg = "#0000aa", selection = "#000080",
  },
  {
    name = "DOS VGA",
    desc = "16-color IBM PC / DOS editor",
    bg = "#000000", fg = "#aaaaaa", comment = "#555555",
    keyword = "#55ffff", type = "#55ff55", func = "#ffffff",
    string = "#ffff55", number = "#ff55ff", constant = "#55ffff",
    operator = "#aaaaaa", special = "#ff5555", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#555555",
  },
  {
    name = "Amber CRT",
    desc = "Amber monochrome phosphor terminal",
    bg = "#120900", fg = "#ffb000", comment = "#9a6b00",
    keyword = "#ffd35a", type = "#ffb000", func = "#ffe6a3",
    string = "#ffcc55", number = "#ffd35a", constant = "#ffb000",
    operator = "#ffb000", special = "#ff8c00", cursor = "#ffb000",
    cursorfg = "#120900", selection = "#5a3b00",
  },
  {
    name = "Green Phosphor",
    desc = "Old CRT green-screen terminal",
    bg = "#001000", fg = "#33ff66", comment = "#168a38",
    keyword = "#66ff99", type = "#33ffcc", func = "#aaffbb",
    string = "#66ff66", number = "#99ff99", constant = "#33ffcc",
    operator = "#33ff66", special = "#00ffaa", cursor = "#33ff66",
    cursorfg = "#001000", selection = "#064d1c",
  },

  -- BLACK RETRO PACK: old-school software aesthetics, but with a genuinely
  -- black editor background instead of the usual DOS blue / white canvas.
  {
    name = "Midnight DOS", desc = "DOS-era palette on true black",
    bg = "#000000", fg = "#c0c0c0", comment = "#606060",
    keyword = "#ffff55", type = "#55ffff", func = "#ffffff",
    string = "#55ff55", number = "#55ffff", constant = "#ff55ff",
    operator = "#c0c0c0", special = "#ff5555", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#303030",
  },
  {
    name = "Black CRT", desc = "Near-black CRT with soft phosphor colors",
    bg = "#030303", fg = "#d0d0d0", comment = "#666666",
    keyword = "#ffd75f", type = "#5fd7ff", func = "#ffffff",
    string = "#87d787", number = "#d787ff", constant = "#ffaf5f",
    operator = "#bcbcbc", special = "#ff5f5f", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#252525",
  },
  {
    name = "Win95 Night", desc = "Win95/98 coding colors rebuilt for black",
    bg = "#000000", fg = "#c0c0c0", comment = "#008000",
    keyword = "#569cd6", type = "#4ec9b0", func = "#dcdcdc",
    string = "#ce9178", number = "#b5cea8", constant = "#d7ba7d",
    operator = "#c0c0c0", special = "#c586c0", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#303030",
  },
  {
    name = "VS6 Black", desc = "Visual Studio 6 syntax on black",
    bg = "#000000", fg = "#c0c0c0", comment = "#00a000",
    keyword = "#569cd6", type = "#4ec9b0", func = "#dcdcdc",
    string = "#ce9178", number = "#b5cea8", constant = "#c586c0",
    operator = "#c0c0c0", special = "#d7ba7d", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#1f3b4d",
  },
  {
    name = "VS2008 Black", desc = "Visual Studio 2008-era colors, darkened",
    bg = "#050505", fg = "#d4d4d4", comment = "#6a9955",
    keyword = "#569cd6", type = "#4ec9b0", func = "#dcdcdc",
    string = "#d69d85", number = "#b5cea8", constant = "#b4a7d6",
    operator = "#d4d4d4", special = "#c586c0", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#263238",
  },
  {
    name = "Geany Dark Classic", desc = "Geany-style compact editor on black",
    bg = "#000000", fg = "#c8c8c8", comment = "#6f8f6f",
    keyword = "#729ece", type = "#6bb7b7", func = "#e0e0e0",
    string = "#d18b70", number = "#c49ac9", constant = "#9db7d5",
    operator = "#c8c8c8", special = "#b98ad9", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#252525",
  },
  {
    name = "Dev-C++ Black", desc = "Bloodshed-era C++ colors on black",
    bg = "#000000", fg = "#c0c0c0", comment = "#00a000",
    keyword = "#8080ff", type = "#00aaaa", func = "#ffffff",
    string = "#ff8080", number = "#c080ff", constant = "#8080ff",
    operator = "#c0c0c0", special = "#c080c0", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#303050",
  },
  {
    name = "CodeBlocks Black", desc = "Code::Blocks-era IDE, black background",
    bg = "#000000", fg = "#d0d0d0", comment = "#5f875f",
    keyword = "#5f87ff", type = "#5fd7d7", func = "#ffffff",
    string = "#d78787", number = "#af87d7", constant = "#87afd7",
    operator = "#d0d0d0", special = "#d787af", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#303030",
  },
  {
    name = "Eclipse Dark 3.x", desc = "2000s Eclipse syntax, stripped onto black",
    bg = "#000000", fg = "#d0d0d0", comment = "#5f875f",
    keyword = "#ff5faf", type = "#5f87ff", func = "#ffffff",
    string = "#87afff", number = "#d7d7d7", constant = "#d75f5f",
    operator = "#d0d0d0", special = "#d75fd7", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#303040",
  },
  {
    name = "NetBeans Black", desc = "Classic NetBeans syntax on black",
    bg = "#000000", fg = "#d0d0d0", comment = "#6f6f6f",
    keyword = "#5f87ff", type = "#5fafaf", func = "#ffffff",
    string = "#5faf5f", number = "#5fafff", constant = "#af87d7",
    operator = "#d0d0d0", special = "#af87af", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#303030",
  },
  {
    name = "Borland Black", desc = "Borland syntax without the blue screen",
    bg = "#000000", fg = "#c0c0c0", comment = "#00a0a0",
    keyword = "#ffff00", type = "#00ffff", func = "#ffffff",
    string = "#ffffff", number = "#00ffff", constant = "#ffff00",
    operator = "#c0c0c0", special = "#ff80ff", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#303030",
  },
  {
    name = "ANSI Black", desc = "16-color terminal palette, black base",
    bg = "#000000", fg = "#aaaaaa", comment = "#555555",
    keyword = "#ffff55", type = "#55ffff", func = "#ffffff",
    string = "#55ff55", number = "#ff55ff", constant = "#55ffff",
    operator = "#aaaaaa", special = "#ff5555", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#303030",
  },
  {
    name = "Monochrome Black", desc = "Old terminal, almost no color",
    bg = "#000000", fg = "#bcbcbc", comment = "#555555",
    keyword = "#ffffff", type = "#bcbcbc", func = "#ffffff",
    string = "#d0d0d0", number = "#a8a8a8", constant = "#ffffff",
    operator = "#bcbcbc", special = "#d0d0d0", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#303030",
  },
  {
    name = "Slate CRT", desc = "Black CRT with muted blue-grey syntax",
    bg = "#05070a", fg = "#b8c0cc", comment = "#56606b",
    keyword = "#82aaff", type = "#7fdbca", func = "#d6deeb",
    string = "#c3e88d", number = "#f78c6c", constant = "#c792ea",
    operator = "#b8c0cc", special = "#ff5370", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#202832",
  },
  {
    name = "DOS Black", desc = "Minimal DOS editor with black screen",
    bg = "#000000", fg = "#c0c0c0", comment = "#008080",
    keyword = "#ffff00", type = "#00ffff", func = "#ffffff",
    string = "#ffffff", number = "#00ffff", constant = "#ffff00",
    operator = "#c0c0c0", special = "#ff00ff", cursor = "#ffffff",
    cursorfg = "#000000", selection = "#404040",
  },
}

local themes = {
  -- Built-in palettes: no download, instant, wonderfully old-school.
  { name = "Turbo C++", scheme = "__vintage_0", group = "RETRO", desc = "DOS blue IDE / white text / cyan keywords", vintage = true },
  { name = "Turbo Vision", scheme = "__vintage_1", group = "RETRO", desc = "Blue DOS panels with bright ANSI accents", vintage = true },
  { name = "Borland C++ 5", scheme = "__vintage_2", group = "RETRO", desc = "Classic Borland blue editor", vintage = true },
  { name = "Borland C++ Builder", scheme = "__vintage_3", group = "RETRO", desc = "Early Win32 IDE grey + navy", vintage = true },
  { name = "Visual Studio 6", scheme = "__vintage_4", group = "RETRO", desc = "Classic MSVC blue/grey workstation", vintage = true },
  { name = "Visual Studio 2008", scheme = "__vintage_5", group = "RETRO", desc = "Early Visual Studio dark-blue chrome", vintage = true },
  { name = "Geany Classic", scheme = "__vintage_6", group = "RETRO", desc = "GTK-era Geany: plain, blue, compact", vintage = true },
  { name = "Dev-C++", scheme = "__vintage_7", group = "RETRO", desc = "Bloodshed Dev-C++ era blue/grey", vintage = true },
  { name = "Code::Blocks Classic", scheme = "__vintage_8", group = "RETRO", desc = "Classic Win32 C++ IDE aesthetic", vintage = true },
  { name = "Eclipse 3.x", scheme = "__vintage_9", group = "RETRO", desc = "2000s Java IDE light editor", vintage = true },
  { name = "NetBeans 6", scheme = "__vintage_10", group = "RETRO", desc = "Classic Java/NetBeans blue selection", vintage = true },
  { name = "QBasic", scheme = "__vintage_11", group = "RETRO", desc = "Bright blue QBasic-era screen", vintage = true },
  { name = "DOS VGA", scheme = "__vintage_12", group = "RETRO", desc = "16-color IBM PC / DOS editor", vintage = true },
  { name = "Amber CRT", scheme = "__vintage_13", group = "RETRO", desc = "Amber monochrome phosphor terminal", vintage = true },
  { name = "Green Phosphor", scheme = "__vintage_14", group = "RETRO", desc = "Old CRT green-screen terminal", vintage = true },
  { name = "Midnight DOS", scheme = "__vintage_15", group = "RETRO", desc = "DOS-era palette on true black", vintage = true },
  { name = "Black CRT", scheme = "__vintage_16", group = "RETRO", desc = "Near-black CRT with soft phosphor colors", vintage = true },
  { name = "Win95 Night", scheme = "__vintage_17", group = "RETRO", desc = "Win95/98 coding colors rebuilt for black", vintage = true },
  { name = "VS6 Black", scheme = "__vintage_18", group = "RETRO", desc = "Visual Studio 6 syntax on black", vintage = true },
  { name = "VS2008 Black", scheme = "__vintage_19", group = "RETRO", desc = "Visual Studio 2008-era colors, darkened", vintage = true },
  { name = "Geany Dark Classic", scheme = "__vintage_20", group = "RETRO", desc = "Geany-style compact editor on black", vintage = true },
  { name = "Dev-C++ Black", scheme = "__vintage_21", group = "RETRO", desc = "Bloodshed-era C++ colors on black", vintage = true },
  { name = "CodeBlocks Black", scheme = "__vintage_22", group = "RETRO", desc = "Code::Blocks-era IDE, black background", vintage = true },
  { name = "Eclipse Dark 3.x", scheme = "__vintage_23", group = "RETRO", desc = "2000s Eclipse syntax, stripped onto black", vintage = true },
  { name = "NetBeans Black", scheme = "__vintage_24", group = "RETRO", desc = "Classic NetBeans syntax on black", vintage = true },
  { name = "Borland Black", scheme = "__vintage_25", group = "RETRO", desc = "Borland syntax without the blue screen", vintage = true },
  { name = "ANSI Black", scheme = "__vintage_26", group = "RETRO", desc = "16-color terminal palette, black base", vintage = true },
  { name = "Monochrome Black", scheme = "__vintage_27", group = "RETRO", desc = "Old terminal, almost no color", vintage = true },
  { name = "Slate CRT", scheme = "__vintage_28", group = "RETRO", desc = "Black CRT with muted blue-grey syntax", vintage = true },
  { name = "DOS Black", scheme = "__vintage_29", group = "RETRO", desc = "Minimal DOS editor with black screen", vintage = true },
  { name = "Retrobox",         scheme = "retrobox",              group = "RETRO",  desc = "Modernized retro terminal" },
  { name = "Habamax",          scheme = "habamax",               group = "RETRO",  desc = "Classic Vim dark" },
  { name = "Murphy",           scheme = "murphy",                group = "RETRO",  desc = "High-contrast terminal" },
  { name = "Desert",           scheme = "desert",                group = "RETRO",  desc = "Warm classic terminal" },
  { name = "Evening",          scheme = "evening",               group = "RETRO",  desc = "Very dark classic Vim" },
  { name = "Pablo",            scheme = "pablo",                 group = "RETRO",  desc = "Old-school minimal" },

  { name = "Gruvbox",          scheme = "gruvbox",               group = "RETRO",  desc = "Warm brown / orange retro" },
  { name = "Gruvbox Material", scheme = "gruvbox-material",      group = "RETRO",  desc = "Material Gruvbox" },
  { name = "Sonokai",          scheme = "sonokai",               group = "RETRO",  desc = "Neon retro contrast" },
  { name = "PaperColor",       scheme = "PaperColor",            group = "RETRO",  desc = "Paper / classic editor" },
  { name = "Solarized8",       scheme = "solarized8",            group = "RETRO",  desc = "Original Solarized feel" },
  { name = "Moonfly",          scheme = "moonfly",               group = "RETRO",  desc = "Deep-blue terminal" },
  { name = "Nightfly",         scheme = "nightfly",              group = "RETRO",  desc = "Blue CRT-ish night" },
  { name = "Nord",             scheme = "nord",                  group = "RETRO",  desc = "Muted old-workstation" },
  { name = "Dracula",          scheme = "dracula",               group = "RETRO",  desc = "Classic purple hacker look" },
  { name = "OneDark",          scheme = "onedark",               group = "RETRO",  desc = "Atom-era classic" },
  { name = "Solarized Osaka",  scheme = "solarized-osaka",       group = "RETRO",  desc = "Solarized, modern port" },
  { name = "Oxocarbon",        scheme = "oxocarbon",             group = "RETRO",  desc = "IBM/Carbon-inspired" },
  { name = "Everforest",       scheme = "everforest",             group = "RETRO",  desc = "Soft green workstation" },
  { name = "Edge",             scheme = "edge",                   group = "RETRO",  desc = "Muted retro-modern hybrid" },

  -- Modern / polished / intentionally more contemporary.
  { name = "Tokyo Night",      scheme = "tokyonight-night",      group = "MODERN", desc = "Deep blue modern IDE" },
  { name = "Tokyo Storm",      scheme = "tokyonight-storm",      group = "MODERN", desc = "Softer blue modern IDE" },
  { name = "Tokyo Moon",       scheme = "tokyonight-moon",       group = "MODERN", desc = "Purple-blue modern" },
  { name = "Catppuccin Mocha", scheme = "catppuccin-mocha",      group = "MODERN", desc = "Soft modern pastel" },
  { name = "Catppuccin Macchiato", scheme = "catppuccin-macchiato", group = "MODERN", desc = "Rich modern pastel" },
  { name = "Rose Pine",        scheme = "rose-pine",             group = "MODERN", desc = "Warm muted modern" },
  { name = "Kanagawa Wave",    scheme = "kanagawa-wave",         group = "MODERN", desc = "Japanese-print inspired" },
  { name = "Kanagawa Dragon",  scheme = "kanagawa-dragon",       group = "MODERN", desc = "Darker Kanagawa" },
  { name = "Cyberdream",       scheme = "cyberdream",             group = "MODERN", desc = "Neon cyberpunk" },
  { name = "Nightfox",         scheme = "nightfox",               group = "MODERN", desc = "Polished dark" },
  { name = "Github Dark",      scheme = "github_dark_default",    group = "MODERN", desc = "GitHub dark" },
  { name = "Nordic",           scheme = "nordic",                 group = "MODERN", desc = "Minimal frosted modern" },
  { name = "Bamboo",           scheme = "bamboo",                 group = "MODERN", desc = "Calm green modern" },
  { name = "Ashen",            scheme = "ashen",                  group = "MODERN", desc = "Muted monochrome" },
  { name = "Evergarden",       scheme = "evergarden",             group = "MODERN", desc = "Soft nature palette" },
  { name = "Fluoromachine",    scheme = "fluoromachine",          group = "MODERN", desc = "Electric synthwave" },
  { name = "VS Code",          scheme = "vscode",                 group = "MODERN", desc = "VS Code-like" },
  { name = "Monokai Pro",      scheme = "monokai-pro",            group = "MODERN", desc = "Polished Monokai" },
  { name = "Melange",          scheme = "melange",                group = "MODERN", desc = "Warm restrained" },
  { name = "Material",         scheme = "material",               group = "MODERN", desc = "Material Design" },
  { name = "Night Owl",        scheme = "night-owl",              group = "MODERN", desc = "Readable blue" },
  { name = "Zenbones",         scheme = "zenbones",               group = "MODERN", desc = "Ultra-clean minimal" },
}

local function reapply_ui()
  -- Indent guides
  vim.api.nvim_set_hl(0, "IblIndent", {
    fg = "#2a2b3d",
  })

  vim.api.nvim_set_hl(0, "IblScope", {
    fg = "#ff007c",
    bold = true,
  })

  -- Italic comments → Kitty will use italic_font
  for _, group in ipairs({
    "Comment",
    "@comment",
    "@comment.documentation",
  }) do
    local current = vim.api.nvim_get_hl(0, {
      name = group,
      link = false,
    })

    current.italic = true

    vim.api.nvim_set_hl(0, group, current)
  end
end

local function apply_vintage(p)
  vim.cmd("highlight clear")
  if vim.fn.exists("syntax_on") == 1 then
    vim.cmd("syntax reset")
  end
  vim.g.colors_name = p.name:gsub("%s+", "_"):lower()

  local groups = {
    Normal      = { fg = p.fg, bg = p.bg },
    NormalNC    = { fg = p.fg, bg = p.bg },
    SignColumn  = { fg = p.fg, bg = p.bg },
    EndOfBuffer = { fg = p.comment, bg = p.bg },
    LineNr      = { fg = p.comment, bg = p.bg },
    CursorLine  = { bg = p.bg },
    Cursor      = { fg = p.cursorfg, bg = p.cursor },
    Visual      = { fg = p.fg, bg = p.selection },
    Search      = { fg = p.cursorfg, bg = p.cursor },
    IncSearch   = { fg = p.cursorfg, bg = p.cursor },
    Pmenu       = { fg = p.fg, bg = p.bg },
    PmenuSel    = { fg = p.cursorfg, bg = p.selection },
    StatusLine  = { fg = p.cursorfg, bg = p.fg },
    StatusLineNC= { fg = p.comment, bg = p.bg },
    Comment     = { fg = p.comment, italic = true },
    Constant    = { fg = p.constant },
    String      = { fg = p.string },
    Character   = { fg = p.string },
    Number      = { fg = p.number },
    Boolean     = { fg = p.constant },
    Float       = { fg = p.number },
    Identifier  = { fg = p.fg },
    Function    = { fg = p.func, bold = true },
    Statement   = { fg = p.keyword, bold = true },
    Conditional = { fg = p.keyword, bold = true },
    Repeat      = { fg = p.keyword, bold = true },
    Label       = { fg = p.keyword },
    Operator    = { fg = p.operator },
    Keyword     = { fg = p.keyword, bold = true },
    Exception   = { fg = p.keyword },
    Type        = { fg = p.type, bold = true },
    StorageClass= { fg = p.type },
    Structure   = { fg = p.type },
    Typedef     = { fg = p.type },
    PreProc     = { fg = p.special },
    Include     = { fg = p.special },
    Define      = { fg = p.special },
    Macro       = { fg = p.special },
    Special     = { fg = p.special },
    SpecialChar = { fg = p.special },
    Delimiter   = { fg = p.operator },
    Todo        = { fg = p.cursorfg, bg = p.cursor, bold = true },
    Error       = { fg = p.cursorfg, bg = "#aa0000", bold = true },
    ErrorMsg    = { fg = p.cursorfg, bg = "#aa0000", bold = true },
    WarningMsg  = { fg = p.cursorfg, bg = "#aa5500", bold = true },
    Directory   = { fg = p.type, bold = true },
    Title       = { fg = p.func, bold = true },
    MatchParen  = { fg = p.cursorfg, bg = p.cursor, bold = true },
    Folded      = { fg = p.comment, bg = p.bg },
    FoldColumn  = { fg = p.comment, bg = p.bg },
    VertSplit   = { fg = p.comment, bg = p.bg },
    NonText     = { fg = p.comment, bg = p.bg },
  }

  for group, opts in pairs(groups) do
    vim.api.nvim_set_hl(0, group, opts)
  end

  -- Treesitter captures. These make the vintage themes feel like actual
  -- syntax-highlighted IDEs rather than just recolored Vim chrome.
  local captures = {
    ["@comment"] = { fg = p.comment, italic = true },
    ["@keyword"] = { fg = p.keyword, bold = true },
    ["@keyword.function"] = { fg = p.keyword, bold = true },
    ["@type"] = { fg = p.type, bold = true },
    ["@type.builtin"] = { fg = p.type, bold = true },
    ["@function"] = { fg = p.func, bold = true },
    ["@function.call"] = { fg = p.func },
    ["@string"] = { fg = p.string },
    ["@number"] = { fg = p.number },
    ["@constant"] = { fg = p.constant },
    ["@constant.builtin"] = { fg = p.constant },
    ["@operator"] = { fg = p.operator },
    ["@punctuation.delimiter"] = { fg = p.operator },
    ["@punctuation.bracket"] = { fg = p.operator },
  }

  for group, opts in pairs(captures) do
    vim.api.nvim_set_hl(0, group, opts)
  end
end

local theme_state_file = vim.fn.stdpath("state") .. "/selected-theme"

local function save_theme(theme)
  local ok, err = pcall(function()
    vim.fn.mkdir(vim.fn.stdpath("state"), "p")
    vim.fn.writefile({ theme.name }, theme_state_file)
  end)

  if not ok then
    vim.notify("Could not save theme: " .. tostring(err), vim.log.levels.WARN)
  end
end

local function apply_theme(theme, persist)
  if theme.vintage then
    local idx = tonumber(theme.scheme:match("__vintage_(%d+)"))
    local palette = idx and vintage_palettes[idx + 1]
    if not palette then
      vim.notify("Vintage theme data missing: " .. theme.name, vim.log.levels.ERROR)
      return
    end

    apply_vintage(palette)
    reapply_ui()
    if persist ~= false then
      save_theme(theme)
    end
    vim.notify("Theme: " .. theme.name, vim.log.levels.INFO)
    return true
  end

  local ok, err = pcall(vim.cmd.colorscheme, theme.scheme)
  if not ok then
    vim.notify(
      ("Theme '%s' failed to load: %s"):format(theme.name, err),
      vim.log.levels.ERROR
    )
    return
  end

  reapply_ui()
  if persist ~= false then
    save_theme(theme)
  end
  vim.notify("Theme: " .. theme.name, vim.log.levels.INFO)
  return true
end

local function restore_saved_theme()
  if vim.fn.filereadable(theme_state_file) ~= 1 then
    return
  end

  local saved = vim.fn.readfile(theme_state_file)[1]
  if not saved or saved == "" then
    return
  end

  for _, theme in ipairs(themes) do
    if theme.name == saved then
      apply_theme(theme, false)
      return
    end
  end

  -- If a theme was removed from the config, leave the normal startup theme
  -- alone rather than creating an endless error loop.
  vim.notify("Saved theme no longer exists: " .. saved, vim.log.levels.WARN)
end

local function theme_picker(filter_group)
  local choices = {}

  for _, theme in ipairs(themes) do
    if not filter_group or theme.group == filter_group then
      choices[#choices + 1] = theme
    end
  end

  table.sort(choices, function(a, b)
    if a.vintage ~= b.vintage then
      return a.vintage == true
    end
    return a.name < b.name
  end)

  vim.ui.select(choices, {
    prompt = filter_group and (filter_group .. " themes") or "Neovim themes",
    format_item = function(item)
      return ("%-28s  %s"):format(item.name, item.desc)
    end,
  }, function(choice)
    if choice then
      apply_theme(choice)
    end
  end)
end

vim.api.nvim_create_user_command("Theme", function()
  theme_picker(nil)
end, { desc = "Pick a colorscheme" })

vim.api.nvim_create_user_command("ThemeRetro", function()
  theme_picker("RETRO")
end, { desc = "Pick a retro colorscheme" })

vim.api.nvim_create_user_command("ThemeModern", function()
  theme_picker("MODERN")
end, { desc = "Pick a modern colorscheme" })

map("n", "<leader>ut", "<CMD>Theme<CR>", { desc = "UI: choose theme" })
map("n", "<leader>ur", "<CMD>ThemeRetro<CR>", { desc = "UI: retro themes" })
map("n", "<leader>um", "<CMD>ThemeModern<CR>", { desc = "UI: modern themes" })

autocmd("ColorScheme", {
  group = augroup("theme-ui", { clear = true }),
  pattern = "*",
  callback = reapply_ui,
})

-- Restore the last theme after all theme definitions are available.
-- The selected theme is stored outside init.lua, so changing themes does not
-- rewrite this config file.
restore_saved_theme()

-- Flash highlight on yank
autocmd("TextYankPost", {
  group    = augroup("yank-highlight", { clear = true }),
  callback = function() vim.highlight.on_yank({ higroup = "IncSearch", timeout = 120 }) end,
})

-- ========================================================================== --
--                  6. LSP ATTACH: KEYMAPS & SEMANTIC HIGHLIGHTS              --
-- ========================================================================== --
autocmd("LspAttach", {
  group    = augroup("lsp-attach", { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    local opts   = { buffer = args.buf }

    -- LSP keymaps (only active when an LSP is attached)
    map("n", "gd",         vim.lsp.buf.definition,                                          opts)
    map("n", "gD",         vim.lsp.buf.declaration,                                         opts)
    map("n", "gr",         function() require("telescope.builtin").lsp_references() end,    opts)
    map("n", "gi",         function() require("telescope.builtin").lsp_implementations() end, opts)
    map("n", "K",          vim.lsp.buf.hover,                                                opts)
    map("n", "<leader>rn", vim.lsp.buf.rename,                                               opts)
    map("n", "<leader>ca", vim.lsp.buf.code_action,                                          opts)
    map("n", "<leader>ds", function() require("telescope.builtin").lsp_document_symbols() end, opts)
    map("n", "[d",         vim.diagnostic.goto_prev,                                         opts)
    map("n", "]d",         vim.diagnostic.goto_next,                                         opts)

    -- Neon semantic highlight overrides
    vim.api.nvim_set_hl(0, "@lsp.type.variable",  { fg = "#c0caf5" })
    vim.api.nvim_set_hl(0, "@lsp.type.parameter", { fg = "#ff9e64", italic = true })
    vim.api.nvim_set_hl(0, "@lsp.type.function",  { fg = "#7aa2f7", bold = true })
    vim.api.nvim_set_hl(0, "@lsp.type.method",    { fg = "#7abc6f", bold = true })
    vim.api.nvim_set_hl(0, "@lsp.type.macro",     { fg = "#bb9af7" })

    -- Highlight references of symbol under cursor
    if client and client.server_capabilities.documentHighlightProvider then
      local hl_group = augroup("lsp-highlight-" .. args.buf, { clear = true })
      autocmd({ "CursorHold", "CursorHoldI" }, {
        group    = hl_group,
        buffer   = args.buf,
        callback = vim.lsp.buf.document_highlight,
      })
      autocmd("CursorMoved", {
        group    = hl_group,
        buffer   = args.buf,
        callback = vim.lsp.buf.clear_references,
      })
    end
  end,
})
