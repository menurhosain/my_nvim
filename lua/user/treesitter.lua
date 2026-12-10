require("nvim-treesitter").setup()

-- Auto-install parsers on startup (nvim-treesitter v2)
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    require("nvim-treesitter").install({
      "css", "html", "php", "typescript", "tsx", "javascript",
      "solidity", "rust", "lua", "vim", "sql", "dockerfile",
      "liquid", "json", "markdown", "markdown_inline",
    })
  end,
})

-- Enable treesitter highlighting for all buffers natively
vim.api.nvim_create_autocmd("FileType", {
  callback = function()
    pcall(vim.treesitter.start)
  end,
})
