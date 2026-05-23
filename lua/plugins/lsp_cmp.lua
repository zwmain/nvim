return {
    {
        "mason-org/mason-lspconfig.nvim",
        dependencies = {
            "neovim/nvim-lspconfig", "mason-org/mason.nvim",
            -- "j-hui/fidget.nvim", "folke/neoconf.nvim", "folke/neodev.nvim",
            "nvimdev/lspsaga.nvim",
            "hrsh7th/nvim-cmp",
        },
        config = function()
            local on_attach = function(_, bufnr)
                -- Enable completion triggered by <c-x><c-o>
                local nmap = function(keys, func, desc)
                    if desc then desc = "LSP: " .. desc end
            
                    vim.keymap.set("n", keys, func,
                                   {buffer = bufnr, desc = desc})
                end
            
                nmap("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
                nmap("gd", vim.lsp.buf.definition, "[G]oto [D]efinition")
                nmap("K", "<cmd>Lspsaga hover_doc<CR>", "Hover Documentation")
                nmap("gi", vim.lsp.buf.implementation, "[G]oto [I]mplementation")
                nmap("<C-k>", vim.lsp.buf.signature_help, "Signature Documentation")
                nmap("<leader>wa", vim.lsp.buf.add_workspace_folder, "[W]orkspace [A]dd Folder")
                nmap("<leader>wr", vim.lsp.buf.remove_workspace_folder, "[W]orkspace [R]emove Folder")
                nmap("<leader>wl", function()
                    print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
                end, "[W]orkspace [L]ist Folders")
                nmap("<leader>D", vim.lsp.buf.type_definition, "Type [D]efinition")
                nmap("<leader>rn", "<cmd>Lspsaga rename ++project<cr>", "[R]e[n]ame")
                nmap("<leader>ca", "<cmd>Lspsaga code_action<CR>", "[C]ode [A]ction")
                nmap("<leader>da", vim.diagnostic.setloclist, "[D]i[A]gnostics")
                nmap("gr", vim.lsp.buf.references, "[G]oto [R]eferences")
                nmap("<leader>lf", function() vim.lsp.buf.format {async = true} end, "[F]ormat code")
            end
            require("lspsaga").setup({})
            require("mason").setup({})
            require("mason-lspconfig").setup({
                ensure_installed = {
                    -- "clangd"
                },
            })
            local capabilities = require("cmp_nvim_lsp").default_capabilities()
            vim.lsp.config("clangd",{
                on_attach = on_attach,
                capabilities = capabilities,
                cmd = {
                    "clangd",
                    "--background-index",
                    "--completion-style=detailed",
                    "--function-arg-placeholders",
                    "--fallback-style=WebKit"
                }
            })
            vim.lsp.enable("clangd")
        end
    },
    {
        "hrsh7th/nvim-cmp",
        dependencies = {
            "neovim/nvim-lspconfig", "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-buffer", "hrsh7th/cmp-path", "hrsh7th/cmp-cmdline",
            "dcampos/nvim-snippy"
        },
        config = function()
            local has_words_before = function()
                unpack = unpack or table.unpack
                local line, col = unpack(vim.api.nvim_win_get_cursor(0))
                return col ~= 0 and
                           vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(
                               col, col):match("%s") == nil
            end
            -- Set up nvim-cmp.
            local cmp = require("cmp")
            local snippy = require('snippy')

            cmp.setup({
                snippet = {
                    -- REQUIRED - you must specify a snippet engine
                    expand = function(args)
                        -- vim.fn["vsnip#anonymous"](args.body) -- For `vsnip` users.
                        -- luasnip.lsp_expand(args.body) -- For `luasnip` users.
                        snippy.expand_snippet(args.body) -- For `snippy` users.
                        -- vim.fn["UltiSnips#Anon"](args.body) -- For `ultisnips` users.
                        -- vim.snippet.expand(args.body) -- For native neovim snippets (Neovim v0.10+)
                    end
                },
                window = {
                    -- completion = cmp.config.window.bordered(),
                    -- documentation = cmp.config.window.bordered(),
                },
                mapping = cmp.mapping.preset.insert({
                    ["<Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_next_item()
                        elseif snippy.can_jump(1) then
                            snippy.next()
                        elseif has_words_before() then
                            cmp.complete()
                        else
                            fallback()
                        end
                    end, {"i", "s"}),

                    ["<S-Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.select_prev_item()
                        elseif snippy.can_jump(1) then
                            snippy.previous()
                        else
                            fallback()
                        end
                    end, {"i", "s"}),

                    ["<CR>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.confirm({select = true})
                        else
                            fallback()
                        end
                    end)
                }),
                sources = cmp.config.sources({
                    {name = "nvim_lsp"},
                    {name = "path"},
                    -- { name = 'luasnip' }, -- For luasnip users.
                    -- { name = 'ultisnips' }, -- For ultisnips users.
                    { name = 'snippy' }, -- For snippy users.
                },
                {
                    {name = "buffer"}
                })
            })

            -- Use buffer source for `/` and `?` (if you enabled `native_menu`, this won't work anymore).
            cmp.setup.cmdline({"/", "?"}, {
                mapping = cmp.mapping.preset.cmdline(),
                sources = {{name = "buffer"}}
            })

            -- Use cmdline & path source for ':' (if you enabled `native_menu`, this won't work anymore).
            cmp.setup.cmdline(":", {
                mapping = cmp.mapping.preset.cmdline(),
                sources = cmp.config.sources({{name = "path"}},
                                             {{name = "cmdline"}}),
                matching = {
                    disallow_symbol_nonprefix_matching = false, -- 禁止非前缀匹配时的符号匹配
                    disallow_fuzzy_matching = true, -- 是否禁止模糊匹配
                    disallow_fullfuzzy_matching = true, -- 是否禁止完全模糊匹配
                    disallow_partial_fuzzy_matching = true, -- 是否禁止部分模糊匹配
                    disallow_partial_matching = true, -- 是否禁止部分匹配
                    disallow_prefix_unmatching = false -- 是否禁止前缀不匹配
                }
            })

            -- Set up lspconfig.
            -- local capabilities = require('cmp_nvim_lsp').default_capabilities()
            -- Replace <YOUR_LSP_SERVER> with each lsp server you've enabled.
            -- local lspCfg = require("lspconfig")
            -- lspCfg['lua_ls'].setup({capabilities = capabilities})
        end
    },
}

