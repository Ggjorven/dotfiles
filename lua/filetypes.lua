-- .s and .S must be asm
vim.filetype.add({
	extension = {
		s = "asm",
		S = "asm",
		inl = "cpp",
	},
})

-- Align C++ access labels with the class opening brace as soon as ':' is typed.
vim.api.nvim_create_autocmd("FileType", {
	pattern = "cpp",
	callback = function()
		vim.opt_local.cinoptions:append("g0")
	end,
})
