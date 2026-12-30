-- Same command as <leader>nd. A hidden terminal can outlive the day.
local day
local function today()
    local date = os.date('%Y-%m-%d')
    if day ~= date then
        vim.cmd('Obsidian today')
        day = date
    end
end
vim.api.nvim_create_autocmd('FocusGained', { callback = today })
today()
