-- Starter Neovim config (Neovim 0.12+)
-- Uses the built-in plugin manager (vim.pack) and built-in LSP completion.
-- Update plugins with :lua vim.pack.update()

vim.g.mapleader = " "
vim.g.maplocalleader = " "

----------------------------------------------------------------------
-- Options
----------------------------------------------------------------------
local o = vim.opt
o.number = true
o.relativenumber = true
o.signcolumn = "yes"
o.cursorline = true
o.termguicolors = true
o.mouse = "a"
o.clipboard = "unnamedplus"     -- share the macOS clipboard
o.ignorecase = true
o.smartcase = true
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.smartindent = true
o.wrap = true                   -- soft-wrap long lines
o.linebreak = true              -- wrap at word boundaries, not mid-word
o.breakindent = true            -- wrapped lines keep the indent
o.scrolloff = 8
o.splitright = true
o.splitbelow = true
o.undofile = true               -- persistent undo
o.updatetime = 250
o.timeoutlen = 400
o.completeopt = { "menuone", "noselect", "popup", "fuzzy" }
o.winborder = "rounded"         -- borders on hover/signature/diagnostic floats

----------------------------------------------------------------------
-- Plugins
----------------------------------------------------------------------
local gh = function(repo) return "https://github.com/" .. repo end

-- vim-tmux-navigator: use our own Alt keys (Ctrl-j is the tmux prefix).
-- Must be set before the plugin loads.
vim.g.tmux_navigator_no_mappings = 1

vim.pack.add({
  { src = gh("catppuccin/nvim"), name = "catppuccin" },
  gh("neovim/nvim-lspconfig"),
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  gh("ibhagwan/fzf-lua"),
  gh("lewis6991/gitsigns.nvim"),
  gh("folke/which-key.nvim"),
  gh("christoomey/vim-tmux-navigator"),
}, { confirm = false })

-- Colorscheme: follows the terminal/OS light-dark setting, like Ghostty
require("catppuccin").setup({ flavour = "auto", background = { light = "latte", dark = "mocha" } })
vim.cmd.colorscheme("catppuccin")

require("gitsigns").setup({
  on_attach = function(buf)
    local gs = require("gitsigns")
    local function gmap(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
    end
    -- ]c / [c jump between changes (keep Vim's own behaviour inside :diff views)
    gmap("n", "]c", function()
      if vim.wo.diff then vim.cmd.normal({ "]c", bang = true }) else gs.nav_hunk("next") end
    end, "Next git change")
    gmap("n", "[c", function()
      if vim.wo.diff then vim.cmd.normal({ "[c", bang = true }) else gs.nav_hunk("prev") end
    end, "Previous git change")
    gmap("n", "<leader>gp", gs.preview_hunk, "Preview change")
    gmap("n", "<leader>gs", gs.stage_hunk, "Stage change")
    gmap("n", "<leader>gr", gs.reset_hunk, "Undo change")
    gmap("v", "<leader>gs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Stage selected lines")
    gmap("v", "<leader>gr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Undo selected lines")
    gmap("n", "<leader>gb", function() gs.blame_line({ full = true }) end, "Blame line")
    gmap("n", "<leader>gd", gs.diffthis, "Diff file against git")
  end,
})
require("which-key").setup({ delay = 500 })
require("which-key").add({ { "<leader>g", group = "git" } })

----------------------------------------------------------------------
-- Treesitter: better highlighting and indentation
-- Add languages you use to this list; :TSInstall <lang> also works.
----------------------------------------------------------------------
local ts_langs = {
  "bash", "c", "css", "go", "html", "javascript", "json", "lua", "markdown",
  "markdown_inline", "python", "query", "rust", "toml", "tsx", "typescript",
  "vim", "vimdoc", "yaml",
}
require("nvim-treesitter").install(ts_langs)

vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

----------------------------------------------------------------------
-- Fuzzy finding (fzf-lua, uses fzf + ripgrep + fd)
----------------------------------------------------------------------
local fzf = require("fzf-lua")
fzf.setup({})
local map = vim.keymap.set
map("n", "<leader>f", fzf.files,                 { desc = "Find files" })
map("n", "<leader>/", fzf.live_grep,             { desc = "Grep project" })
map("n", "<leader>b", fzf.buffers,               { desc = "Buffers" })
map("n", "<leader>r", fzf.oldfiles,              { desc = "Recent files" })
map("n", "<leader>h", fzf.helptags,              { desc = "Help" })
map("n", "<leader>d", fzf.diagnostics_document,  { desc = "Diagnostics" })
map("n", "<leader>s", fzf.lsp_document_symbols,  { desc = "Symbols" })
map("n", "<leader>'", fzf.resume,                { desc = "Resume last picker" })

----------------------------------------------------------------------
-- LSP
-- nvim-lspconfig supplies server definitions; a server is enabled only if
-- its binary is installed. Install servers with brew/npm, e.g.:
--   brew install pyright typescript-language-server gopls rust-analyzer
----------------------------------------------------------------------
vim.lsp.config("lua_ls", {
  settings = { Lua = { workspace = { library = { vim.env.VIMRUNTIME } } } },
})

-- Python: pyright does type checking; ruff does linting, formatting and import
-- sorting, so pyright's own import organizing is turned off.
vim.lsp.config("pyright", {
  settings = { pyright = { disableOrganizeImports = true } },
})

local servers = { "lua_ls", "pyright", "ruff", "ts_ls", "gopls", "rust_analyzer", "clangd", "bashls" }
for _, name in ipairs(servers) do
  local cmd = (vim.lsp.config[name] or {}).cmd
  if type(cmd) == "table" and vim.fn.executable(cmd[1]) == 1 then
    vim.lsp.enable(name)
  end
end

vim.diagnostic.config({ virtual_text = true, severity_sort = true })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    -- Let pyright answer K (hover); ruff's hover only explains lint codes
    if client and client.name == "ruff" then
      client.server_capabilities.hoverProvider = false
    end
    if client and client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
    end
    local function bmap(lhs, rhs, desc) map("n", lhs, rhs, { buffer = ev.buf, desc = desc }) end
    -- Built-in defaults also apply: K hover, grn rename, gra code action,
    -- grr references, gri implementation, [d / ]d diagnostics.
    bmap("gd", vim.lsp.buf.definition, "Go to definition")
    bmap("<leader>F", function() vim.lsp.buf.format({ async = true }) end, "Format buffer")
  end,
})

----------------------------------------------------------------------
-- General keymaps
----------------------------------------------------------------------
map("n", "<Esc>", "<cmd>nohlsearch<CR>")
map("n", "<leader>w", "<cmd>write<CR>", { desc = "Save" })
map("n", "<leader>e", "<cmd>Explore<CR>", { desc = "File explorer" })
-- Move between nvim splits and tmux panes with Alt-h/j/k/l (same keys in tmux)
map({ "n", "t" }, "<M-h>", "<cmd>TmuxNavigateLeft<CR>",  { desc = "Window/pane left" })
map({ "n", "t" }, "<M-j>", "<cmd>TmuxNavigateDown<CR>",  { desc = "Window/pane down" })
map({ "n", "t" }, "<M-k>", "<cmd>TmuxNavigateUp<CR>",    { desc = "Window/pane up" })
map({ "n", "t" }, "<M-l>", "<cmd>TmuxNavigateRight<CR>", { desc = "Window/pane right" })

map("v", "<", "<gv")
map("v", ">", ">gv")

-- Briefly highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function() vim.hl.on_yank() end,
})
