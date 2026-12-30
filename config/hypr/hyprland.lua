-- === ENVIRONMENT ===
hl.env("XCURSOR_SIZE", "24")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("QT_QPA_PLATFORM", "wayland")
hl.env("QT_STYLE_OVERRIDE", "kvantum")
-- hl.env("GTK_IM_MODULE", "fcitx")
hl.env("QT_IM_MODULE", "fcitx")
hl.env("XMODIFIERS", "@im=fcitx")
hl.env("SDL_IM_MODULE", "fcitx")
hl.env("GLFW_IM_MODULE", "ibus")

-- === MONITOR SETUP ===
local function first_line(path)
    local file = io.open(path)
    if not file then return end
    local value = file:read("*l")
    file:close()
    return value
end

local profile = first_line(os.getenv("XDG_RUNTIME_DIR") .. "/hypr-display") or "mirror"
local connected = false
for card = 0, 4 do
    if first_line("/sys/class/drm/card" .. card .. "-HDMI-A-1/status") == "connected" then
        connected = true
    end
end
local external = connected and profile == "external"
hl.monitor({ output = "eDP-1", mode = "1920x1080@60", position = "0x0", scale = 1, disabled = external })
hl.monitor({
    output = "HDMI-A-1", mode = "1920x1080@120", scale = 1,
    position = profile == "extend" and "1920x0" or "auto",
    mirror = profile == "mirror" and "eDP-1" or nil,
})

for i = 1, 9 do
    local secondary = external or (connected and profile == "extend" and i >= 6)
    hl.workspace_rule({ workspace = tostring(i), monitor = secondary and "HDMI-A-1" or "eDP-1" })
end

-- === AUTOSTART PROGRAMS ===
hl.on("hyprland.start", function()
    hl.exec_cmd("swaybg -i ~/.bg -m fill")
    hl.exec_cmd("waybar")
    hl.exec_cmd("PATH=$HOME/.local/bin:$PATH hypridle")
    hl.exec_cmd("hyprsunset --identity")
    hl.exec_cmd("~/.dotfiles/scripts/desktop-session")
    hl.exec_cmd("sleep 1 && QT_QPA_PLATFORM=xcb AmneziaVPN")
    hl.exec_cmd("fcitx5 -d")
    hl.exec_cmd("~/.dotfiles/scripts/desktop-clipboard watch")
end)

-- === APPEARANCE ===
hl.config({
    general = {
        gaps_in = 2,
        gaps_out = 4,
        border_size = 1,
        col = { active_border = "rgb(baa67f)", inactive_border = "rgba(00000000)" },
    },
    decoration = {
        rounding = 0,
        shadow = { enabled = false },
        blur = { enabled = false },
    },
    animations = { enabled = false },
    group = {
        col = { border_active = "rgb(baa67f)", border_inactive = "rgb(353432)" },
        groupbar = {
            col = { active = "rgb(baa67f)", inactive = "rgb(353432)" },
            text_color = "rgb(fce8c3)",
            text_color_inactive = "rgb(96948f)",
            font_family = "Adwaita Sans",
        },
    },
})

hl.workspace_rule({ workspace = "w[tv1]", gaps_in = 0, gaps_out = 0 })
hl.window_rule({
    name = "single-tiled-window",
    match = { float = false, workspace = "w[tv1]" },
    border_size = 0,
})
hl.window_rule({
    name = "volume-control",
    match = { class = "^(org.pulseaudio.pavucontrol|pavucontrol)$" },
    float = true, center = true, size = "800 540",
})
hl.window_rule({
    name = "file-picker",
    match = { title = "^(Open File|Open Files|Save As|Select a File|Select Folder|Открыть файл|Выберите файл|Сохранить как|Выберите папку)$" },
    float = true, center = true,
})
hl.window_rule({
    name = "picture-in-picture",
    match = { title = "^(Picture-in-Picture|Picture in picture|Картинка в картинке)$" },
    float = true, pin = true,
})
hl.window_rule({
    name = "scratch-terminal",
    match = { class = "^scratch-terminal$" },
    workspace = "special:term", float = true, center = true, size = "monitor_w*0.78 monitor_h*0.65",
})

-- See https://wiki.hypr.land/Configuring/Gestures
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- === TERMINAL ===
local term = "alacritty"

-- === KEYBINDINGS ===
-- NOTE: raw X keycodes are kept as `code:NN` so binds stay layout-independent.

local function bind(description, keys, action, opts)
    opts = opts or {}
    opts.description = description
    hl.bind(keys, action, opts)
end

local function scratchpad(name, command, classes)
    local workspace = "special:" .. name
    local pending = 0

    local function show(win)
        if win.workspace and win.workspace.name == workspace then
            hl.dispatch(hl.dsp.workspace.toggle_special(name))
            return
        end
        hl.dispatch(hl.dsp.window.move({ window = win, workspace = workspace }))
        hl.dispatch(hl.dsp.window.float({ window = win, action = "set" }))
        hl.dispatch(hl.dsp.window.resize({ window = win, x = 1080, y = 780, relative = false }))
        hl.dispatch(hl.dsp.window.center({ window = win }))
    end

    hl.on("window.open", function(win)
        if pending >= os.time() and classes[win.class:lower()] then
            pending = 0
            show(win)
        end
    end)

    return function()
        local existing
        for _, win in ipairs(hl.get_windows({ mapped = true })) do
            if classes[win.class:lower()] then
                if win.workspace and win.workspace.name == workspace then
                    show(win)
                    return
                end
                existing = existing or win
            end
        end
        if existing then
            show(existing)
        elseif pending < os.time() then
            pending = os.time() + 10
            hl.exec_cmd(command)
        end
    end
end

bind("Поиск сочетаний клавиш", "SUPER + code:61", hl.dsp.exec_cmd("~/.dotfiles/scripts/desktop-keys"))
bind("Проекты tmux", "SUPER + ALT + code:44", hl.dsp.exec_cmd("~/.dotfiles/scripts/desktop-project"))
bind("Распознать текст OCR", "SUPER + CTRL + code:39", hl.dsp.exec_cmd("~/.dotfiles/scripts/desktop-ocr"))
bind("Режим концентрации", "SUPER + CTRL + code:41", hl.dsp.exec_cmd("~/.dotfiles/scripts/desktop-focus"))
bind("Выпадающий Telegram", "SUPER + CTRL + code:28", scratchpad("telegram", "Telegram", {
    ["org.telegram.desktop"] = true, telegramdesktop = true, telegram = true,
}))
bind("Сегодняшняя заметка Neovim", "SUPER + CTRL + code:32",
    scratchpad("notes", "alacritty --class daily-note -e nvim -c 'luafile ~/.config/hypr/daily.lua'", {
        ["daily-note"] = true,
    }))

local function menu(description, key, mode)
    bind(description, "SUPER + " .. key, hl.dsp.exec_cmd("~/.dotfiles/scripts/desktop-menu " .. mode))
end
menu("Обзор окон", "code:49", "overview") -- grave
menu("Bluetooth", "code:30", "bluetooth") -- U
menu("История уведомлений", "code:57", "history") -- N
menu("Калькулятор", "SHIFT + code:40", "calc") -- D
menu("Питание", "SHIFT + code:53", "power") -- X
menu("Аудиовыход", "SHIFT + code:38", "audio") -- A
menu("Мониторы HDMI", "CTRL + code:33", "displays") -- P

bind("Снимок окна", "SUPER + ALT + code:39", hl.dsp.exec_cmd("~/.dotfiles/scripts/desktop-capture window"))
bind("Разметка снимка Satty", "SUPER + CTRL + SHIFT + code:39", hl.dsp.exec_cmd("~/.dotfiles/scripts/desktop-capture edit"))
bind("Запись области GIF", "SUPER + SHIFT + code:42", hl.dsp.exec_cmd("~/.dotfiles/scripts/desktop-capture gif"))

bind("Блокировка экрана", "SUPER + Z", hl.dsp.exec_cmd("hyprlock --grace 0"))
bind("Выход из Hyprland", "SUPER + SHIFT + Z", hl.dsp.exit())

-- Launchers and system tools
bind("Терминал Alacritty", "SUPER + code:36", hl.dsp.exec_cmd(term)) -- RETURN
bind("Монитор процессов htop", "SUPER + SHIFT + code:27", hl.dsp.exec_cmd(term .. " -e htop")) -- R
bind("Файловый менеджер Yazi", "SUPER + code:27", hl.dsp.exec_cmd(term .. " -e yazi")) -- R
bind("Сеть nmtui", "SUPER + SHIFT + code:25", hl.dsp.exec_cmd(term .. " -e nmtui")) -- W
bind("Приложения Rofi", "SUPER + code:40", hl.dsp.exec_cmd("rofi -show drun")) -- D
bind("Эмодзи", "SUPER + SHIFT + code:26", hl.dsp.exec_cmd("rofi -modi emoji -show emoji")) -- E
bind("Пипетка Hyprpicker", "SUPER + code:33", hl.dsp.exec_cmd("hyprpicker")) -- P
bind("Подключить Wi-Fi", "SUPER + code:53", hl.dsp.exec_cmd("nmcli device connect wlp3s0")) -- X
bind("Obsidian", "SUPER + code:32", hl.dsp.exec_cmd("obsidian")) -- O
bind("Telegram", "SUPER + code:28", hl.dsp.exec_cmd("Telegram")) -- T
bind("Cursor", "SUPER + code:54", hl.dsp.exec_cmd("~/.local/bin/cursor")) -- C
bind("Последний скриншот", "SUPER + SHIFT + code:32", hl.dsp.exec_cmd("sh ~/.dotfiles/scripts/open-last-screenshot.sh")) -- O

-- Browsers
bind("Firefox", "SUPER + code:25", hl.dsp.exec_cmd("firefox")) -- W
bind("Chromium", "SUPER + code:26", hl.dsp.exec_cmd("chromium")) -- E

-- Audio and brightness
local function osd(description, keys, action, repeatable)
    for _, key in ipairs(keys) do
        bind(description, key, hl.dsp.exec_cmd("~/.dotfiles/scripts/desktop-osd " .. action),
            { locked = repeatable, repeating = repeatable })
    end
end
osd("Микрофон", { "SUPER + code:58", "code:156" }, "mic", false)
osd("Отключить звук", { "SUPER + SHIFT + code:58", "code:121" }, "volume -t", false)
osd("Тише", { "SUPER + code:20", "code:122" }, "volume -d 5", true)
osd("Громче", { "SUPER + code:21", "code:123" }, "volume -i 5", true)
osd("Яркость +1%", { "SUPER + SHIFT + code:111" }, "brightness +1% +", true)
osd("Яркость −1%", { "SUPER + SHIFT + code:116" }, "brightness 1%- -", true)
osd("Яркость +5%", { "code:233" }, "brightness +5% +", true)
osd("Яркость −5%", { "code:232" }, "brightness 5%- -", true)

-- Screenshot full
bind("Скриншот экрана", "SUPER + code:39", hl.dsp.exec_cmd("sh ~/.dotfiles/scripts/screenshot-full")) -- S
bind("Скриншот экрана", "code:107", hl.dsp.exec_cmd("sh ~/.dotfiles/scripts/screenshot-full")) -- S
-- Screenshot selection
bind("Скриншот области", "SUPER + SHIFT + code:39", hl.dsp.exec_cmd("sh ~/.dotfiles/scripts/screenshot-sel")) -- S

-- Workspaces
for i = 1, 9 do
    bind("Рабочий стол " .. i, "SUPER + code:" .. (9 + i), hl.dsp.focus({ workspace = i })) -- 1..9
    bind("Переместить на рабочий стол " .. i, "SUPER + SHIFT + code:" .. (9 + i), hl.dsp.window.move({ workspace = i })) -- 1..9
end

-- H/J/K/L: focus, swap, resize
for i, direction in ipairs({ "left", "down", "up", "right" }) do
    local key = "code:" .. (42 + i)
    local label = ({ "влево", "вниз", "вверх", "вправо" })[i]
    local step = (i == 1 or i == 3) and -60 or 60
    local horizontal = i == 1 or i == 4
    bind("Фокус " .. label, "SUPER + " .. key, hl.dsp.focus({ direction = direction }))
    bind("Поменять окна местами " .. label, "SUPER + SHIFT + " .. key, hl.dsp.window.swap({ direction = direction }))
    bind("Размер окна " .. label, "SUPER + CTRL + " .. key, hl.dsp.window.resize({
        x = horizontal and step or 0, y = horizontal and 0 or step, relative = true,
    }), { repeating = true })
end

bind("Предыдущий рабочий стол", "SUPER + code:23", hl.dsp.focus({ workspace = "previous" })) -- Tab
bind("Предыдущее окно", "SUPER + code:38", function() -- A
    local last = hl.get_last_window()
    if last then hl.dispatch(hl.dsp.focus({ window = last })) end
end)
bind("Выпадающий терминал", "SUPER + code:65", function() -- Space
    if #hl.get_windows({ class = "scratch-terminal" }) == 0 then
        hl.exec_cmd(term .. " --class scratch-terminal")
    else
        hl.dispatch(hl.dsp.workspace.toggle_special("term"))
    end
end)
bind("История буфера обмена", "SUPER + code:55", hl.dsp.exec_cmd("~/.dotfiles/scripts/desktop-clipboard pick")) -- V
bind("Показать или скрыть Waybar", "SUPER + code:56", hl.dsp.exec_cmd("pkill -USR1 -x waybar")) -- B
bind("Группа окон", "SUPER + code:42", hl.dsp.group.toggle()) -- G
bind("Список окон", "SUPER + code:9", hl.dsp.exec_cmd("rofi -show window")) -- Escape

-- Resize window
bind("Уменьшить ширину", "SUPER + code:34", hl.dsp.window.resize({ x = -120, y = 0, relative = true }), { locked = true, repeating = true }) -- bracketleft
bind("Увеличить ширину", "SUPER + code:35", hl.dsp.window.resize({ x = 120, y = 0, relative = true }),  { locked = true, repeating = true }) -- bracketright

-- Window mode toggles
bind("Полный экран", "SUPER + code:41", hl.dsp.window.fullscreen()) -- F
bind("Плавающее окно", "SUPER + SHIFT + code:41", hl.dsp.window.float({ action = "toggle" })) -- F
bind("Закрыть окно", "SUPER + code:24", hl.dsp.window.close()) -- Q
bind("Сон", "SUPER + SHIFT + code:24", hl.dsp.exec_cmd("systemctl suspend")) -- Q
bind("Закрепить окно", "SUPER + SHIFT + code:33", hl.dsp.window.pin()) -- P

bind("Запись клавиш", "SUPER + SHIFT + code:56", hl.dsp.exec_cmd("sh ~/.dotfiles/scripts/keylogger-toggle.sh")) -- B

bind("OBS пауза записи", "SUPER + code:73", hl.dsp.exec_cmd("obs-cmd recording toggle-pause")) -- F7
bind("OBS запись", "SUPER + code:74", hl.dsp.exec_cmd("obs-cmd recording toggle")) -- F8

-- === Mouse: Move and resize windows ===
bind("Перетащить окно", "SUPER + mouse:272", hl.dsp.window.drag())
bind("Изменить размер мышью", "SUPER + mouse:273", hl.dsp.window.resize())

hl.config({
    input = {
        -- XKB handles Super+I and Caps Lock without a config reload.
        kb_file = os.getenv("HOME") .. "/.config/hypr/layouts.xkb",
        follow_mouse = 0,
        repeat_rate = 70,
        repeat_delay = 290,
    },

    cursor = {
        -- Mirrored HDMI-A-1 drew a second, frozen cursor in the center: its
        -- hardware cursor plane never got position updates. Software only.
        no_hardware_cursors = true,
        hide_on_key_press = true,
    },

    misc = {
        force_default_wallpaper = 0,   -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo = true,  -- If true disables the random hyprland logo / anime girl background. :(
    },
})
