return {
	{
		"williamboman/mason.nvim",
		config = function()
			require("mason").setup()
		end,
	},
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		dependencies = { "williamboman/mason.nvim" },
		config = function()
			require("mason-tool-installer").setup({
				ensure_installed = {
					"pint",
					"prettierd",
					"stylua",
				},
			})
		end,
	},

	{ "neovim/nvim-lspconfig", enabled = true },

	{
		"williamboman/mason-lspconfig.nvim",
		dependencies = { "mason.nvim", "nvim-lspconfig" },
		config = function()
			require("mason-lspconfig").setup({
				ensure_installed = {
					"emmet_ls",
					"eslint",
					"hyprls",
					"intelephense",
					"jdtls",
					"lua_ls",
					"marksman",
					"pyright",
					"tailwindcss",
					"texlab",
					"vtsls",
				},
				-- Los servidores se activan a mano en config.lsp-native; evita que se levante ts_ls junto a vtsls
				automatic_enable = false,
			})
		end,
	},

	{
		"config.lsp-native",
		dir = vim.fn.stdpath("config"),
		dependencies = { "saghen/blink.cmp" },
		config = function()
			local capabilities = require("blink.cmp").get_lsp_capabilities()
			local function shared_ts_settings()
				return {
					inlayHints = {
						parameterNames = { enabled = "literals" },
						parameterTypes = { enabled = true },
						variableTypes = { enabled = true },
						propertyDeclarationTypes = { enabled = true },
						functionLikeReturnTypes = { enabled = true },
						enumMemberValues = { enabled = true },
					},
					suggest = {
						completeFunctionCalls = true,
					},
					preferences = {
						importModuleSpecifier = "relative",
						jsxAttributeCompletionStyle = "auto",
					},
					format = {
						organizeImportsIgnoreCase = false,
						organizeImportsCollation = "ordinal",
						organizeImportsNumericCollation = true,
					},
				}
			end

			local function organize_imports(client, bufnr)
				vim.lsp.buf.code_action({
					apply = true,
					bufnr = bufnr,
					context = {
						only = { "source.organizeImports" },
						diagnostics = {},
					},
					filter = function(action)
						return action.kind == "source.organizeImports"
					end,
				})
			end

			vim.api.nvim_create_autocmd("LspAttach", {
				callback = function(args)
					local client = vim.lsp.get_client_by_id(args.data.client_id)
					local opts = { buffer = args.buf, silent = true }

					-- Keymaps generales
					vim.keymap.set("n", "gd", function() require("fzf-lua").lsp_definitions() end, opts)
					vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
					vim.keymap.set("n", "gr", function() require("fzf-lua").lsp_references() end, opts)
					vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
					vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)

					if client and client.name == "vtsls" then
						vim.keymap.set("n", "gD", function() require("fzf-lua").lsp_typedefs() end, opts)
						vim.keymap.set("n", "gi", function() require("fzf-lua").lsp_implementations() end, opts)
						vim.keymap.set("n", "<leader>oi", function()
							organize_imports(client, args.buf)
						end, { buffer = args.buf, desc = "Organize Imports" })
					end
				end,
			})

			local servers = {
				emmet_ls = {
					filetypes = { "html", "typescriptreact", "javascriptreact", "css", "scss" },
					on_attach = function(client, bufnr)
						vim.keymap.set("i", "<c-s>,", function()
							client.request(
								"textDocument/completion",
								vim.lsp.util.make_position_params(0, client.offset_encoding),
								function(_, result)
									if not result or not result.items or #result.items == 0 then
										return
									end
									local textEdit = result.items[1].textEdit
									if not textEdit then
										return
									end
									textEdit.newText = ""
									vim.lsp.util.apply_text_edits({ textEdit }, bufnr, client.offset_encoding)
								end,
								bufnr
							)
						end, { buffer = bufnr, desc = "Expand emmet" })
					end,
				},
				eslint = {
					settings = {
						workingDirectories = { mode = "auto" },
						format = false,
					},
				},
				hyprls = {},
				intelephense = {
					settings = { intelephense = { environment = { phpVersion = "8.2" } } },
				},
				jdtls = {},
				lua_ls = {
					on_attach = function(client)
						client.server_capabilities.documentFormattingProvider = false
					end,
					settings = {
						Lua = { diagnostics = { globals = { "vim" } }, workspace = { checkThirdParty = false } },
					},
				},
				marksman = {},
				pyright = {
					settings = {
						python = {
							analysis = {
								-- torch y otras librerías re-exportan su API de una forma que pyright marca como privada
								diagnosticSeverityOverrides = { reportPrivateImportUsage = "none" },
							},
						},
					},
					-- Si el proyecto tiene .venv, usar ese Python aunque nvim se abra sin activarlo
					before_init = function(_, config)
						local py = config.root_dir and (config.root_dir .. "/.venv/bin/python")
						if py and vim.uv.fs_stat(py) then
							config.settings.python.pythonPath = py
						end
					end,
				},
				texlab = {
					settings = {
						texlab = {
							build = {
								executable = "latexmk",
								args = { "-pdf", "-interaction=nonstopmode", "-synctex=1", "%f" },
								onSave = true,
							},
							forwardSearch = {
								executable = "/Applications/Skim.app/Contents/SharedSupport/displayline",
								args = { "%l", "%p", "%f" },
							},
							chktex = { onOpenAndSave = true },
						},
					},
				},
				tailwindcss = {
					settings = {
						tailwindCSS = {
							classAttributes = { "class", "className", "class:list", "classList", "ngClass" },
							lint = { cssConflict = "warning", invalidApply = "error" },
						},
					},
				},
				vtsls = {
					filetypes = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
					settings = {
						typescript = shared_ts_settings(),
						javascript = shared_ts_settings(),
						vtsls = {
							experimental = {
								completion = {
									enableServerSideFuzzyMatch = true,
								},
							},
						},
					},
				},
			}

			for server, config in pairs(servers) do
				config.capabilities = capabilities
				vim.lsp.config(server, config)
			end
			vim.lsp.enable(vim.tbl_keys(servers))
		end,
	},
}
