return {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
        preset = "modern",
        delay = 200,
        spec = {
            { "<leader>f", group = "Find / Format" },
            { "<leader>c", group = "Code" },
            { "<leader>r", group = "Rename" },
            { "<leader>d", group = "Diagnostics" },
            { "<leader>m", group = "Multi-Cursor" },
        },
    },
    keys = {
        {
            "<leader>?",
            function()
                require("which-key").show({ global = false })
            end,
            desc = "Buffer Keymaps (which-key)",
        },
        {
            "<leader>k",
            function()
                require("which-key").show()
            end,
            desc = "All Keymaps (which-key)",
        },
    },
}
