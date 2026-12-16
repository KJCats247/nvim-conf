local M = {}

-- ============================================================================
-- PLUGINS (vim.pack)
-- ============================================================================
vim.pack.add({
	"https://www.github.com/lewis6991/gitsigns.nvim",
	"https://www.github.com/echasnovski/mini.nvim",
	"https://www.github.com/ibhagwan/fzf-lua",
	"https://www.github.com/nvim-tree/nvim-tree.lua",
	{
		src = "https://github.com/nvim-treesitter/nvim-treesitter",
		branch = "main",
		build = ":TSUpdate",
	},

	-- Dashboards & Animations
	"https://github.com/goolord/alpha-nvim",

	-- Language Server Protocols
	"https://www.github.com/neovim/nvim-lspconfig",
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/creativenull/efmls-configs-nvim",
	{
		src = "https://github.com/saghen/blink.cmp",
		version = vim.version.range("1.*"),
	},
	"https://github.com/Kaiser-Yang/blink-cmp-dictionary",
	"https://github.com/L3MON4D3/LuaSnip",
	"https://github.com/folke/zen-mode.nvim",
	"https://github.com/nvim-lua/plenary.nvim",

	-- Debugger C
	"https://github.com/mfussenegger/nvim-dap",
	"https://github.com/rcarriga/nvim-dap-ui",
	"https://github.com/theHamsta/nvim-dap-virtual-text",
	"https://github.com/nvim-neotest/nvim-nio",

	-- Typst Preview
	{
		src = "https://github.com/chomosuke/typst-preview.nvim",
		build = function()
			require("typst-preview").update()
		end,
	},

	-- Markdown
	"https://github.com/MeanderingProgrammer/render-markdown.nvim",
  "https://github.com/3rd/image.nvim",
  "https://github.com/pxwg/math-conceal.nvim",

  -- Hex Colors
  "https://github.com/brenoprata10/nvim-highlight-colors",
})

-- ============================================================================
-- PLUGIN CONFIGS
-- ============================================================================
local setup_treesitter = function()
	local status_ok, configs = pcall(require, "nvim-treesitter.configs")
	if not status_ok then
		return
	end

	configs.setup({
		ensure_installed = {
			"vim",
			"vimdoc",
			"rust",
			"c",
			"cpp",
			"go",
			"html",
			"css",
			"javascript",
			"json",
			"lua",
			"markdown",
			"markdown_inline",
			"python",
			"typescript",
			"vue",
			"svelte",
			"bash",
      "latex",
			"typst",
			"nix",
		},
		sync_install = false,
		auto_install = true,
		highlight = {
			enable = true,
			additional_vim_regex_highlighting = false,
		},
	})
end

setup_treesitter()

require("fzf-lua").setup({})
vim.keymap.set("n", "<leader>ff", function()
	require("fzf-lua").files()
end, { desc = "FZF Files" })
vim.keymap.set("n", "<leader>fg", function()
	require("fzf-lua").live_grep()
end, { desc = "FZF Live Grep" })
vim.keymap.set("n", "<leader>fb", function()
	require("fzf-lua").buffers()
end, { desc = "FZF Buffers" })
vim.keymap.set("n", "<leader>fh", function()
	require("fzf-lua").help_tags()
end, { desc = "FZF Help Tags" })
vim.keymap.set("n", "<leader>fx", function()
	require("fzf-lua").diagnostics_document()
end, { desc = "FZF Diagnostics Document" })
vim.keymap.set("n", "<leader>fX", function()
	require("fzf-lua").diagnostics_workspace()
end, { desc = "FZF Diagnostics Workspace" })

require("mini.ai").setup({})
require("mini.comment").setup({})
require("mini.move").setup({})
require("mini.surround").setup({})
require("mini.cursorword").setup({})
require("mini.indentscope").setup({})
-- require("mini.pairs").setup({})
require("mini.trailspace").setup({})
require("mini.bufremove").setup({})
require("mini.notify").setup({})
require("mini.icons").setup({})

local alpha = require("alpha")
local dashboard = require("alpha.themes.dashboard")

dashboard.section.header.val = {}

dashboard.section.buttons.val = {
	dashboard.button("f", "  Find File", ":FzfLua files<CR>"),
	dashboard.button("g", "  Live Grep", ":FzfLua live_grep<CR>"),
	dashboard.button("e", "  Explore", ":Explore<CR>"),
	dashboard.button("n", "  New Buffer", ":edit new<CR>"),
	dashboard.button("c", "  Edit Config", ":e ~/.config/nvim/<CR>"),
	dashboard.button("q", "  Quit Neovim", ":qa<CR>"),
}

dashboard.section.footer.val = { "Work smarter and harder" }

alpha.setup(dashboard.config)

require("gol-alpha-dashboard")

-- ============================================================================

require("gitsigns").setup({
	signs = {
		add = { text = "▐" },
		change = { text = "▐" },
		delete = { text = "▐" },
		topdelete = { text = "◖" },
		changedelete = { text = "●" },
		untracked = { text = "○" },
	},
	signcolumn = true,
	current_line_blame = false,
})

require("zen-mode").setup({
	window = {
		backdrop = 1,
		width = 80,
		options = {
			signcolumn = "no",
			number = false,
			relativenumber = false,
			foldcolumn = "0",
			list = false,
		},
	},
	plugins = {
		gitsigns = { enabled = true },
		tmux = { enabled = false },
	},
})

vim.keymap.set("n", "<leader>z", function()
	require("zen-mode").toggle()
end, { desc = "Toggle Zen Mode" })

require("mason").setup({})

vim.keymap.set("n", "]g", function()
	require("gitsigns").next_hunk()
end, { desc = "Next git hunk" })
vim.keymap.set("n", "[g", function()
	require("gitsigns").prev_hunk()
end, { desc = "Previous git hunk" })
vim.keymap.set("n", "<leader>gs", function()
	require("gitsigns").stage_hunk()
end, { desc = "Stage hunk" })
vim.keymap.set("n", "<leader>gr", function()
	require("gitsigns").reset_hunk()
end, { desc = "Reset hunk" })
vim.keymap.set("n", "<leader>gp", function()
	require("gitsigns").preview_hunk()
end, { desc = "Preview hunk" })
vim.keymap.set("n", "<leader>gb", function()
	require("gitsigns").blame_line({ full = true })
end, { desc = "Blame line" })
vim.keymap.set("n", "<leader>gB", function()
	require("gitsigns").toggle_current_line_blame()
end, { desc = "Toggle inline blame" })
vim.keymap.set("n", "<leader>gd", function()
	require("gitsigns").diffthis()
end, { desc = "Diff this" })

-- Debugger C
local dap = require("dap")
local dapui = require("dapui")

require("nvim-dap-virtual-text").setup({})
dapui.setup()

dap.adapters.gdb = {
	type = "executable",
	command = "gdb",
	args = { "-i", "dap" },
}

dap.configurations.c = {
	{
		name = "Launch",
		type = "gdb",
		request = "launch",
		program = function()
			return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
		end,
		cwd = "${workspaceFolder}",
		stopAtBeginningOfMainSubprogram = false,
	},
}

dap.configurations.asm = {
	{
		name = "Launch File",
		type = "gdb",
		request = "launch",
		program = function()
			return vim.fn.input("Path to executable: ", vim.fn.getcwd() .. "/", "file")
		end,
		cwd = "${workspaceFolder}",
		stopAtBeginningOfMainSubprogram = true,
	},
}
dap.configurations.nasm = dap.configurations.asm

dap.listeners.after.event_initialized["dapui_config"] = function()
	dapui.open()
end
dap.listeners.before.event_terminated["dapui_config"] = function()
	dapui.close()
end
dap.listeners.before.event_exited["dapui_config"] = function()
	dapui.close()
end

vim.keymap.set("n", "<F5>", function()
	dap.continue()
end, { desc = "Debug: Start/Continue" })
vim.keymap.set("n", "<F10>", function()
	dap.step_over()
end, { desc = "Debug: Step Over" })
vim.keymap.set("n", "<F11>", function()
	dap.step_into()
end, { desc = "Debug: Step Into" })
vim.keymap.set("n", "<leader>db", function()
	dap.toggle_breakpoint()
end, { desc = "Debug: Toggle Breakpoint" })
vim.keymap.set("n", "<leader>du", function()
	dapui.toggle()
end, { desc = "Debug: Toggle UI" })

require("image").setup({
  backend = "kitty",
  integrations = {
    markdown = {
      enabled = true,
      clear_in_insert_mode = false,
      download_remote_images = true,
      only_render_image_at_cursor = false,
      filetypes = { "markdown", "vimwiki" },
    },
  },
  max_width = 100,
  max_height = 12,
  max_height_window_percentage = math.huge,
  max_width_window_percentage = math.huge,
  window_overlap_clear_enabled = false,
  window_overlap_clear_ft_ignore = { "cmp_menu", "cmp_docs", "" },
})

 require("render-markdown").setup({
   completions = { lsp = { enabled = true } },
   render_modes = true,
   anti_conceal = {
     enabled = true,
     disabled_modes = false,
     above = 0,
     below = 0,
     ignore = {
       code_background = true,
       indent = true,
       sign = true,
       virtual_lines = true,
     },
   },
--   latex = {
--     enabled = true,
--     render_modes = true,
--     highlight = "RenderMarkdownMath",
--     position = "center",
--     top_pad = 0,
--     bottom_pad = 0,
--     converter = "", -- Nutzt intern typst + image.nvim
--   },
 })

require("math-conceal").setup({
  conceal = {
    "greek",
    "script",
    "math",
    "font",
    "delim",
    "phy",
  },
  render = {
    enabled = true,
    backend = "image.nvim", -- Oder passend zu deinem Terminal-Backend (z.B. image.nvim)
  },
})

-- Hex Colors
require("nvim-highlight-colors").setup({
  render = "background", -- oder "virtual"
  enable_named_colors = false,
})

return M
