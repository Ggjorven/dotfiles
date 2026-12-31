vim.pack.add({
	{
		src = "https://github.com/neovim/nvim-lspconfig",
		name = "lspconfig",
	},
	{
		src = "https://github.com/saghen/blink.cmp",
		name = "blink-cmp",
		version = "v1",
	},
	{
		src = "https://github.com/L3MON4D3/LuaSnip",
		name = "luasnip",
	},
	{
		src = "https://github.com/rafamadriz/friendly-snippets",
		name = "friendly-snippets",
	},
})

----------------------------------------------
-- Setup
----------------------------------------------
local completion_enabled = true
local completion_session

local function continuing_completion()
	if not completion_session or vim.api.nvim_get_current_buf() ~= completion_session.buf then
		return false
	end
	local cursor = vim.api.nvim_win_get_cursor(0)
	if cursor[1] ~= completion_session.row or cursor[2] < completion_session.start_col then
		completion_session = nil
		return false
	end
	local text = vim.api.nvim_get_current_line():sub(completion_session.start_col + 1, cursor[2])
	if text:find("[^%w_./%-]") then
		completion_session = nil
		return false
	end
	return true
end

vim.api.nvim_create_autocmd("User", {
	pattern = "BlinkCmpMenuOpen",
	callback = function()
		local cursor = vim.api.nvim_win_get_cursor(0)
		local prefix = vim.api.nvim_get_current_line():sub(1, cursor[2])
		local start_col = (prefix:find("[%w_./%-]*$") or cursor[2] + 1) - 1
		completion_session = { buf = vim.api.nvim_get_current_buf(), row = cursor[1], start_col = start_col }
	end,
})
vim.api.nvim_create_autocmd("InsertLeave", {
	callback = function()
		completion_session = nil
	end,
})

require("blink-cmp").setup({
	signature = { enabled = true },
	sources = {
		default = function()
			return completion_enabled and { "lsp", "path", "snippets", "buffer" } or {}
		end,
	},
	completion = {
		list = {
			selection = {
				preselect = true,
				auto_insert = false, -- only inserts on explicit accept
			},
		},
		documentation = {
			auto_show = true,
			auto_show_delay_ms = 500,
		},
		menu = {
			auto_show = true,
			auto_show_delay_ms = function()
				return continuing_completion() and 0 or 400
			end,
			draw = {
				treesitter = { "lsp" },
				columns = { { "kind_icon", "label", "label_description", gap = 1 }, { "kind" } },
			},
		},
	},
	snippets = {
		preset = "luasnip", -- hands snippet control to luasnip
	},
	keymap = {
		preset = "default",
		["<CR>"] = { "fallback" }, -- Disable enter
		["<C-CR>"] = { "accept", "fallback" },
		["<Tab>"] = { "select_next", "fallback" },
		["<S-Tab>"] = { "select_prev", "fallback" },
		["<C-l>"] = { "snippet_forward", "fallback" },
	},
})
vim.keymap.set("n", "<leader>ct", function()
	completion_enabled = not completion_enabled
	if not completion_enabled then
		require("blink-cmp").hide()
		completion_session = nil
	end
	vim.notify(completion_enabled and "Completions enabled" or "Completions disabled")
end, { desc = "Toggle completions" })
-- vim.lsp.inlay_hint.enable(true)
vim.diagnostic.config({
	virtual_text = {
		severity = { min = vim.diagnostic.severity.INFO },
	},
	signs = {
		severity = { min = vim.diagnostic.severity.INFO },
	},
	underline = {
		severity = { min = vim.diagnostic.severity.INFO },
	},
	virtual_lines = false,
})
require("luasnip.loaders.from_vscode").lazy_load()

----------------------------------------------
-- Language configurations
----------------------------------------------
-- LUA (removes vim. warning)
vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			hint = { enable = true },
			runtime = { version = "LuaJIT" },
			diagnostics = { globals = { "vim", "require" } },
			workspace = { library = vim.api.nvim_get_runtime_file("", true) },
			telemetry = { enable = false },
		},
	},
})

-- PYTHON (mason: pyright)
vim.lsp.config("pyright", {
	settings = {
		python = {
			analysis = {
				inlayHints = {
					variableTypes = true,
					functionReturnTypes = true,
					callArgumentNames = true,
					pytestParameters = true,
				},
			},
		},
	},
})

-- C / C++ (mason: clangd)
vim.lsp.config("clangd", {
	-- clang-format supplies formatting & clang-tidy supplies the diagnostics enabled below.
	cmd = {
		"clangd",
		"--background-index",
		"--clang-tidy",
		"--header-insertion=never", -- Don't add includes when accepting completions.
		"--completion-style=detailed",
		"--fallback-style=llvm",
	},
	init_options = {
		usePlaceholders = true,
		completeUnimported = true,
		clangdFileStatus = true,
	},
	settings = {
		clangd = {
			InlayHints = {
				Enabled = true,
				ParameterNames = true,
				DeducedTypes = true,
				Designators = true,
			},
		},
	},
})

-- ASM (mason: asm-lsp)
vim.lsp.config("asm_lsp", {
	cmd = { "asm-lsp" },
	filetypes = { "asm", "vmasm", "gas" },
	root_markers = { ".git" },
})

-- C# (mason: csharp-language-server)
vim.lsp.config("csharp_ls", {
	settings = {
		["csharp|inlay_hints"] = {
			csharp_enable_inlay_hints_for_implicit_object_creation = true,
			csharp_enable_inlay_hints_for_implicit_variable_types = true,
			csharp_enable_inlay_hints_for_lambda_parameter_types = true,
			csharp_enable_inlay_hints_for_types = true,
			dotnet_enable_inlay_hints_for_indexer_parameters = true,
			dotnet_enable_inlay_hints_for_literal_parameters = true,
			dotnet_enable_inlay_hints_for_object_creation_parameters = true,
			dotnet_enable_inlay_hints_for_other_parameters = true,
			dotnet_enable_inlay_hints_for_parameters = true,
			dotnet_suppress_inlay_hints_for_parameters_that_differ_only_by_suffix = true,
			dotnet_suppress_inlay_hints_for_parameters_that_match_argument_name = true,
			dotnet_suppress_inlay_hints_for_parameters_that_match_method_intent = true,
		},
	},
})

-- GRADLE (mason: gradle-language-server)
vim.lsp.config("gradle_ls", {
	init_options = {
		settings = {
			gradleWrapperEnabled = true,
		},
	},
})

-- SQL (mason: sqlls)
vim.lsp.config("sqlls", {
	-- sqlls picks up connection config from .sqllsrc.json in your project root
	settings = {},
})

-- HTML (mason: html-lsp)
vim.lsp.config("html", {
	settings = {
		html = {
			format = { enable = true },
			hover = { documentation = true, references = true },
		},
	},
})

-- CSS (mason: css-lsp)
vim.lsp.config("cssls", {
	settings = {
		css = { validate = true, lint = { unknownAtRules = "ignore" } },
		less = { validate = true },
		scss = { validate = true },
	},
})

-- JS / TS (mason: typescript-language-server)
vim.lsp.config("ts_ls", {
	settings = {
		typescript = {
			inlayHints = {
				includeInlayParameterNameHints = "all",
				includeInlayParameterNameHintsWhenArgumentMatchesName = false,
				includeInlayFunctionParameterTypeHints = true,
				includeInlayVariableTypeHints = true,
				includeInlayPropertyDeclarationTypeHints = true,
				includeInlayFunctionLikeReturnTypeHints = true,
				includeInlayEnumMemberValueHints = true,
			},
		},
		javascript = {
			inlayHints = {
				includeInlayParameterNameHints = "all",
				includeInlayParameterNameHintsWhenArgumentMatchesName = false,
				includeInlayFunctionParameterTypeHints = true,
				includeInlayVariableTypeHints = true,
				includeInlayPropertyDeclarationTypeHints = true,
				includeInlayFunctionLikeReturnTypeHints = true,
				includeInlayEnumMemberValueHints = true,
			},
		},
	},
})

-- HASKELL (mason: haskell-language-server)
vim.lsp.config("hls", {
	settings = {
		haskell = {
			formattingProvider = "ormolu",
			plugin = {
				inlayHints = { globalOn = true },
			},
		},
	},
})

-- RUST (mason: rust-analyzer)
vim.lsp.config("rust_analyzer", {
	settings = {
		["rust-analyzer"] = {
			rustfmt = {
				overrideCommand = {
					"rustup",
					"run",
					"nightly",
					"rustfmt",
				},
			},
			inlayHints = {
				bindingModeHints = { enable = true },
				chainingHints = { enable = true },
				closingBraceHints = { enable = true, minLines = 10 },
				closureReturnTypeHints = { enable = "always" },
				expressionAdjustmentHints = { enable = "always" },
				lifetimeElisionHints = { enable = "always", useParameterNames = true },
				parameterHints = { enable = true },
				rangeExclusiveHints = { enable = true },
				typeHints = {
					enable = true,
					hideClosureInitialization = false,
					hideNamedConstructor = false,
				},
			},
			checkOnSave = true,
		},
	},
})

-- JAVA (mason: jdtls)
vim.lsp.config("jdtls", {
	settings = {
		java = {
			inlayHints = {
				parameterNames = { enabled = "all" },
			},
			signatureHelp = { enabled = true },
			contentProvider = { preferred = "fernflower" },
		},
	},
})

-- BASH (mason: bash-language-server)
vim.lsp.config("bashls", {
	settings = {
		bashIde = {
			-- Avoid recursively indexing an entire home directory.
			globPattern = vim.env.GLOB_PATTERN or "*@(.sh|.inc|.bash|.command)",
		},
	},
})

-- CMAKE (mason: cmake-language-server)
vim.lsp.config("cmake", {
	init_options = {
		buildDirectory = "build",
	},
})

-- GITHUB ACTIONS (mason: gh-actions-language-server)
vim.lsp.config("gh_actions_ls", {
	init_options = {},
})

-- GLSL (mason: glsl_analyzer)
vim.lsp.config("glsl_analyzer", {
	capabilities = {},
})

-- JSON (mason: json-lsp)
vim.lsp.config("jsonls", {
	init_options = {
		provideFormatter = true,
	},
	settings = {},
})

-- YAML (mason: yaml-language-server)
vim.lsp.config("yamlls", {
	settings = {
		redhat = { telemetry = { enabled = false } },
		yaml = { format = { enable = true } },
	},
})

-- SYSTEMD (mason: systemd-lsp)
vim.lsp.config("systemd_lsp", {
	settings = {},
})

vim.lsp.enable({
	"lua_ls",
	"pyright",
	"clangd",
	"asm_lsp",
	"bashls",
	"cmake",
	"gh_actions_ls",
	"gradle_ls",
	"glsl_analyzer",
	"jsonls",
	"yamlls",
	"systemd_lsp",
	"csharp_ls",
	"sqlls",
	"html",
	"cssls",
	"hls",
	"ts_ls",
	"rust_analyzer",
	"jdtls",
	"dockerls",
	"docker_compose_language_service",
	"docker_language_server",
})

----------------------------------------------
-- Keymaps
----------------------------------------------
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("lsp_attach_config", { clear = true }),
	callback = function(args)
		local bufnr = args.buf
		local client = vim.lsp.get_client_by_id(args.data.client_id)

		if client and client.name == "clangd" then
			vim.keymap.set(
				"n",
				"<leader>cs",
				"<cmd>LspClangdSwitchSourceHeader<cr>",
				{ buffer = bufnr, desc = "Switch header/source" }
			)
		end

		vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = bufnr, desc = "Goto definition" })
		vim.keymap.set("n", "gr", vim.lsp.buf.references, { buffer = bufnr, desc = "Goto references" })
		vim.keymap.set("n", "K", vim.lsp.buf.hover, { buffer = bufnr, desc = "Hover documentation" })
		vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { buffer = bufnr, desc = "Code action" })
		vim.keymap.set("n", "<leader>cr", vim.lsp.buf.rename, { buffer = bufnr, desc = "Rename symbol" })
		vim.keymap.set(
			"n",
			"<leader>cf",
			vim.diagnostic.open_float,
			{ buffer = bufnr, desc = "Show floating diagnostic" }
		)
		vim.keymap.set("n", "<leader>cd", function()
			if vim.diagnostic.is_enabled() then
				vim.diagnostic.enable(false)
				vim.notify("Diagnostics disabled")
			else
				vim.diagnostic.enable(true)
				vim.notify("Diagnostics enabled")
			end
		end, { buffer = bufnr, desc = "Toggle diagnostics" })
		vim.keymap.set("n", "<leader>ch", function()
			vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
			vim.notify(vim.lsp.inlay_hint.is_enabled() and "Inlay hints enabled" or "Inlay hints disabled")
		end, { buffer = bufnr, desc = "Toggle inlay hints" })
	end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
	pattern = {
		"*.cpp",
		"*.c",
		"*.h",
		"*.hpp",
		"*.m",
		"*.mm",
		"*.cc",
		"*.cxx",
		"*.hxx",
		"*.inl",
		"*.rs",
		"*.cs",
		"*.java",
		"*.hs",
		"*.lua",
		"*.py",
		-- "*.sh",
		-- "*.bash",
		-- "*.md",
	},
	callback = function()
		vim.lsp.buf.format({ async = false, timeout_ms = 3000 })
	end,
})
