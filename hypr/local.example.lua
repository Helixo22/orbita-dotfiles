-- Copy to ~/.config/hypr/local.lua. Everything here is optional and stays on your machine.
-- Names for `output`: hyprctl monitors

-- A horizontal monitor gets the bar, a rotated one (transform = 1 or 3) gets the sidebar.
-- hl.monitor({ output = "DP-1", mode = "2560x1440@144", position = "1080x240", scale = 1 })
-- hl.monitor({ output = "DP-2", mode = "1920x1080@60",  position = "0x0",      scale = 1, transform = 1 })

-- Workspaces 1-5 on the first monitor, 6-10 on the second. The bar shows the five of its monitor.
-- for i = 1, 10 do
--     hl.workspace_rule({ workspace = tostring(i), monitor = i <= 5 and "DP-1" or "DP-2", default = (i == 1 or i == 6) })
-- end

-- Programs started at login
-- hl.on("hyprland.start", function () hl.exec_cmd("wp-penguin --daemon") end)

-- Programs opened by SUPER+W and SUPER+S: command, name shown in the shortcuts list
orbita_apps = {
    browser = { "zen-browser", "Zen" },
    music   = { "spotify-launcher", "Spotify" },
}
