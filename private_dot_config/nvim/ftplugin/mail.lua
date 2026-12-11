vim.opt_local.wrap = true
vim.opt_local.linebreak = true
vim.opt_local.textwidth = 72
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    vim.cmd("normal! gg")
  end,
})
