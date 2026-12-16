local M = {}

local augroup = vim.api.nvim_create_augroup("UtilsConfig", { clear = true })

-- ============================================================================
-- LSP, Linting, Formatting & Completion
-- ============================================================================
local diagnostic_signs = {
	Error = " ",
	Warn = " ",
	Hint = "",
	Info = "",
}

vim.diagnostic.config({
	virtual_text = { prefix = "●", spacing = 4 },
	signs = {
		text = {
			[vim.diagnostic.severity.ERROR] = diagnostic_signs.Error,
			[vim.diagnostic.severity.WARN] = diagnostic_signs.Warn,
			[vim.diagnostic.severity.INFO] = diagnostic_signs.Info,
			[vim.diagnostic.severity.HINT] = diagnostic_signs.Hint,
		},
	},
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	float = {
		border = "rounded",
		source = "always",
		header = "",
		prefix = "",
		focusable = false,
		style = "minimal",
	},
})

do
	local orig = vim.lsp.util.open_floating_preview
	function vim.lsp.util.open_floating_preview(contents, syntax, opts, ...)
		opts = opts or {}
		opts.border = opts.border or "rounded"
		return orig(contents, syntax, opts, ...)
	end
end

local function lsp_on_attach(ev)
	local client = vim.lsp.get_client_by_id(ev.data.client_id)
	if not client then
		return
	end

	local bufnr = ev.buf
	local opts = { noremap = true, silent = true, buffer = bufnr }

	vim.keymap.set("n", "<leader>gd", function()
		require("fzf-lua").lsp_definitions({ jump_to_single_result = true })
	end, opts)

	vim.keymap.set("n", "<leader>gD", vim.lsp.buf.definition, opts)

	vim.keymap.set("n", "<leader>gS", function()
		vim.cmd("vsplit")
		vim.lsp.buf.definition()
	end, opts)

	vim.keymap.set("n", "<leader>ca", function()
		require("fzf-lua").lsp_code_actions({
			winopts = {
				relative = "cursor",
				width = 0.5,
				height = 0.3,
				row = 1,
				col = 0,
			},
		})
	end, opts)
	vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)

	vim.keymap.set("n", "<leader>D", function()
		vim.diagnostic.open_float({ scope = "line" })
	end, opts)
	vim.keymap.set("n", "<leader>d", function()
		vim.diagnostic.open_float({ scope = "cursor" })
	end, opts)
	vim.keymap.set("n", "<leader>nd", function()
		vim.diagnostic.jump({ count = 1 })
	end, opts)

	vim.keymap.set("n", "<leader>pd", function()
		vim.diagnostic.jump({ count = -1 })
	end, opts)

	vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
	vim.keymap.set("n", "C-K", vim.lsp.buf.signature_help, opts)

	vim.keymap.set("n", "<leader>fd", function()
		require("fzf-lua").lsp_definitions({ jump_to_single_result = true })
	end, opts)
	vim.keymap.set("n", "<leader>fr", function()
		require("fzf-lua").lsp_references()
	end, opts)
	vim.keymap.set("n", "<leader>ft", function()
		require("fzf-lua").lsp_typedefs()
	end, opts)
	vim.keymap.set("n", "<leader>fs", function()
		require("fzf-lua").lsp_document_symbols()
	end, opts)
	vim.keymap.set("n", "<leader>fw", function()
		require("fzf-lua").lsp_workspace_symbols()
	end, opts)
	vim.keymap.set("n", "<leader>fi", function()
		require("fzf-lua").lsp_implementations()
	end, opts)

	if client:supports_method("textDocument/codeAction", bufnr) then
		vim.keymap.set("n", "<leader>oi", function()
			vim.lsp.buf.code_action({
				context = { only = { "source.organizeImports" }, diagnostics = {} },
				apply = true,
				bufnr = bufnr,
			})
			vim.defer_fn(function()
				vim.lsp.buf.format({ bufnr = bufnr })
			end, 50)
		end, opts)
	end
end

vim.api.nvim_create_autocmd("LspAttach", { group = augroup, callback = lsp_on_attach })

vim.keymap.set("n", "<leader>q", function()
	vim.diagnostic.setloclist({ open = true })
end, { desc = "Open diagnostic list" })
vim.keymap.set("n", "<leader>dl", vim.diagnostic.open_float, { desc = "Show line diagnostics" })

require("blink.cmp").setup({
	keymap = {
		preset = "none",
		["<C-Space>"] = { "show", "hide" },
		["<C-CR>"] = { "accept", "fallback" },
		["<C-j>"] = { "select_next", "fallback" },
		["<C-k>"] = { "select_prev", "fallback" },
		["<Tab>"] = { "snippet_forward", "fallback" },
		["<S-Tab>"] = { "snippet_backward", "fallback" },
	},
	appearance = { nerd_font_variant = "mono" },
	completion = { menu = { auto_show = true } },

	sources = {
		default = { "lsp", "path", "buffer", "snippets" },

		per_filetype = {
			markdown = { "lsp", "path", "buffer", "snippets", "dictionary" },
			text = { "lsp", "path", "buffer", "snippets", "dictionary" },
		},

		providers = {
			dictionary = {
				module = "blink-cmp-dictionary",
				name = "Dict",
				min_keyword_length = 2,
				opts = {
					dictionary_files = {
						vim.fn.expand("~/.config/nvim/dictionary/en.txt"),
					},
				},
			},
		},
	},

	snippets = {
		expand = function(snippet)
			require("luasnip").lsp_expand(snippet)
		end,
	},

	fuzzy = {
		implementation = "prefer_rust",
		prebuilt_binaries = { download = true },
	},
})

vim.lsp.config["*"] = {
	capabilities = require("blink.cmp").get_lsp_capabilities(),
}

vim.lsp.config("harper_ls", {
	filetypes = { "markdown", "text" },
	settings = {
		["harper-ls"] = {
			linters = {
				spell_check = true,
				sentence_capitalization = true,
				repeated_words = true,
			},
		},
	},
})

vim.lsp.config("lua_ls", {
	settings = {
		Lua = {
			diagnostics = { globals = { "vim" } },
			telemetry = { enable = false },
		},
	},
})

vim.lsp.config("asm_lsp", {
	filetypes = { "asm", "nasm", "vmasm" },
})
vim.lsp.enable("asm_lsp")

vim.lsp.config("pyright", {})
vim.lsp.config("bashls", {})
vim.lsp.config("ts_ls", {})
vim.lsp.config("gopls", {})
vim.lsp.config("clangd", {})
vim.lsp.config("nil_ls", {})
vim.lsp.config("glslls", {})
vim.lsp.config("zls", {})

vim.filetype.add({
	extension = {
		vert = "glsl",
		frag = "glsl",
		comp = "glsl",
		geom = "glsl",
		tesc = "glsl",
		tese = "glsl",
	},
})

-- C# LSP
vim.lsp.config("omnisharp", {})

vim.lsp.config("marksman", {})

vim.lsp.config("tinymist", {
	settings = {
		exportPdf = "onType",
		formatterMode = "typstyle",
	},
})

do
	local luacheck = require("efmls-configs.linters.luacheck")
	local stylua = require("efmls-configs.formatters.stylua")

	local flake8 = require("efmls-configs.linters.flake8")
	local black = require("efmls-configs.formatters.black")

	local prettier_d = require("efmls-configs.formatters.prettier_d")
	local eslint_d = require("efmls-configs.linters.eslint_d")

	local fixjson = require("efmls-configs.formatters.fixjson")

	local shellcheck = require("efmls-configs.linters.shellcheck")
	local shfmt = require("efmls-configs.formatters.shfmt")

	local clangfmt = require("efmls-configs.formatters.clang_format")

	local go_revive = require("efmls-configs.linters.go_revive")
	local gofumpt = require("efmls-configs.formatters.gofumpt")

	local google_java_format = require("efmls-configs.formatters.google_java_format")

	local nasmfmt = {
	  formatCommand = [[sh -c 'tmp=$(mktemp) && cat > "$tmp" && nasmfmt "$tmp" && cat "$tmp"; rc=$?; rm -f "$tmp"; exit $rc']],
	  formatStdin = true,
  }

	vim.lsp.config("jdtls", {
		cmd = {
			"jdtls",
			"--java-executable=/usr/lib/jvm/java-27-openjdk/bin/java",
			"--jvm-arg=--sun-misc-unsafe-memory-access=allow",
			"-data",
			vim.fn.stdpath("data") .. "/site/java-workspace/" .. vim.fn.fnamemodify(vim.fn.getcwd(), ":p:h:t"),
		},
		root_markers = { ".project", ".classpath", "pom.xml", "build.gradle", "build.gradle.kts", ".git" },
		handlers = {
			["$/progress"] = function() end,
			["language/status"] = function() end,
			["window/showMessage"] = function(_, result)
				-- Nur echte Fehler anzeigen, Info/Log/Warning unterdrücken
				if result and result.type == vim.lsp.protocol.MessageType.Error then
					vim.notify(result.message, vim.log.levels.ERROR)
				end
			end,
		},
		on_attach = function(client, _)
			client.server_capabilities.documentFormattingProvider = false
			client.server_capabilities.documentRangeFormattingProvider = false
		end,
		settings = {
			java = {
				autobuild = { enabled = true },
				signatureHelp = { enabled = true },
				contentProvider = { preferred = "fernflower" },
			},
		},
	})

	vim.lsp.config("efm", {
		filetypes = {
			"c",
			"cpp",
			"css",
			"go",
			"html",
			"java",
			"javascript",
			"javascriptreact",
			"json",
			"jsonc",
			"lua",
			"markdown",
			"python",
			"sh",
			"typescript",
			"typescriptreact",
			"typst",
			"vue",
			"svelte",
			"nix",
			"glsl",
      "nasm",
		},
		init_options = { documentFormatting = true },
		settings = {
			languages = {
				glsl = { clangfmt },
				c = { clangfmt },
				cpp = { clangfmt },
				css = { prettier_d },
				go = { gofumpt, go_revive },
				html = { prettier_d },
				java = { google_java_format },
				javascript = { eslint_d, prettier_d },
				javascriptreact = { eslint_d, prettier_d },
				json = { eslint_d, fixjson },
				jsonc = { eslint_d, fixjson },
				lua = { luacheck, stylua },
				markdown = { prettier_d },
				python = { flake8, black },
				sh = { shellcheck, shfmt },
				typescript = { eslint_d, prettier_d },
				typescriptreact = { eslint_d, prettier_d },
				typst = { prettypst },
				vue = { eslint_d, prettier_d },
				svelte = { eslint_d, prettier_d },
				nix = { nixpkgs_fmt },
        nasm = {nasmfmt},
			},
		},
	})
end

vim.lsp.enable({
	"lua_ls",
	"pyright",
	"bashls",
	"ts_ls",
	"gopls",
	"clangd",
	"omnisharp", -- C# LSP Server aktivieren
  "jdtls",
	"efm",
	"harper_ls",
	"marksman",
	"tinymist",
	"glslls",
  "zls",
})

return M
