vim.pack.add({
	{
		src = "https://github.com/Civitasv/cmake-tools.nvim",
		name = "cmake-tools",
	},
})

----------------------------------------------
-- Setup
----------------------------------------------
require("cmake-tools").setup({
	cmake_use_preset = true,
	cmake_compile_commands_options = {
		action = "soft_link",
		target = function()
			return require("cmake-tools").get_config().cwd
		end,
	},
})
