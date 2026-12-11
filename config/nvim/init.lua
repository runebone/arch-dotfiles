--[[
-- Setup initial configuration,
-- 
-- Primarily just download and execute lazy.nvim
--]]
vim.g.mapleader = " "

vim.opt.termguicolors = true -- Needed here before nvim-colorizer

local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    vim.fn.system {
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    }
end

-- Add lazy to the `runtimepath`, this allows us to `require` it.
---@diagnostic disable-next-line: undefined-field
vim.opt.rtp:prepend(lazypath)

-- Set up lazy, and load my `lua/custom/plugins/` folder
require("lazy").setup({
    import = "custom/plugins",
    change_detection = { notify = false },
})

-- Other configuration
SetGruvbox()

vim.api.nvim_create_autocmd('TextYankPost', {
    group = vim.api.nvim_create_augroup('YankHighlight', { clear = true }),
    callback = function()
        vim.hl.hl_op({ timeout = 100 })
    end,
})

vim.keymap.set("n", "<leader>x", ":.lua<CR>", { desc = "Execute the current line" })
vim.keymap.set("n", "<leader><leader>x", ":source %<CR>", { desc = "Source the current file" })

function ToggleWrapLines()
    if vim.o.wrap then
        vim.opt.wrap = false
    else
        vim.opt.wrap = true
    end
end

vim.keymap.set("n", "<leader>wl", ":lua ToggleWrapLines()<CR>")
vim.keymap.set("n", "<leader>h", ":nohlsearch<CR>")

-- Not great but usable
vim.keymap.set("n", "<C-h>", "<C-w>5<")
vim.keymap.set("n", "<C-j>", "<C-w>-")
vim.keymap.set("n", "<C-k>", "<C-w>+")
vim.keymap.set("n", "<C-l>", "<C-w>5>")

-- Got used to it already
vim.keymap.set("i", "{<CR>", "{<CR>}<C-o>O")
vim.keymap.set("i", "(<CR>", "(<CR>)<C-o>O")
vim.keymap.set("i", "[<CR>", "[<CR>]<C-o>O")

-- Git stuff for work
vim.keymap.set("n", "<leader>gs", "!!git rev-parse --abbrev-ref HEAD | sed 's/.*\\///' | sed 's/-/ /g' | awk '{printf toupper($1)\"-\"$2\": \"}'<CR>A")

-- Yes
vim.keymap.set("i", "<C-c>", "<Esc>")

vim.keymap.set("n", "<leader>ff", function()
    local path = vim.fn.expand("%:p")
    vim.fn.setreg("+", path)
    print("Copied: " .. path)
end, { desc = "Copy current file path to clipboard" })

-- vim.keymap.set('n', '<leader>cd', function()
--   vim.cmd('lcd %:p:h')
--   print('Changed local cwd to: ' .. vim.fn.getcwd())
-- end, { desc = 'Set local cwd to current file\'s directory' })

-- vim.keymap.set(
--   "n",
--   "<leader>nt",
--   "0dt]r|wyiwi[<C-o>e<Right>](https://exc-ltd.bitrix24.ru/workgroups/group/300/tasks/task/view/<Esc>pa) |<Esc>A | Начать, завершить |",
--   { desc = "New task" }
-- )

-- vim.keymap.set(
--   "n",
--   "<leader>ne",
--   "0df]r|a  | A | Начать, завершить |",
--   { desc = "New numberless (empty) task" }
-- )
