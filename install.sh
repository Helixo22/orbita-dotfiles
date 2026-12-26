#!/bin/sh
# Installs Orbita as symlinks to this folder. Everything it replaces is backed up first.
# --activate: also starts Orbita in the current session
set -eu
qui=$(cd "$(dirname "$0")" && pwd); c="$HOME/.config"
manca=""
for p in Hyprland qs hyprlock hypridle hyprsunset cliphist wl-copy grim slurp jq ddcutil gamemoded powerprofilesctl gpu-screen-recorder magick ffmpeg notify-send playerctl kitty python3; do
  command -v "$p" >/dev/null || manca="$manca $p"; done
[ -z "$manca" ] || { echo "Missing commands:$manca"; echo "See Requirements in README.md"; exit 1; }

b="$HOME/.local/share/orbita/backup-$(date +%Y%m%d-%H%M%S)"; mkdir -p "$b"
collega() { # sorgente destinazione
  mkdir -p "$(dirname "$2")"
  [ "$(readlink -f "$2" 2>/dev/null)" = "$(readlink -f "$1")" ] && return 0
  r=${2#"$HOME"/}
  if [ -e "$2" ] || [ -L "$2" ]; then mkdir -p "$b/$(dirname "$r")"; cp -a "$2" "$b/$r"; else echo "$r" >> "$b/nuovi"; fi
  # sostituzione atomica: il file non manca mai, nemmeno per un istante
  ln -s "$1" "$2.orbita-nuovo"; mv -fT "$2.orbita-nuovo" "$2"
}
mkdir -p "$c/orbita" "$c/hypr" "$HOME/.local/share/orbita"
{ gsettings get org.gnome.desktop.interface color-scheme; gsettings get org.gnome.desktop.interface gtk-theme; } | tr -d "'" > "$b/gsettings"

# colori iniziali, prima di collegare i file che li usano
[ -e "$c/orbita/kitty.conf" ] || "$qui/bin/orbita-tema" scuro '#FF9F7C' '#30110A' 0.89 orbita
# monitor e programmi di questo PC: un file tuo, mai toccato dagli aggiornamenti
[ -e "$c/hypr/local.lua" ] || cp "$qui/hypr/local.example.lua" "$c/hypr/local.lua"

for f in "$qui"/bin/*; do collega "$f" "$HOME/.local/bin/$(basename "$f")"; done
collega "$qui/quickshell" "$c/quickshell/orbita"
# hyprland.lua per ultimo: Hyprland ricarica appena cambia
for f in orbita.lua keybinds.lua hypridle.conf hyprlock.conf hyprland.lua; do collega "$qui/hypr/$f" "$c/hypr/$f"; done
collega "$c/orbita/gtk.css" "$c/gtk-3.0/gtk.css"
collega "$c/orbita/gtk4.css" "$c/gtk-4.0/gtk.css"

k="$c/kitty/kitty.conf"
if ! grep -qs 'orbita/kitty.conf' "$k"; then
  mkdir -p "$c/kitty"
  if [ -f "$k" ]; then mkdir -p "$b/.config/kitty"; cp -p "$k" "$b/.config/kitty/kitty.conf"; sed -i '/ambxst\/kitty.conf/d' "$k"; fi
  printf '\n# Orbita colours, generated from the chosen theme\ninclude %s/orbita/kitty.conf\n' "$c" >> "$k"
fi
rmdir "$b" 2>/dev/null || true
echo "Installed. Backup in $b"
echo "Set your monitors and programs in $c/hypr/local.lua"

if [ "${1:-}" = --activate ]; then
  if command -v ambxst >/dev/null; then ambxst quit >/dev/null 2>&1 || true; sleep 1; pkill -f "qs -p .*/ambxst/shell.qml" || true; sleep .5; fi
  hyprctl reload >/dev/null
  "$qui/bin/orbita" avvia >/dev/null 2>&1
  pgrep -x hypridle >/dev/null || setsid -f hypridle >/dev/null 2>&1
  pgrep -f 'cliphist -max-items' >/dev/null || setsid -f wl-paste --watch cliphist -max-items 400 store >/dev/null 2>&1
fi
