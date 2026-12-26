-- Orbita: aspetto, animazioni e avvio della shell
local home = os.getenv("HOME")

hl.on("hyprland.start", function ()
    hl.exec_cmd(home .. "/.local/bin/orbita avvia")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("wl-paste --watch cliphist -max-items 400 store")
end)

-- Curve del design: molla leggera in apertura, decelerazione morbida altrove
hl.curve("orbitaMolla",   { type = "bezier", points = { {0.28, 1.18}, {0.42, 1} } })
hl.curve("orbitaMorbida", { type = "bezier", points = { {0.22, 1},    {0.36, 1} } })
hl.curve("orbitaEsci",    { type = "bezier", points = { {0.4, 0},     {1, 1}    } })

hl.animation({ leaf = "global",        enabled = true, speed = 4,   bezier = "orbitaMorbida" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4.2, bezier = "orbitaMolla",   style = "popin 90%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 1.8, bezier = "orbitaEsci",    style = "popin 94%" })
hl.animation({ leaf = "windowsMove",   enabled = true, speed = 4,   bezier = "orbitaMorbida" })
hl.animation({ leaf = "border",        enabled = true, speed = 3,   bezier = "orbitaMorbida" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 2.2, bezier = "orbitaMorbida" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.6, bezier = "orbitaMorbida" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 4.4, bezier = "orbitaMorbida", style = "slidefade 22%" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 4, bezier = "orbitaMorbida", style = "slidefadevert 18%" })
hl.animation({ leaf = "layers",        enabled = true, speed = 2.4, bezier = "orbitaMorbida", style = "fade" })

-- Vetro dietro barra e isola; la superficie grande dell'isola esiste solo da aperta.
-- Le animazioni di questi livelli le fa la shell.
hl.layer_rule({ name = "orbita-barra",      match = { namespace = "^orbita-barra$" },      blur = true, ignore_alpha = 0.4 })
hl.layer_rule({ name = "orbita-panoramica", match = { namespace = "^orbita-panoramica$" }, blur = true, ignore_alpha = 0.2, no_anim = true })
hl.layer_rule({ name = "orbita-isola",      match = { namespace = "^orbita-isola$" },      blur = true, ignore_alpha = 0.4, no_anim = true })
hl.layer_rule({ name = "orbita-velo",       match = { namespace = "^orbita-velo$" },       no_anim = true })
hl.layer_rule({ name = "orbita-fuori",      match = { namespace = "^orbita-fuori$" },      no_anim = true })
hl.layer_rule({ name = "orbita-selezione",  match = { namespace = "^selection$" },         no_anim = true })

hl.window_rule({ name = "orbita-traslucide", match = { class = "^(code|Code|discord|vesktop|spotifast|Spotify)$" }, opacity = "0.93 0.88" })

-- Valori scelti dalle Impostazioni (generato dalla shell), con un ripiego al primo avvio
local scelte = loadfile(home .. "/.config/orbita/hypr.lua")
if scelte then scelte() else
    hl.config({
        general = { gaps_in = 4, gaps_out = 10, border_size = 2, col = { active_border = "rgba(ff9f7cff)", inactive_border = "rgba(ffffff38)" } },
        decoration = {
            rounding = 18, inactive_opacity = 0.96,
            blur = { enabled = true, size = 7, passes = 2 },
            shadow = { enabled = true, range = 24, render_power = 3, color = "rgba(00000052)" },
        },
    })
end
