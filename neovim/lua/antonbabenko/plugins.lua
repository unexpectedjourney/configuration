-----------------------------------------------------------------------
-- 1. Bootstrap lazy.nvim --------------------------------------------
-----------------------------------------------------------------------
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable",
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

-----------------------------------------------------------------------
-- 2. Plugin specification -------------------------------------------
-----------------------------------------------------------------------
require("lazy").setup({

	---------------------------------------------------------------------
	-- Telescope --------------------------------------------------------
	---------------------------------------------------------------------
	{
		"nvim-telescope/telescope.nvim",
		version = "*",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{
				"nvim-telescope/telescope-fzf-native.nvim",
				build = "make",
				cond = vim.fn.executable("make") == 1,
			},
		},
		config = function()
			local telescope = require("telescope")
			local builtin = require("telescope.builtin")
			local actions = require("telescope.actions")

			telescope.setup({
				defaults = { mappings = { i = { ["<esc>"] = actions.close } } },
			})
			pcall(telescope.load_extension, "fzf")

			vim.keymap.set("n", "<leader>ff", builtin.find_files, {})
			vim.keymap.set("n", "<leader>fg", builtin.live_grep, {})
			vim.keymap.set("n", "<leader>fb", builtin.buffers, {})
			vim.keymap.set("n", "<leader>fh", builtin.help_tags, {})
		end,
	},

	---------------------------------------------------------------------
	-- colourscheme -----------------------------------------
	---------------------------------------------------------------------
    {
        "vague-theme/vague.nvim",
        lazy = false, -- make sure we load this during startup if it is your main colorscheme
        priority = 1000, -- make sure to load this before all the other plugins
        config = function()
            -- NOTE: you do not need to call setup if you don't want to.
            require("vague").setup({
                -- optional configuration here
            })
            vim.cmd("colorscheme vague")
        end
    },

	---------------------------------------------------------------------
	-- Treesitter -------------------------------------------------------
	---------------------------------------------------------------------
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		build = ":TSUpdate",
		config = function()
			local parsers = {
				"bash",
				"c",
				"lua",
				"vim",
				"vimdoc",
				"query",
				"python",
				"javascript",
				"typescript",
				"html",
				"css",
				"json",
				"yaml",
				"markdown",
				"markdown_inline",
			}
			require("nvim-treesitter").install(parsers)

			-- Highlighting: start treesitter for any filetype with an available parser
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("ts_highlight", { clear = true }),
				callback = function(args)
					pcall(vim.treesitter.start, args.buf)
				end,
			})
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		branch = "main",
		lazy = false,
		dependencies = { "nvim-treesitter/nvim-treesitter" },
		config = function()
			require("nvim-treesitter-textobjects").setup({
				select = { lookahead = true },
				move = { set_jumps = true },
			})

			local select = require("nvim-treesitter-textobjects.select")
			for keys, query in pairs({
				aa = "@parameter.outer",
				ia = "@parameter.inner",
				af = "@function.outer",
				["if"] = "@function.inner",
			}) do
				vim.keymap.set({ "x", "o" }, keys, function()
					select.select_textobject(query, "textobjects")
				end, { desc = "TS select " .. query })
			end

			local move = require("nvim-treesitter-textobjects.move")
			local moves = {
				goto_next_start = { ["]a"] = "@parameter.outer", ["]f"] = "@function.outer" },
				goto_next_end = { ["]A"] = "@parameter.outer", ["]F"] = "@function.outer" },
				goto_previous_start = { ["[a"] = "@parameter.outer", ["[f"] = "@function.outer" },
				goto_previous_end = { ["[A"] = "@parameter.outer", ["[F"] = "@function.outer" },
			}
			for fn, maps in pairs(moves) do
				for keys, query in pairs(maps) do
					vim.keymap.set({ "n", "x", "o" }, keys, function()
						move[fn](query, "textobjects")
					end, { desc = "TS " .. fn .. " " .. query })
				end
			end
		end,
	},

	{ "tpope/vim-commentary", event = "VeryLazy" },

	---------------------------------------------------------------------
	-- Mason + LSP ------------------------------------------------------
	---------------------------------------------------------------------
	{ "mason-org/mason.nvim", build = ":MasonUpdate", config = true },

	{
		"mason-org/mason-lspconfig.nvim",
		version = "^2",
		dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig", "hrsh7th/cmp-nvim-lsp" },
		config = function()
			-- 1. capabilities (applied to every server) -----------------------
			vim.lsp.config("*", {
				capabilities = require("cmp_nvim_lsp").default_capabilities(),
			})

			-- 2. keymaps on attach ----------------------------------------------
			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
				callback = function(args)
					local map, opts = vim.keymap.set, { buffer = args.buf, silent = true }

					map("n", "<space>,", function()
						vim.diagnostic.jump({ count = -1, float = true })
					end, opts)
					map("n", "<space>;", function()
						vim.diagnostic.jump({ count = 1, float = true })
					end, opts)
					map("n", "<space>a", vim.lsp.buf.code_action, opts)
					map("n", "<space>d", vim.lsp.buf.definition, opts)
					map("n", "<space>h", vim.lsp.buf.hover, opts)
					map("n", "<space>m", vim.lsp.buf.rename, opts)
					map("n", "<space>r", vim.lsp.buf.references, opts)
					map("n", "<space>s", vim.lsp.buf.document_symbol, opts)
					-- ruff LSP (auto-enabled, replaces none-ls ruff) is for diagnostics
					-- only; python formatting stays with black/isort via none-ls
					map("n", "<space>f", function()
						vim.lsp.buf.format({
							filter = function(c)
								return c.name ~= "ruff"
							end,
						})
					end, opts)
				end,
			})

			-- 3. servers (merged with nvim-lspconfig's lsp/*.lua defaults) ------
			local servers = {
				lua_ls = {
					settings = {
						Lua = {
							diagnostics = { globals = { "vim" } },
							workspace = { checkThirdParty = false },
						},
					},
				},
				clangd = {},
				pylsp = {},
			}
			for name, opts in pairs(servers) do
				vim.lsp.config(name, opts)
			end

			-- installs servers and calls vim.lsp.enable() for installed ones
			require("mason-lspconfig").setup({
				ensure_installed = { "lua_ls", "clangd", "pylsp" },
				-- stylua formats via none-ls; don't also run it as an LSP
				automatic_enable = { exclude = { "stylua" } },
			})

			-- 4. diagnostics look ----------------------------------------------
			vim.diagnostic.config({
				virtual_text = true,
				signs = {
					text = {
						[vim.diagnostic.severity.ERROR] = "E",
						[vim.diagnostic.severity.WARN] = "W",
						[vim.diagnostic.severity.INFO] = "I",
						[vim.diagnostic.severity.HINT] = "H",
					},
				},
			})
		end,
	},

	---------------------------------------------------------------------
	-- Completion -------------------------------------------------------
	---------------------------------------------------------------------
	{
		"hrsh7th/nvim-cmp",
		dependencies = {
			"L3MON4D3/LuaSnip",
			"rafamadriz/friendly-snippets",
			"hrsh7th/cmp-buffer",
			"hrsh7th/cmp-path",
			"saadparwaiz1/cmp_luasnip",
			"hrsh7th/cmp-nvim-lua",
			"hrsh7th/cmp-nvim-lsp",
		},
		config = function()
			local cmp, luasnip = require("cmp"), require("luasnip")
			require("luasnip.loaders.from_vscode").lazy_load()

			cmp.setup({
				snippet = {
					expand = function(a)
						luasnip.lsp_expand(a.body)
					end,
				},
				mapping = cmp.mapping.preset.insert({
					["<C-b>"] = cmp.mapping.scroll_docs(-4),
					["<C-f>"] = cmp.mapping.scroll_docs(4),
					["<C-e>"] = cmp.mapping.abort(),
					["<C-Space>"] = cmp.mapping.complete(),
					["<CR>"] = cmp.mapping.confirm({ select = true }),
					["<Tab>"] = cmp.mapping(function(fb)
						if cmp.visible() then
							cmp.select_next_item()
						elseif luasnip.expand_or_jumpable() then
							luasnip.expand_or_jump()
						else
							fb()
						end
					end, { "i", "s" }),
					["<S-Tab>"] = cmp.mapping(function(fb)
						if cmp.visible() then
							cmp.select_prev_item()
						elseif luasnip.jumpable(-1) then
							luasnip.jump(-1)
						else
							fb()
						end
					end, { "i", "s" }),
				}),
				sources = cmp.config.sources(
					{ { name = "nvim_lsp" }, { name = "luasnip" }, { name = "nvim_lua" } },
					{ { name = "buffer" }, { name = "path" } }
				),
			})
		end,
	},

	---------------------------------------------------------------------
	-- Formatter / linter bridge ---------------------------------------
	---------------------------------------------------------------------
	{
		"nvimtools/none-ls.nvim",
		event = "VeryLazy",
		config = function()
			local nls = require("null-ls") -- module name is still 'null-ls'
			nls.setup({
				sources = {
					nls.builtins.formatting.stylua,
					nls.builtins.formatting.black,
					nls.builtins.formatting.isort,
					nls.builtins.formatting.clang_format,
				},
			})
		end,
	},
	{
		"jay-babu/mason-null-ls.nvim",
		event = "VeryLazy",
		dependencies = { "mason-org/mason.nvim", "nvimtools/none-ls.nvim" },
		opts = {
			automatic_installation = true,
			ensure_installed = { "stylua", "black", "ruff", "isort", "clang-format" },
		},
	},

	---------------------------------------------------------------------
	-- Buffer helpers & statusline -------------------------------------
	---------------------------------------------------------------------
	{
		"ojroques/nvim-bufbar",
		config = function()
			require("bufbar").setup({ modifier = "full", term_modifier = "full", show_flags = false })
		end,
	},
	{
		"ojroques/nvim-bufdel",
		config = function()
			require("bufdel").setup({ next = "alternate", quit = false })
			vim.keymap.set("n", "<leader>w", "<cmd>BufDel<CR>")
		end,
	},
	{
		"ojroques/nvim-hardline",
		config = function()
			require("hardline").setup({})
		end,
	},
}, {
	rocks = { enabled = false },
})
