local go = require('config.go')
vim.keymap.set('n', '<leader>ta', go.alternate, { buf = 0, desc = 'Go: switch source/test file' })
vim.keymap.set('n', '<leader>rf', go.tidy, { buf = 0, desc = 'Go mod tidy in nearest module' })
vim.keymap.set('n', '<leader>x', go.run, { buf = 0, desc = 'Run current Go package' })
vim.keymap.set('n', '<leader>rl', go.lint, { buf = 0, desc = 'Lint current Go package' })

vim.opt_local.expandtab = false
vim.opt_local.shiftwidth = 4
vim.opt_local.tabstop = 4
