-- Di chuyển dòng lên/xuống (giống Alt + Up/Down trong VSCode)
-- Normal mode
vim.keymap.set("n", "<A-j>", "<cmd>m .+1<cr>==", { desc = "Move Down" })
vim.keymap.set("n", "<A-k>", "<cmd>m .-2<cr>==", { desc = "Move Up" })
vim.keymap.set("n", "<A-Down>", "<cmd>m .+1<cr>==", { desc = "Move Down" })
vim.keymap.set("n", "<A-Up>", "<cmd>m .-2<cr>==", { desc = "Move Up" })

-- Insert mode
vim.keymap.set("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Down" })
vim.keymap.set("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Up" })
vim.keymap.set("i", "<A-Down>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move Down" })
vim.keymap.set("i", "<A-Up>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move Up" })

-- Visual mode (bôi đen nhiều dòng)
vim.keymap.set("v", "<A-j>", ":m '>+1<cr>gv=gv", { desc = "Move Down" })
vim.keymap.set("v", "<A-k>", ":m '<-2<cr>gv=gv", { desc = "Move Up" })
vim.keymap.set("v", "<A-Down>", ":m '>+1<cr>gv=gv", { desc = "Move Down" })
vim.keymap.set("v", "<A-Up>", ":m '<-2<cr>gv=gv", { desc = "Move Up" })

-- Alias
vim.keymap.set("n", "<leader>wqa", "<cmd>wqa<cr>", { desc = "Save and quit all" })
vim.keymap.set("n", "<leader>qa", "<cmd>qa<cr>", { desc = "Quit all" })
vim.keymap.set("n", "<leader>wa", "<cmd>wa<cr>", { desc = "Save all"}) 

-- ============================
-- 1. CHẠY CODE (C++ / Python)
-- ============================

  -- Cách 1: Chạy trực tiếp (cực nhanh, rất hợp với bài dùng freopen đọc file .inp/.out)
    vim.keymap.set("n", "<F5>", function()
        vim.cmd("w")
        local ft = vim.bo.filetype
        if ft == "cpp" then
            vim.cmd("!g++ -O3 % -o %:r && time ./%:r")
        elseif ft == "python" then
            vim.cmd("!python3 %")
        end
    end, { desc = "Compile and Run" })

    -- Cách 2: Mở một split terminal nhỏ bên dưới (hợp khi cần nhập input từ bàn phím)
    vim.keymap.set("n", "<leader>r", function()
        vim.cmd("w")
        local ft = vim.bo.filetype
        if ft == "cpp" then
            vim.cmd("botright 10sp | term g++ -O3 % -o %:r && time ./%:r")
        elseif ft == "python" then
            vim.cmd("botright 10sp | term python3 %")
        end
    end, { desc = "Run in Terminal Split" })

-- ============================
-- 2. DUPLICATE LINE (Giống VSCode)
-- ============================

    -- Normal mode
    vim.keymap.set("n", "<A-S-Down>", "<cmd>t.<cr>", { desc = "Duplicate Line Down" })
    vim.keymap.set("n", "<A-S-j>", "<cmd>t.<cr>", { desc = "Duplicate Line Down" })
    vim.keymap.set("n", "<A-S-Up>", "<cmd>t.-1<cr>", { desc = "Duplicate Line Up" })
    vim.keymap.set("n", "<A-S-k>", "<cmd>t.-1<cr>", { desc = "Duplicate Line Up" })

    -- Insert mode
    vim.keymap.set("i", "<A-S-Down>", "<esc><cmd>t.<cr>gi", { desc = "Duplicate Line Down" })
    vim.keymap.set("i", "<A-S-Up>", "<esc><cmd>t.-1<cr>gi", { desc = "Duplicate Line Up" })

    -- Visual mode (bôi đen nhiều dòng rồi nhân bản cả khối)
    vim.keymap.set("v", "<A-S-Down>", ":t '> <cr>gv=gv", { desc = "Duplicate Selection Down" })
    vim.keymap.set("v", "<A-S-j>", ":t '> <cr>gv=gv", { desc = "Duplicate Selection Down" })


