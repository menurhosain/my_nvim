local status_ok, render_markdown = pcall(require, "render-markdown")
if not status_ok then
	return
end

render_markdown.setup({
	file_types = { "markdown" },
	-- show raw markdown on the cursor line so editing stays easy
	anti_conceal = { enabled = true },
})

-- <leader>m toggles rendered / raw view
vim.keymap.set("n", "<leader>m", "<cmd>RenderMarkdown toggle<cr>", { noremap = true, silent = true, desc = "Toggle markdown render" })
