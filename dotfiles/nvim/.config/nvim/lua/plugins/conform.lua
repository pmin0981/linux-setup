return {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
        {
            "<leader>f",
            function()
                require("conform").format({ async = true, lsp_format = "fallback" })
            end,
            mode = { "n", "v" },
            desc = "Format buffer",
        },
    },
    opts = {
        formatters_by_ft = {
            c = { "clang-format" },
            cpp = { "clang-format" },
            lua = { "stylua" },
            python = { "ruff_organize_imports", "ruff_format" },
        },
        format_on_save = {
            timeout_ms = 500,
            lsp_format = "fallback",
        },
        default_format_opts = {
            lsp_format = "fallback",
        },
        formatters = {
            ["clang-format"] = {
                prepend_args = function(self, ctx)
                    local has_file = ctx.filename ~= ""
                        and vim.fs.find({ ".clang-format", "_clang-format" }, {
                            upward = true,
                            path = ctx.filename,
                        })[1]
                    if has_file then
                        return { "-style=file" }
                    end
                    return {
                        "-style={BasedOnStyle: LLVM, IndentWidth: 4, TabWidth: 4, UseTab: Never}",
                    }
                end,
            },
            stylua = {
                prepend_args = function(self, ctx)
                    local has_file = ctx.filename ~= ""
                        and vim.fs.find({ "stylua.toml", ".stylua.toml" }, {
                            upward = true,
                            path = ctx.filename,
                        })[1]
                    if has_file then
                        return {}
                    end
                    return { "--indent-type", "Spaces", "--indent-width", "4" }
                end,
            },
            prettier = {
                prepend_args = { "--tab-width", "4" },
            },
            shfmt = {
                prepend_args = { "-i", "4" },
            },
        },
    },
}
