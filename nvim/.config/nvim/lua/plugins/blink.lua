return {
	{
		"saghen/blink.cmp",
		dependencies = {
			{
				"L3MON4D3/LuaSnip",
				version = "v2.*",
				dependencies = { "rafamadriz/friendly-snippets" },
				config = function()
					-- Salir del snippet al mover el cursor fuera de él o al borrar su texto,
					-- para que <Tab> no salte a placeholders de snippets viejos
					require("luasnip").config.setup({
						history = false,
						region_check_events = "CursorMoved,CursorMovedI,InsertEnter",
						delete_check_events = "TextChanged,InsertLeave",
					})
					require("luasnip.loaders.from_vscode").lazy_load()
				end,
			},
		},
		version = "*",
		opts = {
			keymap = {
				preset = "none",
				["<C-space>"] = { "show", "show_documentation", "hide_documentation" },
				["<C-e>"] = { "hide" },
				["<CR>"] = { "accept", "fallback" },
				["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
				["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
			},
			snippets = { preset = "luasnip" },
			completion = {
				accept = {
					auto_brackets = {
						enabled = true,
					},
				},
				ghost_text = { enabled = true },
				list = {
					selection = {
						preselect = true,
						auto_insert = false,
					},
				},
				menu = {
					auto_show = function(ctx)
						return ctx.mode ~= "cmdline"
					end,
				},
				documentation = { auto_show = true, auto_show_delay_ms = 200 },
			},
			appearance = {
				use_nvim_cmp_as_default = true,
				nerd_font_variant = "mono",
			},
			sources = {
				default = { "lsp", "path", "snippets", "buffer" },
				providers = {
					lsp = {
						-- emmet_ls ofrece expandir "{}" a vacío en JSX/TSX; con preselect, <CR> borraba las llaves
						transform_items = function(_, items)
							return vim.tbl_filter(function(item)
								return not (item.client_name == "emmet_ls" and item.label:match("^[%{%}%[%]%(%)]*$"))
							end, items)
						end,
					},
					snippets = {
						min_keyword_length = 2,
						score_offset = -3,
					},
				},
			},
		},
	},
}
