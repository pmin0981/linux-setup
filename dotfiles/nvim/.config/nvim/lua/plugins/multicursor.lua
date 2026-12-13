return {
    "jake-stewart/multicursor.nvim",
    branch = "1.0",
    config = function()
        local mc = require("multicursor-nvim")
        mc.setup()

        local set = vim.keymap.set

        -- 1. Dup con trỏ lên / xuống (giống Ctrl+Alt+Up/Down ở VSCode)
        set({ "n", "x" }, "<C-Up>", function() mc.lineAddCursor(-1) end, { desc = "Add cursor above" })
        set({ "n", "x" }, "<C-Down>", function() mc.lineAddCursor(1) end, { desc = "Add cursor below" })
        set({ "n", "x" }, "<C-A-Up>", function() mc.lineAddCursor(-1) end, { desc = "Add cursor above" })
        set({ "n", "x" }, "<C-A-Down>", function() mc.lineAddCursor(1) end, { desc = "Add cursor below" })
        set({ "n", "x" }, "<leader>mu", function() mc.lineSkipCursor(-1) end, { desc = "Skip cursor above" })
        set({ "n", "x" }, "<leader>md", function() mc.lineSkipCursor(1) end, { desc = "Skip cursor below" })

        -- 2. Dup con trỏ theo từ / vùng chọn giống nhau (giống Ctrl+D ở VSCode)
        set({ "n", "x" }, "<C-n>", function() mc.matchAddCursor(1) end, { desc = "Add cursor at next match" })
        set({ "n", "x" }, "<leader>mn", function() mc.matchAddCursor(1) end, { desc = "Add cursor at next match" })
        set({ "n", "x" }, "<leader>mN", function() mc.matchAddCursor(-1) end, { desc = "Add cursor at prev match" })
        set({ "n", "x" }, "<leader>ms", function() mc.matchSkipCursor(1) end, { desc = "Skip next match" })
        set({ "n", "x" }, "<leader>mS", function() mc.matchSkipCursor(-1) end, { desc = "Skip prev match" })
        set({ "n", "x" }, "<leader>mA", mc.matchAllAddCursors, { desc = "Add cursors to all matches" })

        -- 3. Tạo con trỏ cho các dòng trong vùng chọn (VD: bôi đen nhiều dòng bằng V rồi bấm ga)
        set({ "n", "x" }, "ga", mc.addCursorOperator, { desc = "Add cursor per line" })
        set("x", "<leader>mI", mc.insertVisual, { desc = "Insert at start of visual lines" })
        set("x", "<leader>mE", mc.appendVisual, { desc = "Append at end of visual lines" })

        -- 4. Thêm/xóa con trỏ bằng chuột (Ctrl + Click chuột trái)
        set("n", "<C-LeftMouse>", mc.handleMouse)
        set("n", "<C-LeftDrag>", mc.handleMouseDrag)
        set("n", "<C-LeftRelease>", mc.handleMouseRelease)

        -- 5. Tạm đóng băng / căn cột / khôi phục con trỏ
        set({ "n", "x" }, "<C-q>", mc.toggleCursor, { desc = "Toggle/freeze cursors" })
        set("n", "<leader>ma", mc.alignCursors, { desc = "Align cursor columns" })
        set("n", "<leader>mr", mc.restoreCursors, { desc = "Restore cleared cursors" })

        -- 6. Phím tắt chỉ có hiệu lực khi đang có nhiều con trỏ
        mc.addKeymapLayer(function(layerSet)
            layerSet({ "n", "x" }, "<leader><Left>", mc.prevCursor, { desc = "Focus previous cursor" })
            layerSet({ "n", "x" }, "<leader><Right>", mc.nextCursor, { desc = "Focus next cursor" })
            layerSet({ "n", "x" }, "<leader>mx", mc.deleteCursor, { desc = "Delete current cursor" })

            layerSet("n", "<Esc>", function()
                if not mc.cursorsEnabled() then
                    mc.enableCursors()
                else
                    mc.clearCursors()
                end
            end, { desc = "Enable or clear cursors" })
        end)

        -- 7. Màu sắc hiển thị con trỏ
        local hl = vim.api.nvim_set_hl
        hl(0, "MultiCursorCursor", { reverse = true })
        hl(0, "MultiCursorVisual", { link = "Visual" })
        hl(0, "MultiCursorSign", { link = "SignColumn" })
        hl(0, "MultiCursorMatchPreview", { link = "Search" })
        hl(0, "MultiCursorDisabledCursor", { reverse = true })
        hl(0, "MultiCursorDisabledVisual", { link = "Visual" })
        hl(0, "MultiCursorDisabledSign", { link = "SignColumn" })
    end,
}
