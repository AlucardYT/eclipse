vim.api.nvim_create_autocmd("VimEnter", {
    once = true,
    group = vim.api.nvim_create_augroup("caelestia_colorscheme", { clear = true }),
    callback = function() pcall(vim.cmd.colorscheme, "caelestia") end,
})

return {
    { "LazyVim/LazyVim", optional = true, opts = { colorscheme = "caelestia" } },
}
