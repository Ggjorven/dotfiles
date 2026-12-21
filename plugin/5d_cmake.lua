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
	cmake_regenerate_on_save = true,
	cmake_generate_options = { "-DCMAKE_EXPORT_COMPILE_COMMANDS=1" },
	cmake_notifications = {
		runner = { enabled = false },
		executor = { enabled = false },
	},
	cmake_virtual_text_support = false,
	cmake_compile_commands_options = {
		action = "soft_link",
		target = function()
			return require("cmake-tools").get_config().cwd
		end,
	},
	cmake_dap_configuration = {
		name = "cpp",
		type = "codelldb",
		request = "launch",
		stopOnEntry = false,
		runInTerminal = true,
		console = "integratedTerminal",
	},
})

----------------------------------------------
-- Keymaps
----------------------------------------------
vim.keymap.set("n", "<leader>cp", "<cmd>CMakeSelectBuildPreset<CR>", { desc = "Select CMake build preset" })
