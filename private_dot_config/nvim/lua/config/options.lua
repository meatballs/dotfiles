-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.g.python3_host_prog = vim.fn.expand("~/.virtualenvs/neovim/bin/python")
vim.g.spelllang = "en-gb"
vim.g.vimtex_mappings_disable = { ["n"] = { "K" } }
vim.g.vimtex_quickfix_method = vim.fn.executable("pplatex") == 1 and "pplatex" or "latexlog"
vim.g.tex_flavor = "latex"
vim.g.tex_conceal = ""
vim.g.vimtex_fold_manual = 1
-- zathura on Linux; on macOS vimtex's "general" viewer opens PDFs with `open`.
vim.g.vimtex_view_method = vim.fn.has("mac") == 1 and "general" or "zathura"
vim.g.vimtex_mappings_enabled = false
vim.g.vimtex_compiler_method = "tectonic"
vim.g.autoformat = false

vim.opt.colorcolumn = "88"
vim.opt.completeopt = { "menuone", "noinsert" }
vim.opt.cursorline = true
vim.opt.guifont = "SauceCodePro Nerd Font Mono:h11"
vim.opt.hidden = true
vim.opt.number = true
vim.opt.relativenumber = false
-- xonsh from PATH, else from either Homebrew prefix (nvim may be launched without
-- brew on PATH); fall back to $SHELL if xonsh is not installed at all.
local function find_xonsh()
  local found = vim.fn.exepath("xonsh")
  if found ~= "" then
    return found
  end
  for _, p in ipairs({ "/opt/homebrew/bin/xonsh", "/home/linuxbrew/.linuxbrew/bin/xonsh" }) do
    if vim.fn.executable(p) == 1 then
      return p
    end
  end
  return vim.env.SHELL or "sh"
end
vim.opt.shell = find_xonsh()
vim.opt.laststatus = 3
vim.opt.winborder = "rounded"

vim.lsp.enable({
  "anvil-pyright",
  "cssls",
  "dockerls",
  "esbonio",
  "jsonls",
  "lua_ls",
  "marksman",
  "pylsp",
  "rust_analyzer",
  "solidity_ls_nomicfoundation",
  "texlab",
  "ts_ls",
  "yamlls",
})

vim.diagnostic.config({
  virtual_text = false,
  virtual_lines = {
    current_line = true,
  },
})

