-- Leader key (phải đặt trước khi load lazy.nvim)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Tắt netrw cho nvim-tree
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Hiển thị số dòng
vim.opt.number = true
vim.opt.relativenumber = true

-- Highlight dòng hiện tại
vim.opt.cursorline = true

-- Thụt lề
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.autoindent = true

-- Tìm kiếm
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.hlsearch = true
vim.opt.incsearch = true

-- Cho phép dùng chuột
vim.opt.mouse = "a"

-- Hoàn thành dòng lệnh / popup
vim.opt.completeopt = "menuone,noselect"
vim.opt.termguicolors = true
vim.opt.signcolumn = "yes"
vim.opt.updatetime = 250
vim.opt.timeoutlen = 300

-- Copy vào clipboard
vim.opt.clipboard = "unnamedplus"

-- Load basic configuration
require("config.options")
require("config.keymaps")

-- Load lazy.nvim
require("config.lazy")
