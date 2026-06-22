vim.keymap.set("n", "<leader>fn", function()
	local filename = vim.fn.input("New file name: ", "", "file")
	if filename ~= "" then
		vim.cmd("e " .. filename)
	end
end, { desc = "Create new file" })

-- remappping increment/decrement numbers because sending g<C-a> doesn't work inside various tmux, terminal emulators etc.
vim.keymap.set("n", "<leader>ni", "<C-a>", { desc = "Increment numbers" })
vim.keymap.set("n", "<leader>nd", "<C-x>", { desc = "Decrement numbers" })
vim.keymap.set("v", "<leader>ni", "g<C-a>", { desc = "Increment numbers" })
vim.keymap.set("v", "<leader>nd", "g<C-x>", { desc = "Decrement numbers" })

vim.keymap.set("n", "<leader>ftw", [[:%s/\s\+$//e<cr>]], { desc = "Trim trailing whitespace" })

-- In your init.lua to enable native treesitter highlighting
vim.api.nvim_create_autocmd("FileType", {
	callback = function()
		-- Native Neovim 0.12 way to start treesitter
		pcall(vim.treesitter.start)
	end,
})

return {}
