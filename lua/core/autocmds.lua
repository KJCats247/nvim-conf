-- ============================================================================
-- AUTOCMDS
-- ============================================================================

local augroup = vim.api.nvim_create_augroup("UserConfig", { clear = true })

vim.api.nvim_create_autocmd("BufNewFile", {
	pattern = "*.h",
	callback = function()
		local filename = vim.fn.expand("%:t")

		local macro_name = string.upper(filename):gsub("%.", "_")

		local lines = {
			"#ifndef " .. macro_name,
			"#define " .. macro_name,
			"",
			"#endif // !" .. macro_name,
		}

		vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)

		vim.api.nvim_win_set_cursor(0, { 3, 0 })
	end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = "nasm",
  callback = function(args)
    vim.treesitter.start(args.buf, "nasm")
    vim.bo[args.buf].syntax = ""
  end,
})


vim.api.nvim_create_autocmd("BufNewFile", {
	pattern = "*.java",
	callback = function()
		local class_name = vim.fn.expand("%:t:r")
		local lines = {}

		if class_name == "Main" then
			lines = {
				"public class Main {",
				"    public static void main(String[] args) {",
				"        ",
				"    }",
				"}",
			}
		else
			lines = {
				"public class " .. class_name .. " {",
				"    ",
				"}",
			}
		end

		vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)

		if class_name == "Main" then
			vim.api.nvim_win_set_cursor(0, { 3, 8 })
		else
			vim.api.nvim_win_set_cursor(0, { 2, 4 })
		end
	end,
})


vim.api.nvim_create_autocmd("BufWritePre", {
	group = augroup,
	pattern = {
		"*.lua",
		"*.py",
		"*.go",
		"*.js",
		"*.jsx",
		"*.ts",
		"*.tsx",
		"*.json",
		"*.css",
		"*.scss",
		"*.html",
		"*.sh",
		"*.bash",
		"*.zsh",
		"*.c",
		"*.cpp",
		"*.h",
		"*.hpp",
    "*.nix",
    "*.java",
	},
	callback = function(args)
		-- avoid formatting non-file buffers (helps prevent weird write prompts)
		if vim.bo[args.buf].buftype ~= "" then
			return
		end
		if not vim.bo[args.buf].modifiable then
			return
		end
		if vim.api.nvim_buf_get_name(args.buf) == "" then
			return
		end

		local has_efm = true
		for _, c in ipairs(vim.lsp.get_clients({ bufnr = args.buf })) do
			if c.name == "efm" then
				has_efm = true
				break
			end
		end
		if not has_efm then
			return
		end

		pcall(vim.lsp.buf.format, {
			bufnr = args.buf,
			timeout_ms = 2000,
			filter = function(c)
				return c.name == "efm"
			end,
		})
	end,
})

-- Neovim Spellcheck
vim.api.nvim_create_autocmd("FileType", {
	pattern = { "markdown", "text" },
	callback = function()
		vim.opt_local.spell = true
		vim.opt_local.spelllang = { "de_de", "en_us" }
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "java" },
	callback = function()
    vim.opt_local.tabstop = 4
    vim.opt_local.shiftwidth = 4
    vim.opt_local.softtabstop = 4
	end,
})

vim.api.nvim_create_autocmd("User", {
  pattern = "PackAddPost",
  callback = function(args)
    if args.data and args.data.name == "math-conceal.nvim" then
      local path = args.data.dir
      vim.system({ "cargo", "build", "--release", "--manifest-path", "service/Cargo.toml" }, { cwd = path })
    end
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
    pattern = "*.zig",
    callback = function()
        vim.lsp.buf.format({ timeout_ms = 2000 })
    end,
})

vim.api.nvim_create_autocmd("LspAttach", {
	callback = function(args)
		local client = vim.lsp.get_client_by_id(args.data.client_id)
		if client and client.name == "harper_ls" and vim.bo[args.buf].filetype == "markdown" then
			vim.lsp.buf_detach_client(args.buf, client.id)
		end
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = { "typst" },
	callback = function()
		vim.opt_local.spell = true
		vim.opt_local.spelllang = { "de_de", "en_us" }

		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.synmaxcol = 1000
	end,
})

-- highlight yanked text
vim.api.nvim_create_autocmd("TextYankPost", {
	group = augroup,
	callback = function()
		vim.hl.on_yank()
	end,
})

-- return to last cursor position
vim.api.nvim_create_autocmd("BufReadPost", {
	group = augroup,
	desc = "Restore last cursor position",
	callback = function()
		if vim.o.diff then -- except in diff mode
			return
		end

		local last_pos = vim.api.nvim_buf_get_mark(0, '"') -- {line, col}
		local last_line = vim.api.nvim_buf_line_count(0)

		local row = last_pos[1]
		if row < 1 or row > last_line then
			return
		end

		pcall(vim.api.nvim_win_set_cursor, 0, last_pos)
	end,
})

-- wrap, linebreak and spellcheck on markdown and text files
vim.api.nvim_create_autocmd("FileType", {
	group = augroup,
	pattern = { "markdown", "text", "gitcommit" },
	callback = function()
		vim.opt_local.signcolumn = "no"
		vim.opt_local.wrap = true
		vim.opt_local.linebreak = true
		vim.opt_local.spell = true
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	group = augroup,
	pattern = { "rust" },
	callback = function()
		vim.opt_local.colorcolumn = "100"
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	pattern = "*",
	callback = function()
		vim.opt_local.formatoptions:remove({ "c", "r", "o" })
	end,
})
