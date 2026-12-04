---@meta
_G.vim = vim -- tell lua_ls that vim exists globally

-- turn off pearl provider
vim.g.loaded_perl_provider = 0

vim.o.number = true
vim.o.relativenumber = true
vim.o.wrap = false
vim.o.tabstop = 4
vim.o.swapfile = false
vim.o.signcolumn = "yes"
vim.o.winborder = "rounded"
vim.g.mapleader = " "
vim.diagnostic.config({
	virtual_text = false,
	signs = true,
	underline = true,
	update_in_insert = false,
})
vim.o.completeopt = "menuone,noinsert,noselect"  -- show even if one result, do not insert automatically, do not select automatically
vim.o.pumheight = 12							 -- max height of popup menu

vim.pack.add({
	{ src = "https://github.com/vague-theme/vague.nvim" }, -- theme
	{ src = "https://github.com/stevearc/oil.nvim" },	  -- file management
	{ src = "https://github.com/echasnovski/mini.pick" },  -- modal for fzf search
	{ src = "https://github.com/neovim/nvim-lspconfig" },  -- lsp server configs
	{ src = "https://github.com/hrsh7th/nvim-cmp" },	   -- automatic omni-complete
	{ src = "https://github.com/hrsh7th/cmp-nvim-lsp" },   -- automatic omni-complete
	{ src = "https://github.com/b0o/schemastore.nvim" },   -- json schema
	{ src = "https://github.com/akinsho/toggleterm.nvim" }, -- toggle multiple terminals during an editing session
	{ src = "https://github.com/mattn/emmet-vim" }, -- html css
	{ src = "https://github.com/roobert/tailwindcss-colorizer-cmp.nvim" },
	{ src = "https://github.com/Jezda1337/nvim-html-css" },
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	{ src = "https://github.com/tpope/vim-surround" },
	{ src = "https://github.com/nvim-lualine/lualine.nvim" },
	{ src = "https://github.com/catppuccin/nvim" }, -- theme
	{ src = "https://github.com/lewis6991/gitsigns.nvim" },
	{ src = "https://github.com/nvim-tree/nvim-web-devicons" },
	{ src = "https://github.com/akinsho/bufferline.nvim" },
	{ src = "https://github.com/refractalize/oil-git-status.nvim" },
	{ src = "https://github.com/stevearc/conform.nvim" } -- external formatters (respect project config)
})

require("conform").setup({
	formatters_by_ft = {
		php = { "php_cs_fixer" },
		sh = { "shfmt" },
		bash = { "shfmt" },
		yaml = { "prettier" },
	},
	formatters = {
		-- skip when project has no config, so default style is never imposed
		php_cs_fixer = { require_cwd = true },
	},
	default_format_opts = { lsp_format = "fallback", timeout_ms = 5000 },
})

local pick = require('mini.pick')

vim.keymap.set('n', '<leader>i', vim.lsp.buf.hover)
vim.keymap.set('n', '<leader>c', vim.diagnostic.open_float)
vim.keymap.set('n', '<leader>z', vim.diagnostic.goto_prev)
vim.keymap.set('n', '<leader>x', vim.diagnostic.goto_next)
vim.keymap.set('n', '<leader>w', ':write<CR>')
vim.keymap.set('n', '<leader>q', ':bdelete<CR>')
vim.keymap.set('n', '<leader>ff', function() require("conform").format() end)
vim.keymap.set('n', '<leader>fl', function() vim.lsp.buf.format({ async = false, timeout_ms = 5000 }) end, { desc = "Format with LSP" })
vim.keymap.set('n', '<leader>t', ":Pick files<CR>")
-- git grep searches tracked files only, including hidden ones (e.g. .github/)
local function grep_live()
	local in_git = vim.fn.system({ 'git', 'rev-parse', '--is-inside-work-tree' }):match('true')
	pick.builtin.grep_live({ tool = in_git and 'git' or nil })
end
vim.keymap.set('n', '<leader>r', grep_live)
vim.keymap.set('v', '<leader>r', function()
	local lines = vim.fn.getregion(vim.fn.getpos('v'), vim.fn.getpos('.'), { type = vim.fn.mode() })
	vim.cmd('normal! \27')
	local text = table.concat(lines, '\n')
	text = vim.fn.escape(text, [[\.^$*+?()[]{}|]])
	-- grep_live blocks until the picker closes, so set the query from a scheduled callback
	vim.schedule(function()
		pick.set_picker_query(vim.split(text, ''))
	end)
	grep_live()
end)
vim.keymap.set('n', '<leader>e', ":Oil<CR>")
vim.keymap.set('n', '<leader>b', ":Gitsigns toggle_current_line_blame<CR>")
vim.keymap.set('n', '<leader>n', ":Gitsigns next_hunk<CR>")
vim.keymap.set('n', '<leader>p', ":Gitsigns prev_hunk<CR>")
vim.keymap.set('n', '<leader>d', ":Gitsigns preview_hunk_inline<CR>")
vim.keymap.set('n', '<leader>s', ":Gitsigns stage_hunk<CR>")
vim.keymap.set('n', '<leader>o', ":Gitsigns undo_stage_hunk<CR>")
vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { noremap = true, silent = true })
vim.keymap.set('n', '<Tab>', ':bnext<CR>', { desc = "Next buffer" })
vim.keymap.set('n', '<S-Tab>', ':bprevious<CR>', { desc = "Previous buffer" })
vim.keymap.set('i', '<C-Space>', vim.lsp.buf.signature_help, { desc = "Show signature" })
vim.keymap.set('i', '<C-x>', '<C-x><C-o>', { desc = "Trigger omni-completion" })
vim.keymap.set('i', '<C-f>', '<C-x><C-f>', { desc = "Trigger file completion" })
vim.keymap.set('t', '<leader><Esc>', '<C-\\><C-n>', { noremap = true, silent = true })

vim.keymap.set("v", "<leader>t", function()
  local lines = vim.fn.getregion(vim.fn.getpos('v'), vim.fn.getpos('.'), { type = vim.fn.mode() })
  vim.cmd('normal! \27')
  local text = table.concat(lines, '\n')
  vim.cmd("terminal")
  local chan = vim.b.terminal_job_id
  vim.fn.chansend(chan, text .. "\nexit")
  vim.cmd("startinsert")
end, { desc = "Run selection in terminal" })

vim.opt.termguicolors = true
require("bufferline").setup({})

-- map file extensions for LSPs
vim.filetype.add({
  extension = {
	jsx = "javascriptreact",
	tsx = "typescriptreact"
  }
})

require("nvim-treesitter").setup({})

local treesitter_langs = {
  "html",
  "tsx",
  "javascript",
  "typescript",
  "css",
  "json",
  "lua",
  "php",
  "sql",
}
require("nvim-treesitter").install(treesitter_langs)

vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
	local lang = vim.treesitter.language.get_lang(ev.match)
	if not lang then
	  return
	end
	require("nvim-treesitter").install(lang)
	pcall(vim.treesitter.start)
  end,
})

require "html-css".setup({
  enable_on = { "html", "tsx", "javascriptreact", "typescriptreact", "css", "json" },
  style_sheets = {
	-- PATHS WITH FILES TO INCLUDE IN AUTOCOMPLETE
	"./node_modules/bootstrap/dist/css/bootstrap.min.css",
  },
})

-- Enable Emmet for HTML, JSX, and CSS
vim.g.user_emmet_install_global = 0 -- disable global installation
vim.g.user_emmet_mode = "i"		 -- activate in insert mode
vim.g.user_emmet_expandabbr_key = "<C-y>" -- key to expand abbreviation
vim.g.user_emmet_settings = {
	javascript = {
		extends = "html",
	},
	["typescript.jsx"] = {
		extends = "html",
	},
}

require "toggleterm".setup({
  size = 20,
  open_mapping = [[<c-\>]],
  hide_numbers = true,
  shade_filetypes = {},
  shade_terminals = true,
  shading_factor = 2,
  start_in_insert = true,
  insert_mappings = true,
  persist_size = true,
  direction = "float",
  close_on_exit = true,
})
local function pick_feed(key, n)
	return function()
		local keys = vim.api.nvim_replace_termcodes(key, true, false, true)
		vim.api.nvim_feedkeys(keys:rep(n), 'mt', false)
	end
end
-- copy marked (or current) picker items as relative/absolute paths
local function copy_picker_paths(absolute)
	return function()
		local matches = MiniPick.get_picker_matches()
		if not matches then return end
		local items = #matches.marked > 0 and matches.marked or { matches.current }
		local cwd = (MiniPick.get_picker_opts().source or {}).cwd or vim.fn.getcwd()
		local paths = {}
		for _, item in ipairs(items) do
			local path = type(item) == 'table' and (item.path or item[1]) or item
			if type(path) == 'string' then
				path = path:gsub('^(.-):%d+:%d+:.*$', '%1') -- strip grep line:col suffix
				local full = vim.fn.fnamemodify(path:sub(1, 1) == '/' and path or (cwd .. '/' .. path), ':p')
				table.insert(paths, absolute and full or vim.fn.fnamemodify(full, ':.'))
			end
		end
		if #paths == 0 then return end
		local text = table.concat(paths, '\n')
		vim.fn.setreg('+', text)
		vim.fn.setreg('"', text)
		vim.notify('Copied ' .. #paths .. (absolute and ' absolute' or ' relative') .. ' path(s)')
	end
end
require "mini.pick".setup({ -- turn on modal for fzf search
	mappings = {
		page_down = { char = '<PageDown>', func = pick_feed('<C-n>', 10) },
		page_up = { char = '<PageUp>', func = pick_feed('<C-p>', 10) },
		to_start = { char = '<Home>', func = pick_feed('<C-g>', 1) },
		to_end = { char = '<End>', func = pick_feed('<C-g><C-p>', 1) },
		choose_marked = '<C-q>',
		copy_rel_paths = { char = '<C-y>', func = copy_picker_paths(false) },
		copy_abs_paths = { char = '<C-S-y>', func = copy_picker_paths(true) },
	},
})
require "oil".setup({		-- turn on oil
  keymaps = {
	["<BS>"] = "actions.parent",  -- Backspace goes up
	["<Esc>"] = "actions.close",  -- pressing Esc closes Oil
  },
  view_options = {
	show_hidden = true,
  },
  win_options = {
	signcolumn = "yes:2", -- add column for git status
  }
})
-- Mark two files (Oil entry under cursor, or current buffer) and diff them
local diff_mark = nil
local function mark_path()
  if vim.bo.filetype == "oil" then
	local entry = require("oil").get_cursor_entry()
	local dir = require("oil").get_current_dir()
	if not entry or not dir or entry.type ~= "file" then return nil end
	return dir .. entry.name
  end
  local p = vim.api.nvim_buf_get_name(0)
  return p ~= "" and p or nil
end
vim.keymap.set('n', '<leader>m', function()
  local p = mark_path()
  if not p then return vim.notify("No file to mark", vim.log.levels.WARN) end
  if not diff_mark then
	diff_mark = p
	return vim.notify("Marked for diff: " .. p)
  end
  if diff_mark == p then return vim.notify("Already marked; pick a different file", vim.log.levels.WARN) end
  local first = diff_mark
  diff_mark = nil
  vim.cmd("tabedit " .. vim.fn.fnameescape(first))
  vim.cmd("vert diffsplit " .. vim.fn.fnameescape(p))
end, { desc = "Mark file / diff with marked file" })
vim.keymap.set('n', '<leader>M', function()
  diff_mark = nil
  vim.cmd("diffoff!")
  vim.notify("Diff mark cleared")
end, { desc = "Clear diff mark" })
require("oil-git-status").setup({
  show_ignored = true,
})
require('lualine').setup {
  options = {
	icons_enabled = true,
	theme = 'iceberg_dark',
--	component_separators = { left = '', right = ''},
--	section_separators = { left = '', right = ''},
	component_separators = { left = '', right = ''},
	section_separators = { left = '', right = ''},
	disabled_filetypes = {
	  statusline = {},
	  winbar = {},
	},
	ignore_focus = {},
	always_divide_middle = true,
	always_show_tabline = true,
	globalstatus = false,
	refresh = {
	  statusline = 1000,
	  tabline = 1000,
	  winbar = 1000,
	  refresh_time = 16, -- ~60fps
	  events = {
		'WinEnter',
		'BufEnter',
		'BufWritePost',
		'SessionLoadPost',
		'FileChangedShellPost',
		'VimResized',
		'Filetype',
		'CursorMoved',
		'CursorMovedI',
		'ModeChanged',
	  },
	}
  },
  sections = {
	lualine_a = {'mode'},
	lualine_b = {'branch', 'diff', 'diagnostics'},
	lualine_c = {{'filename', path = 2, short = false}},
	lualine_x = {'encoding', 'fileformat', 'filetype'},
	lualine_y = {'progress'},
	lualine_z = {'location'}
  },
  inactive_sections = {
	lualine_a = {},
	lualine_b = {},
	lualine_c = {{'filename', path = 2, short = false}},
	lualine_x = {'location'},
	lualine_y = {},
	lualine_z = {}
  },
  tabline = {},
  winbar = {},
  inactive_winbar = {},
  extensions = {}
}

-- LAZY GIT
local Terminal = require("toggleterm.terminal").Terminal
local lazygit = Terminal:new({
  cmd = "lazygit",
  hidden = true,
  direction = "float",
})
vim.keymap.set("n", "<leader>g", function()
  lazygit:toggle()
end)

vim.lsp.config("ts_ls", {
  filetypes = {
	"javascript",
	"javascriptreact",
	"typescript",
	"typescriptreact",
  },
})
vim.lsp.config("eslint", {
  filetypes = {
	"javascript",
	"javascriptreact",
	"typescript",
	"typescriptreact",
  },
})

local function has_ruff_in_pyproject(pyproject)
  if vim.uv.fs_stat(pyproject) == nil then
	return false
  end

  local content = table.concat(vim.fn.readfile(pyproject), "\n")
  return content:match("%[tool%.ruff%]") ~= nil
	or content:match("%[tool%.ruff%..-%]") ~= nil
end

local function has_ruff_config_in_dir(dir)
  if vim.uv.fs_stat(dir .. "/ruff.toml") or vim.uv.fs_stat(dir .. "/.ruff.toml") then
	return true
  end

  return has_ruff_in_pyproject(dir .. "/pyproject.toml")
end

local function resolve_ruff_root(bufnr)
  local fname = vim.api.nvim_buf_get_name(bufnr)
  if type(fname) ~= "string" or fname == "" then
	return nil
  end

  if fname:match("^file://") then
	fname = vim.uri_to_fname(fname)
  end

  if fname:match("^[%a][%w+.-]*://") then
	return nil
  end

  local start = vim.fs.dirname(fname)
  if type(start) ~= "string" or start == "" then
	return nil
  end

  if has_ruff_config_in_dir(start) then
	return start
  end

  for dir in vim.fs.parents(start) do
	if has_ruff_config_in_dir(dir) then
	  return dir
	end
  end

  return nil
end

local function find_ruff_executable(root_dir)
  if type(root_dir) == "string" and root_dir ~= "" then
	for _, venv in ipairs({ ".venv", "venv" }) do
	  local ruff = root_dir .. "/" .. venv .. "/bin/ruff"
	  if vim.uv.fs_stat(ruff) then
		return ruff
	  end
	end
  end

  if vim.fn.executable("ruff") == 1 then
	return "ruff"
  end

  return nil
end

vim.lsp.config("ruff", {
  root_dir = function(bufnr, on_dir)
	on_dir(resolve_ruff_root(bufnr))
  end,
  cmd = function(dispatchers, config)
	local ruff = find_ruff_executable(config.root_dir)
	if not ruff then
	  vim.notify("ruff executable not found for " .. tostring(config.root_dir), vim.log.levels.WARN)
	  return nil
	end

	return vim.lsp.rpc.start({ ruff, "server" }, dispatchers, {
	  cwd = config.cmd_cwd,
	  env = config.cmd_env,
	  detached = config.detached,
	})
  end,
})

vim.lsp.config("yamlls", {
  settings = {
	yaml = {
	  validate = true,
	  format = { enable = false }, -- formatting is done by prettier via conform
	  schemaStore = { enable = false, url = "" }, -- use schemastore.nvim instead
	  schemas = require("schemastore").yaml.schemas(),
	},
  },
})

vim.lsp.enable({ "lua_ls", "eslint", "ts_ls", "pyright", "ruff", "jsonls", "tailwindcss", "intelephense", "bashls", "sqls", "yamlls" }) -- turn on linters
vim.lsp.config('lspconfig', {})

require("catppuccin").setup({
	flavour = "mocha", -- options: "latte" (light), "frappe", "macchiato", "mocha" (dark)
	background = { -- Optional: force Neovim background
		light = "latte",
		dark = "mocha",
	},
	-- You can also enable transparency or styles here
	transparent_background = false,
	term_colors = true,
	styles = {
		comments = { "italic" },
		functions = { "bold" },
	},
	color_overrides = {
		mocha = {
			base = "#1e1e2e",	  -- default background
			mantle = "#181825",	-- darker background
			crust = "#11111b",	 -- darkest background
		},
	},
})
vim.cmd("colorscheme catppuccin")
vim.cmd(":hi statusline guibg=NONE")

-- Minimal nvim-cmp setup (auto-triggers on typing, LSP only)
local cmp = require("cmp")
cmp.setup({
  snippet = { expand = function() vim.notify("No snippets used", vim.log.levels.WARN) end },  -- Disable snippets
  mapping = cmp.mapping.preset.insert({
	["<C-Space>"] = cmp.mapping.complete(),  -- Manual trigger if needed
	["<C-e>"] = cmp.mapping.abort(),
	["<CR>"] = cmp.mapping.confirm({ select = true }),  -- Enter to confirm
	["<Tab>"] = cmp.mapping.select_next_item(),
	["<S-Tab>"] = cmp.mapping.select_prev_item(),
	-- Scroll popup menu by page
	["<PageUp>"] = cmp.mapping(function(fallback)
		if cmp.visible() then
			cmp.select_prev_item({ behavior = cmp.SelectBehavior.Select, count = 12 })
		else
			fallback()
		end
	end, { "i", "s" }),
	["<PageDown>"] = cmp.mapping(function(fallback)
		if cmp.visible() then
			cmp.select_next_item({ behavior = cmp.SelectBehavior.Select, count = 12 })
		else
			fallback()
		end
	end, { "i", "s" }),
  }),
  sources = cmp.config.sources({
	{ name = "nvim_lsp" },  -- Your Pyright/lua_ls completions
	{ name = "buffer" },	-- Optional: from current buffer (add if you want)
	{ name = "emmet" },
	{ name = "html-css" },
  }),
  completion = {
	completeopt = "menu,menuone,noinsert,noselect",  -- Modern popup behavior
  },
  window = {
	completion = cmp.config.window.bordered(),  -- Optional: pretty border
	documentation = cmp.config.window.bordered(),
  },
})

-- Tell LSP to use cmp (add to your existing LspAttach callback)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
	local client = vim.lsp.get_client_by_id(args.data.client_id)
	if client and client:supports_method("textDocument/completion") then  -- ← Changed here: added colon
	  vim.bo[args.buf].omnifunc = "v:lua.vim.lsp.omnifunc"
	  require("cmp_nvim_lsp").default_capabilities(client.server_capabilities)  -- If you added this from my last suggestion
	end
  end,
})

-- The single most important option for Python/Django
vim.lsp.config('pyright', {
  -- Server-specific settings. See `:help lsp-quickstart`
  settings = {
	python = {
	  analysis = {
		-- This is the magic switch that makes Pyright show parameter names
		autoImportCompletions = true,
		-- This makes it suggest parameter names while you type inside (…)
		inlayHints = {
		  functionLikeParameterNames = true,   -- ← shows max_length= while typing
		  variableTypes = true,
		},
	  },
	},
  },
})

-- JSON
vim.lsp.config("jsonls", {
	settings = {
		json = {
			validate = true,  -- enable built-in JSON validation
			schemas = {
				{
					description = "package.json",
					fileMatch = { "package.json" },
					url = "https://json.schemastore.org/package.json",
				},
				{
					description = "tsconfig.json",
					fileMatch = { "tsconfig.json", "tsconfig.*.json" },
					url = "https://json.schemastore.org/tsconfig.json",
				},
			},
		},
	},
})

-- polecenie na agenta kursora w pliku
vim.api.nvim_create_user_command("Agent", function(opts)
  local file = vim.fn.expand("%")
  local line = vim.fn.line(".")
  local prompt = opts.args

  local cmd = string.format(
	"cursor-agent \"%s (file: %s line: %d)\"",
	prompt, file, line
  )

  vim.cmd("split | terminal " .. cmd)
end, { nargs = "+" })
