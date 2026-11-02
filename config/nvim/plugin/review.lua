--[[
-- Local code review notes.
--
-- Annotate lines while reading a diff; notes are appended to REVIEW.md in the
-- repo root as `path:line — text`, which agents resolve back to the source.
--]]

local function git_root()
    local out = vim.fn.systemlist({ "git", "rev-parse", "--show-toplevel" })
    if vim.v.shell_error ~= 0 or not out[1] or out[1] == "" then
        return nil
    end
    return out[1]
end

-- A real file buffer always wins: after jumping out of the diff with a
-- go-to-definition, the buffer is the truth while diffview's current file is
-- still whatever the panel has selected. Only virtual buffers (the git blob
-- side of a diff, the file panel) are worth asking diffview about.
local function cursor_target()
    local bufname = vim.api.nvim_buf_get_name(0)

    if vim.bo.buftype == "" and vim.fn.filereadable(bufname) == 1 then
        return { path = bufname, line = vim.fn.line("."), old_side = false }
    end

    local ok, lib = pcall(require, "diffview.lib")
    local view = ok and lib.get_current_view() or nil
    if not view then return nil end

    local in_panel = view.panel:is_focused()
    -- In the panel the cursor may sit on a header or a folded dir; fall back
    -- to whatever file the diff windows are currently showing.
    local file = view:infer_cur_file() or (view.panel and view.panel.cur_file)
    if not file or not file.absolute_path then return nil end

    return {
        path = file.absolute_path,
        line = not in_panel and vim.fn.line(".") or nil,
        old_side = not in_panel,
    }
end

local function relative_to(root, path)
    if path:sub(1, #root + 1) == root .. "/" then
        return path:sub(#root + 2)
    end
    return path
end

local function add_note(selection)
    local root = git_root()
    if not root then
        vim.notify("Not inside a git repository", vim.log.levels.WARN)
        return
    end

    local target = cursor_target()
    if not target then
        vim.notify("No file under the cursor", vim.log.levels.WARN)
        return
    end

    if selection then
        target.line_start = selection.line_start
        target.line_end = selection.line_end
    end

    local ref = relative_to(root, target.path)
    if target.line_start then
        ref = ref .. ":" .. target.line_start
        if target.line_end ~= target.line_start then
            ref = ref .. "-" .. target.line_end
        end
    elseif target.line then
        ref = ref .. ":" .. target.line
    end
    if target.old_side then
        ref = ref .. " (old side)"
    end

    vim.ui.input({ prompt = "Review note for " .. ref .. ": " }, function(text)
        if not text or text:match("^%s*$") then return end

        local notes = root .. "/REVIEW.md"
        local f, err = io.open(notes, "a")
        if not f then
            vim.notify("Cannot write " .. notes .. ": " .. tostring(err), vim.log.levels.ERROR)
            return
        end
        f:write(string.format("- %s — %s\n", ref, text))
        f:close()

        vim.notify("Noted: " .. ref)
    end)
end

local function add_selection_note()
    -- Capture the active Visual range before leaving it. Diffview virtual
    -- buffers may not populate the '< and '> marks.
    local anchor = vim.fn.getpos("v")[2]
    local cursor = vim.fn.line(".")
    if anchor < 1 or cursor < 1 then
        vim.notify("Cannot read the Visual selection", vim.log.levels.WARN)
        return
    end

    local selection = {
        line_start = math.min(anchor, cursor),
        line_end = math.max(anchor, cursor),
    }
    vim.schedule(function()
        add_note(selection)
    end)
end

local function open_notes()
    local root = git_root()
    if not root then
        vim.notify("Not inside a git repository", vim.log.levels.WARN)
        return
    end
    vim.cmd.split(vim.fn.fnameescape(root .. "/REVIEW.md"))
end

local function current_view()
    local ok, lib = pcall(require, "diffview.lib")
    local view = ok and lib.get_current_view() or nil
    if not view or not view.files or not view.adapter then
        vim.notify("No active Diffview comparison", vim.log.levels.WARN)
        return nil
    end
    return view
end

local function review_state(view)
    local root = view.adapter.ctx.toplevel
    local comparison = view.rev_arg or view.adapter:rev_to_pretty_string(view.left, view.right)
    local key = vim.fn.sha256(root .. "\0" .. comparison)
    local dir = vim.fn.stdpath("data") .. "/review-progress"
    local path = dir .. "/" .. key .. ".json"
    local state = {}
    local file = io.open(path, "r")
    if file then
        local content = file:read("*a")
        file:close()
        local ok, decoded = pcall(vim.json.decode, content)
        if ok and type(decoded) == "table" then state = decoded end
    end
    return state, path, dir
end

local function save_review_state(state, path, dir)
    vim.fn.mkdir(dir, "p")
    local tmp = path .. ".tmp"
    local file, err = io.open(tmp, "w")
    if not file then
        vim.notify("Cannot save review progress: " .. tostring(err), vim.log.levels.ERROR)
        return false
    end
    file:write(vim.json.encode(state))
    file:close()
    local ok, rename_err = vim.uv.fs_rename(tmp, path)
    if not ok then
        vim.notify("Cannot save review progress: " .. tostring(rename_err), vim.log.levels.ERROR)
        return false
    end
    return true
end

local function toggle_reviewed(file)
    local view = current_view()
    if not view then return end
    file = file or view:infer_cur_file() or (view.panel and view.panel.cur_file)
    if not file or not file.absolute_path then
        vim.notify("No file selected in Diffview", vim.log.levels.WARN)
        return
    end
    local state, path, dir = review_state(view)
    local relative = relative_to(view.adapter.ctx.toplevel, file.absolute_path)
    if state[relative] then
        state[relative] = nil
    else
        state[relative] = true
    end
    if save_review_state(state, path, dir) then
        vim.notify((state[relative] and "Reviewed: " or "Not reviewed: ") .. relative)
    end
end

local function open_review_files()
    local view = current_view()
    if not view then return end
    local ok, pickers = pcall(require, "telescope.pickers")
    if not ok then
        vim.notify("Telescope is not available", vim.log.levels.ERROR)
        return
    end
    local finders = require("telescope.finders")
    local conf = require("telescope.config").values
    local actions = require("telescope.actions")
    local action_state = require("telescope.actions.state")
    local state, path, dir = review_state(view)
    local entries = {}
    for _, file in view.files:iter() do
        local relative = relative_to(view.adapter.ctx.toplevel, file.absolute_path)
        entries[#entries + 1] = {
            file = file,
            path = relative,
            reviewed = state[relative] == true,
        }
    end
    table.sort(entries, function(a, b) return a.path < b.path end)
    pickers.new({}, {
        prompt_title = "Review files · m / Ctrl-T toggles reviewed",
        finder = finders.new_table({
            results = entries,
            entry_maker = function(entry)
                local marker = entry.reviewed and "[✓] " or "[ ] "
                return {
                    value = entry,
                    display = marker .. entry.path,
                    ordinal = entry.path,
                    filename = entry.file.absolute_path,
                }
            end,
        }),
        sorter = conf.generic_sorter({}),
        previewer = conf.file_previewer({}),
        attach_mappings = function(prompt_bufnr, map)
            actions.select_default:replace(function()
                local selected = action_state.get_selected_entry()
                actions.close(prompt_bufnr)
                if selected then view:set_file(selected.value.file, true, true) end
            end)
            local function toggle()
                local selected = action_state.get_selected_entry()
                if not selected then return end
                local entry = selected.value
                if entry.reviewed then
                    state[entry.path] = nil
                else
                    state[entry.path] = true
                end
                entry.reviewed = not entry.reviewed
                if not save_review_state(state, path, dir) then return end
                local picker = action_state.get_current_picker(prompt_bufnr)
                picker:refresh(finders.new_table({
                    results = entries,
                    entry_maker = function(item)
                        return {
                            value = item,
                            display = (item.reviewed and "[✓] " or "[ ] ") .. item.path,
                            ordinal = item.path,
                            filename = item.file.absolute_path,
                        }
                    end,
                }), { reset_prompt = false })
            end
            map("i", "<C-t>", toggle)
            map("n", "m", toggle)
            return true
        end,
    }):find()
end

vim.keymap.set("n", "<leader>gR", open_review_files, { desc = "Review: list changed files and progress" })
vim.keymap.set("n", "<leader>gm", toggle_reviewed, { desc = "Review: toggle current file reviewed" })
vim.api.nvim_create_user_command("ReviewFiles", open_review_files, { desc = "List Diffview files and review progress" })
vim.api.nvim_create_user_command("ReviewToggle", toggle_reviewed, { desc = "Toggle current Diffview file reviewed" })

vim.keymap.set("n", "<leader>gc", add_note, { desc = "Review: note the line under the cursor" })
vim.keymap.set("x", "<leader>gc", add_selection_note, { desc = "Review: note the selected lines" })
vim.keymap.set("n", "<leader>gC", open_notes, { desc = "Review: open REVIEW.md" })
