-- Orbita: base di Hyprland. Monitor, programmi e autostart personali vanno in ~/.config/hypr/local.lua
-- (parti da local.example.lua). Aspetto e shell in orbita.lua, scorciatoie in keybinds.lua.
local dir = os.getenv("HOME") .. "/.config/hypr/"

-- Monitor non descritti in local.lua: risoluzione migliore, posizione automatica
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.on("hyprland.start", function ()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE XDG_SESSION_CLASS XDG_SESSION_DESKTOP HYPRLAND_INSTANCE_SIGNATURE && systemctl --user start xdg-desktop-portal-hyprland")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
end)

---- AMBIENTE ----
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("HYPRCURSOR_THEME", "Bibata-Modern-Classic")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("GDK_BACKEND", "wayland,x11,*")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "auto") -- Discord, VS Code ecc. in Wayland nativo
hl.env("MOZ_ENABLE_WAYLAND", "1")

---- COMPORTAMENTO ----
hl.config({
    general   = { layout = "dwindle", resize_on_border = false, allow_tearing = false },
    dwindle   = { preserve_split = true },
    master    = { new_status = "master" },
    scrolling = { fullscreen_on_one_column = true },
    misc = {
        force_default_wallpaper  = 0,
        disable_hyprland_logo    = true,
        disable_splash_rendering = true,
        background_color         = 0x0A101F,
        vrr                      = 2,       -- solo finestre a schermo intero (giochi)
    },
    input = {
        kb_layout     = "us",
        follow_mouse  = 1,
        sensitivity   = 0,
        accel_profile = "flat",             -- niente accelerazione del mouse
        touchpad      = { natural_scroll = false },
    },
})
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

---- FINESTRE ----
hl.window_rule({ name = "suppress-maximize-events", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
    -- trascinamenti nelle app XWayland
    name  = "fix-xwayland-drags",
    match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
    no_focus = true,
})

-- Prima il file personale, se c'è: le scorciatoie leggono da lì i programmi
local mio = io.open(dir .. "local.lua")
if mio then mio:close(); dofile(dir .. "local.lua") end
dofile(dir .. "orbita.lua")
dofile(dir .. "keybinds.lua")
