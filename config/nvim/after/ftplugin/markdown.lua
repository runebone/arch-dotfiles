vim.opt.spell = true
vim.opt.spelllang = "ru,en_us"
vim.opt.spellsuggest = "fast"

vim.keymap.set(
  "n",
  "<leader>nt",
  "0dt]r|wyiwi[<C-o>e<Right>](https://exc-ltd.bitrix24.ru/workgroups/group/300/tasks/task/view/<Esc>pa) |<Esc>A | Начать, завершить |",
  { desc = "New task" }
)

vim.keymap.set(
  "n",
  "<leader>ne",
  "0df]r|a  | A | Начать, завершить |",
  { desc = "New numberless (empty) task" }
)
