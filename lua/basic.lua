local option = vim.opt
local buffer = vim.b
local global = vim.g

-- Globol Settings --
option.showmode = true
option.backspace = {"indent", "eol", "start"}
option.tabstop = 4
option.shiftwidth = 4
option.expandtab = true
option.shiftround = true
option.autoindent = true
option.smartindent = true
option.number = true
option.relativenumber = false
option.wildmenu = true
option.hlsearch = false
option.ignorecase = true
option.smartcase = true
option.completeopt = {"menuone", "noselect"}
option.cursorline = true
option.termguicolors = true
option.signcolumn = "yes"
option.autoread = true
option.title = true
option.swapfile = false
option.backup = false
option.updatetime = 50
option.mouse = "a"
option.undofile = true
option.undodir = vim.fn.expand("$HOME/.local/share/nvim/undo")
option.exrc = true
option.wrap = false
option.splitright = true

-- Buffer Settings --
buffer.fileenconding = "utf-8"

-- Global Settings --
global.mapleader = " "

local osc52 = require('vim.ui.clipboard.osc52')
-- 1. 定义粘贴函数：强制从 Neovim 内置 "" 寄存器读取，不从 OSC52 客户端读
local function paste_from_internal()
  -- 返回 {内容行, 寄存器类型}，完全使用 Neovim 内置 "" 寄存器
  return { vim.fn.split(vim.fn.getreg('""'), '\n'), vim.fn.getregtype('""') }
end

-- 2. 配置 OSC52 剪贴板 provider：复制走 OSC52，粘贴走内置 ""
vim.g.clipboard = {
  name = 'OSC52-Internal',
  copy = {
    ['+'] = function(lines, regtype)
	      vim.fn.setreg('""', lines, regtype)
	      local copyFunc=osc52.copy('+')
	      copyFunc(lines, regtype)
	    end,-- 复制到客户端剪贴板
    ['*'] = function(lines, regtype)
	      vim.fn.setreg('""', lines, regtype)
	      local copyFunc=osc52.copy('*')
	      copyFunc(lines, regtype)
            end-- 复制到客户端主选择区
  },
  paste = {
    ['+'] = paste_from_internal, -- 粘贴：只从 Neovim 内置 "" 寄存器
    ['*'] = paste_from_internal, -- 粘贴：只从 Neovim 内置 "" 寄存器
  },
}

-- 3. 让默认 y/d/x 自动同步到 + 寄存器（即自动触发 OSC52 复制到客户端）
vim.opt.clipboard = 'unnamedplus'

-- 4. 可选：yank 后高亮提示（增强体验）
-- vim.api.nvim_create_autocmd('TextYankPost', {
--   callback = function()
--     vim.highlight.on_yank({ higroup = 'IncSearch', timeout = 150 })
--   end,
-- })



