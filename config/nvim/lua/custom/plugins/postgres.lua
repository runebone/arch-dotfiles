return {
  "tpope/vim-dadbod",
  dependencies = {
    "kristijanhusak/vim-dadbod-ui",
    "kristijanhusak/vim-dadbod-completion",
  },
  config = function()
    vim.g.db_ui_save_location = "~/.local/share/db_ui"
    vim.g.db_ui_use_nerd_fonts = 1
    vim.g.dbs = {
      dev = os.getenv("DBUI_DEV"),
      stage = os.getenv("DBUI_STAGE"),
      prod = os.getenv("DBUI_PROD"),
      db1cout = os.getenv("DBUI_DASH"),
      avito = os.getenv("DBUI_AVITO"),
      complain = os.getenv("DBUI_COMPLAIN"),
      chat_support = os.getenv("DBUI_CHAT_SUPPORT"),
      dev_lh = os.getenv("DBUI_DEV_LH"),
      stage_lh = os.getenv("DBUI_STAGE_LH"),
      prod_leo_lh = os.getenv("DBUI_PROD_LEO_LH"),
      prod_lh = os.getenv("DBUI_PROD_LH"),
    }
  end,
}
