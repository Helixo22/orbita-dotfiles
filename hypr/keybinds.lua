-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
-- SCORCIATOIE                                           --
-- Caricato per ultimo da hyprland.lua.                  --
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
--
-- La descrizione ha il formato "Categoria|Testo[|Etichetta tasti]".
-- Impostazioni > Scorciatoie (SUPER + SHIFT + H) mostra solo le scorciatoie con
-- descrizione, raggruppate per categoria nell'ordine di questo file.

local terminal    = "kitty"
local fileManager = "nautilus --new-window"
-- browser e musica si scelgono in local.lua
local apps        = orbita_apps or {}
local browser     = apps.browser or { "xdg-open https://duckduckgo.com", "default" }
local music       = apps.music or { "spotify-launcher", "Spotify" }

-- Toglie un eventuale binding esistente sullo stesso tasto e registra il nuovo
local function bind(keys, dispatcher, desc, opts)
    opts = opts or {}
    opts.description = desc
    hl.unbind(keys)
    hl.bind(keys, dispatcher, opts)
end

local function exec(cmd) return hl.dsp.exec_cmd(cmd) end

-- Comando alla shell, es. orbita("apri cerca")
local function orbita(cmd) return exec("qs -c orbita ipc call orbita " .. cmd) end


---- APP ----
bind("SUPER + T",      exec(terminal),                 "Apps|Terminal (kitty)")
bind("SUPER + RETURN", exec(terminal),                 "Apps|Terminal (kitty)")
bind("SUPER + F",      exec(fileManager),              "Apps|Files (Nautilus)")
bind("SUPER + W",      exec(browser[1]),               "Apps|Browser (" .. browser[2] .. ")")
bind("SUPER + S",      exec(music[1]),                 "Apps|" .. music[2])
bind("SUPER + D",      exec("discord"),                "Apps|Discord")
bind("SUPER + C",      exec("code"),                   "Apps|VS Code")
bind("SUPER + B",      exec(terminal .. " -e btop"),   "Apps|System monitor (btop)")
bind("SUPER + CTRL + A", exec("pavucontrol"),          "Apps|Audio mixer")


---- FINESTRE ----
bind("SUPER + Q",          hl.dsp.window.close(),                       "Windows|Close window")
bind("SUPER + SHIFT + Q",  hl.dsp.window.kill(),                        "Windows|Force close (kill)")
bind("SUPER + SPACE",      hl.dsp.window.float({ action = "toggle" }),  "Windows|Floating or tiled")
bind("SUPER + CTRL + F",   hl.dsp.window.fullscreen(),                  "Windows|Fullscreen")
bind("SUPER + SHIFT + F",  exec(os.getenv("HOME") .. "/.local/bin/orbita-fps"), "Windows|FPS counter (MangoHud)")
bind("SUPER + M",          hl.dsp.window.fullscreen({ mode = "maximized" }), "Windows|Maximize")
bind("SUPER + SHIFT + P",  hl.dsp.window.pin(),                         "Windows|Pin to all workspaces")
bind("SUPER + P",          hl.dsp.window.pseudo(),                      "Windows|Pseudo-tiling")
bind("SUPER + J",          hl.dsp.layout("togglesplit"),                "Windows|Flip split direction")
bind("SUPER + G",          hl.dsp.group.toggle(),                       "Windows|Group into tabs")
bind("ALT + TAB",          hl.dsp.window.cycle_next(),                  "Windows|Next window")

bind("SUPER + left",  hl.dsp.focus({ direction = "left" }),  "Windows|Move focus|SUPER + ←↑→↓")
bind("SUPER + right", hl.dsp.focus({ direction = "right" }))
bind("SUPER + up",    hl.dsp.focus({ direction = "up" }))
bind("SUPER + down",  hl.dsp.focus({ direction = "down" }))

bind("SUPER + SHIFT + left",  hl.dsp.window.move({ direction = "left" }),  "Windows|Move window|SUPER + SHIFT + ←↑→↓")
bind("SUPER + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
bind("SUPER + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
bind("SUPER + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

bind("SUPER + CTRL + left",  hl.dsp.window.resize({ x = -40, y = 0, relative = true }), "Windows|Resize|SUPER + CTRL + ←↑→↓", { repeating = true })
bind("SUPER + CTRL + right", hl.dsp.window.resize({ x = 40,  y = 0, relative = true }), nil, { repeating = true })
bind("SUPER + CTRL + up",    hl.dsp.window.resize({ x = 0, y = -40, relative = true }), nil, { repeating = true })
bind("SUPER + CTRL + down",  hl.dsp.window.resize({ x = 0, y = 40,  relative = true }), nil, { repeating = true })

bind("SUPER + mouse:272", hl.dsp.window.drag(),   "Windows|Drag window|SUPER + left click", { mouse = true })
bind("SUPER + mouse:273", hl.dsp.window.resize(), "Windows|Resize with the mouse|SUPER + right click", { mouse = true })


---- MONITOR ----
bind("SUPER + O",         hl.dsp.focus({ monitor = "+1" }),       "Monitor|Focus the other monitor")
bind("SUPER + SHIFT + O", hl.dsp.window.move({ monitor = "+1" }), "Monitor|Move window to the other monitor")


---- WORKSPACE ----
for i = 1, 10 do
    local key = tostring(i % 10)
    bind("SUPER + " .. key,         hl.dsp.focus({ workspace = i }),
         i == 1 and "Workspace|Go to workspace (1-5 first monitor, 6-10 second)|SUPER + 1…0" or nil)
    bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }),
         i == 1 and "Workspace|Move window to workspace|SUPER + SHIFT + 1…0" or nil)
end
bind("SUPER + grave",       hl.dsp.focus({ workspace = "previous" }), "Workspace|Previous workspace|SUPER + `")
bind("SUPER + Z",           hl.dsp.focus({ workspace = "-1" }),       "Workspace|Workspace to the left")
bind("SUPER + X",           hl.dsp.focus({ workspace = "+1" }),       "Workspace|Workspace to the right")
bind("SUPER + mouse_down",  hl.dsp.focus({ workspace = "e+1" }),      "Workspace|Scroll through workspaces|SUPER + scroll")
bind("SUPER + mouse_up",    hl.dsp.focus({ workspace = "e-1" }))
bind("SUPER + SHIFT + V",   hl.dsp.workspace.toggle_special("magic"),          "Workspace|Toggle scratchpad")
bind("SUPER + ALT + V",     hl.dsp.window.move({ workspace = "special:magic" }), "Workspace|Send window to scratchpad")


---- ORBITA ----
bind("SUPER + Super_L",     orbita("apri cerca"),      "Orbita|Search apps and tools|SUPER", { release = true })
bind("SUPER + SHIFT + D",   orbita("apri centro"),     "Orbita|Control panel")
bind("SUPER + TAB",         orbita("apri panoramica"), "Orbita|Overview")
bind("SUPER + V",           orbita("apri appunti"),    "Orbita|Clipboard history")
bind("SUPER + PERIOD",      orbita("apri emoji"),      "Orbita|Emoji")
bind("SUPER + N",           orbita("apri note"),       "Orbita|Notes")
bind("SUPER + SHIFT + M",   orbita("apri media"),      "Orbita|Now playing")
bind("SUPER + SHIFT + G",   orbita("prestazioni"),     "Orbita|Performance mode")
bind("SUPER + SHIFT + I",   orbita("tema"),            "Orbita|Light or dark theme")
bind("SUPER + COMMA",       exec("wp-penguin"),        "Orbita|Animated wallpaper")
bind("SUPER + SHIFT + C",   orbita("impostazioni Appearance"), "Orbita|Settings")
bind("SUPER + SHIFT + B",   orbita("barra"),           "Orbita|Toggle bar")
bind("SUPER + ALT + B",     exec("~/.local/bin/orbita riavvia"), "Orbita|Restart the shell")


---- SCREENSHOT ----
bind("SUPER + SHIFT + S",   exec("~/.local/bin/orbita-schermata area"), "Screenshot|Area to file and clipboard")
bind("Print",               exec("~/.local/bin/orbita-schermata monitor"), "Screenshot|Current monitor to file and clipboard")
bind("SHIFT + Print",       exec("grim -g \"$(slurp)\" - | satty --filename - --copy-command wl-copy"), "Screenshot|Area to editor (Satty)")
bind("SUPER + SHIFT + R",   orbita("registra"), "Screenshot|Record the screen")
bind("SUPER + CTRL + C",    exec("hyprpicker -a"),           "Screenshot|Pick a colour to clipboard")


---- SISTEMA ----
bind("SUPER + SHIFT + H",   orbita("impostazioni Shortcuts"), "System|List of shortcuts")
bind("SUPER + L",           exec("loginctl lock-session"),   "System|Lock screen")
bind("SUPER + ESCAPE",      orbita("apri sessione"),    "System|Session menu")
bind("SUPER + CTRL + R",    exec("hyprctl reload"),          "System|Reload Hyprland config")
bind("SUPER + SHIFT + ESCAPE", exec("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"), "System|Exit Hyprland")


---- TASTI MULTIMEDIALI ----
bind("XF86AudioRaiseVolume", exec("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), "Media|Volume up, down, mute|Volume keys", { locked = true, repeating = true })
bind("XF86AudioLowerVolume", exec("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      nil, { locked = true, repeating = true })
bind("XF86AudioMute",        exec("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     nil, { locked = true })
bind("XF86AudioMicMute",     exec("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   nil, { locked = true })
bind("XF86AudioPlay",        exec("playerctl play-pause"), "Media|Play, pause, next, previous|Media keys", { locked = true })
bind("XF86AudioPause",       exec("playerctl play-pause"), nil, { locked = true })
bind("XF86AudioNext",        exec("playerctl next"),       nil, { locked = true })
bind("XF86AudioPrev",        exec("playerctl previous"),   nil, { locked = true })

bind("SUPER + ALT + up",   hl.dsp.window.resize({ x = 0, y = -50, relative = true }), nil, { repeating = true })
bind("SUPER + ALT + down", hl.dsp.window.resize({ x = 0, y = 50,  relative = true }), nil, { repeating = true })
