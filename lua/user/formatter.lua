local status_ok, conform = pcall(require, "conform")
if not status_ok then
  return
end

-- Liquid: mason has no prettier liquid plugin, so install prettier +
-- @shopify/prettier-plugin-liquid into our own dir on first start if missing
local liquid_dir = vim.fn.stdpath("data") .. "/prettier-liquid"
local liquid_plugin = liquid_dir .. "/node_modules/@shopify/prettier-plugin-liquid/dist/index.js"

if vim.fn.filereadable(liquid_plugin) == 0 and vim.fn.executable("npm") == 1 then
  vim.fn.mkdir(liquid_dir, "p")
  vim.notify("Installing prettier liquid plugin...", vim.log.levels.INFO)
  vim.system(
    { "npm", "install", "--prefix", liquid_dir, "prettier", "@shopify/prettier-plugin-liquid" },
    {},
    vim.schedule_wrap(function(res)
      if res.code == 0 then
        vim.notify("prettier liquid plugin installed", vim.log.levels.INFO)
      else
        vim.notify("prettier liquid plugin install failed:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
      end
    end)
  )
end

conform.setup({
  formatters_by_ft = {
    javascript = { "prettierd", "prettier", stop_after_first = true },
    javascriptreact = { "prettierd", "prettier", stop_after_first = true },
    typescript = { "prettierd", "prettier", stop_after_first = true },
    typescriptreact = { "prettierd", "prettier", stop_after_first = true },
    html = { "prettierd", "prettier", stop_after_first = true },
    css = { "prettierd", "prettier", stop_after_first = true },
    scss = { "prettierd", "prettier", stop_after_first = true },
    less = { "prettierd", "prettier", stop_after_first = true },
    json = { "prettierd", "prettier", stop_after_first = true },
    jsonc = { "prettierd", "prettier", stop_after_first = true },
    php = { "php_cs_fixer" },
    liquid = { "prettier_liquid" },
  },

  formatters = {
    prettier_liquid = {
      command = liquid_dir .. "/node_modules/.bin/prettier",
      args = {
        "--plugin",
        liquid_plugin,
        "--parser",
        "liquid-html",
        "--stdin-filepath",
        "$FILENAME",
      },
      cwd = require("conform.util").root_file({ ".prettierrc", ".prettierrc.json", ".theme-check.yml", ".git" }),
    },
  },

  format_on_save = function(bufnr)
    local ignore_filetypes = { "sol" }
    if vim.tbl_contains(ignore_filetypes, vim.bo[bufnr].filetype) then
      return
    end
    if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
      return
    end
    return { timeout_ms = 3000, lsp_fallback = false }
  end,

  log_level = vim.log.levels.ERROR,
  notify_on_error = true,
})

vim.api.nvim_create_user_command("FormatDisable", function(args)
  if args.bang then
    vim.b.disable_autoformat = true
  else
    vim.g.disable_autoformat = true
  end
end, { desc = "Disable autoformat-on-save", bang = true })

vim.api.nvim_create_user_command("FormatEnable", function()
  vim.b.disable_autoformat = false
  vim.g.disable_autoformat = false
end, { desc = "Re-enable autoformat-on-save" })
