local daak_dir = vim.fn.expand("~/codeyard/daak.nvim")

-- Only load the local plugin if the repo actually exists on this machine.
if vim.fn.isdirectory(daak_dir) == 0 then
	return {}
end

return {
	{
		dir = daak_dir,
		config = function()
			local daak = require("daak").setup()
			vim.keymap.set("n", "<leader>pr", function()
				print("Reloading daak.nvim..")
				package.loaded["daak"] = nil
				require("daak").setup()
				print("daak.nvim (reloaded)..")
			end, {
				desc = "[dev] Reload daak.nvim plugin",
			})
		end,
	},
}
