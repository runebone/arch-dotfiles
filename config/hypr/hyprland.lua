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
-- hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "1" })
hl.monitor({ output = "eDP-1", mode = "1920x1080@60", position = "0x0", scale = "1" })
-- hl.monitor({ output = "HDMI-A-1", mode = "preferred", position = "1920x0", scale = "1" })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@120", position = "auto", scale = "1", mirror = "eDP-1" })

-- === WORKSPACE BINDING ===
for i = 1, 9 do
    hl.workspace_rule({ workspace = tostring(i), monitor = "eDP-1" })
end

-- === AUTOSTART PROGRAMS ===
hl.on("hyprland.start", function()
    hl.exec_cmd("swaybg -i ~/.bg -m fill")
    hl.exec_cmd("waybar")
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

hl.bind("SUPER + Z",         hl.dsp.exec_cmd("hyprlock --grace 0"))
hl.bind("SUPER + SHIFT + Z", hl.dsp.exit())

-- Launchers and system tools
hl.bind("SUPER + code:36",         hl.dsp.exec_cmd(term))                                              -- RETURN
hl.bind("SUPER + SHIFT + code:27", hl.dsp.exec_cmd(term .. " -e htop"))                                -- R
hl.bind("SUPER + code:27",         hl.dsp.exec_cmd(term .. " -e yazi"))                                -- R
hl.bind("SUPER + SHIFT + code:25", hl.dsp.exec_cmd(term .. " -e nmtui"))                               -- W
hl.bind("SUPER + code:40",         hl.dsp.exec_cmd("rofi -show drun"))                                 -- D
hl.bind("SUPER + SHIFT + code:26", hl.dsp.exec_cmd("rofi -modi emoji -show emoji"))                    -- E
hl.bind("SUPER + code:33",         hl.dsp.exec_cmd("hyprpicker"))                                      -- P
hl.bind("SUPER + code:53",         hl.dsp.exec_cmd("nmcli device connect wlp3s0"))                     -- X
hl.bind("SUPER + code:32",         hl.dsp.exec_cmd("obsidian"))                                        -- O
hl.bind("SUPER + code:28",         hl.dsp.exec_cmd("Telegram"))                                        -- T
hl.bind("SUPER + code:54",         hl.dsp.exec_cmd("~/.local/bin/cursor"))                              -- C
hl.bind("SUPER + SHIFT + code:32", hl.dsp.exec_cmd("sh ~/.dotfiles/scripts/open-last-screenshot.sh"))  -- O

-- Browsers
hl.bind("SUPER + code:25", hl.dsp.exec_cmd("firefox"))  -- W
hl.bind("SUPER + code:26", hl.dsp.exec_cmd("chromium")) -- E

-- Audio and brightness
local function osd(keys, action, repeatable)
    for _, key in ipairs(keys) do
        hl.bind(key, hl.dsp.exec_cmd("~/.dotfiles/scripts/desktop-osd " .. action),
            { locked = repeatable, repeating = repeatable })
    end
end
osd({ "SUPER + code:58", "code:156" }, "mic", false)
osd({ "SUPER + SHIFT + code:58", "code:121" }, "volume -t", false)
osd({ "SUPER + code:20", "code:122" }, "volume -d 5", true)
osd({ "SUPER + code:21", "code:123" }, "volume -i 5", true)
osd({ "SUPER + SHIFT + code:111" }, "brightness +1% +", true)
osd({ "SUPER + SHIFT + code:116" }, "brightness 1%- -", true)
osd({ "code:233" }, "brightness +5% +", true)
osd({ "code:232" }, "brightness 5%- -", true)

-- Screenshot full
hl.bind("SUPER + code:39", hl.dsp.exec_cmd("sh ~/.dotfiles/scripts/screenshot-full")) -- S
hl.bind("code:107",        hl.dsp.exec_cmd("sh ~/.dotfiles/scripts/screenshot-full")) -- S
-- Screenshot selection
hl.bind("SUPER + SHIFT + code:39", hl.dsp.exec_cmd("sh ~/.dotfiles/scripts/screenshot-sel")) -- S

-- Workspaces
for i = 1, 9 do
    hl.bind("SUPER + code:" .. (9 + i),         hl.dsp.focus({ workspace = i }))       -- 1..9
    hl.bind("SUPER + SHIFT + code:" .. (9 + i), hl.dsp.window.move({ workspace = i })) -- 1..9
end

-- H/J/K/L: focus, swap, resize
for i, direction in ipairs({ "left", "down", "up", "right" }) do
    local key = "code:" .. (42 + i)
    local step = (i == 1 or i == 3) and -60 or 60
    local horizontal = i == 1 or i == 4
    hl.bind("SUPER + " .. key, hl.dsp.focus({ direction = direction }))
    hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.swap({ direction = direction }))
    hl.bind("SUPER + CTRL + " .. key, hl.dsp.window.resize({
        x = horizontal and step or 0, y = horizontal and 0 or step, relative = true,
    }), { repeating = true })
end

hl.bind("SUPER + code:23", hl.dsp.focus({ workspace = "previous" })) -- Tab
hl.bind("SUPER + code:38", function() -- A
    local last = hl.get_last_window()
    if last then hl.dispatch(hl.dsp.focus({ window = last })) end
end)
hl.bind("SUPER + code:65", function() -- Space
    if #hl.get_windows({ class = "scratch-terminal" }) == 0 then
        hl.exec_cmd(term .. " --class scratch-terminal")
    else
        hl.dispatch(hl.dsp.workspace.toggle_special("term"))
    end
end)
hl.bind("SUPER + code:55", hl.dsp.exec_cmd("~/.dotfiles/scripts/desktop-clipboard pick")) -- V
hl.bind("SUPER + code:56", hl.dsp.exec_cmd("pkill -USR1 -x waybar")) -- B
hl.bind("SUPER + code:42", hl.dsp.group.toggle()) -- G
hl.bind("SUPER + code:9", hl.dsp.exec_cmd("rofi -show window")) -- Escape

-- Resize window
hl.bind("SUPER + code:34", hl.dsp.window.resize({ x = -120, y = 0, relative = true }), { locked = true, repeating = true }) -- bracketleft
hl.bind("SUPER + code:35", hl.dsp.window.resize({ x = 120, y = 0, relative = true }),  { locked = true, repeating = true }) -- bracketright

-- Window mode toggles
hl.bind("SUPER + code:41",         hl.dsp.window.fullscreen())                 -- F
hl.bind("SUPER + SHIFT + code:41", hl.dsp.window.float({ action = "toggle" })) -- F
hl.bind("SUPER + code:24",         hl.dsp.window.close())                      -- Q
hl.bind("SUPER + SHIFT + code:24", hl.dsp.exec_cmd("systemctl suspend"))       -- Q
hl.bind("SUPER + SHIFT + code:33", hl.dsp.window.pin())                        -- P

hl.bind("SUPER + SHIFT + code:56", hl.dsp.exec_cmd("sh ~/.dotfiles/scripts/keylogger-toggle.sh")) -- B

hl.bind("SUPER + code:73", hl.dsp.exec_cmd("obs-cmd recording toggle-pause")) -- F7
hl.bind("SUPER + code:74", hl.dsp.exec_cmd("obs-cmd recording toggle"))       -- F8

-- === Mouse: Move and resize windows ===
hl.bind("SUPER + mouse:272", hl.dsp.window.drag())
hl.bind("SUPER + mouse:273", hl.dsp.window.resize())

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
    },

    misc = {
        force_default_wallpaper = 0,   -- Set to 0 or 1 to disable the anime mascot wallpapers
        disable_hyprland_logo = true,  -- If true disables the random hyprland logo / anime girl background. :(
    },
})
