<p align="center"><img src="docs/logo.svg" width="112" alt="Orbita logo"></p>
<h1 align="center">Orbita</h1>
<p align="center">Hyprland dotfiles with a shell that changes shape with your monitors.<br>A bar on horizontal screens, a sidebar on vertical ones, one island for everything else.</p>

![Orbita on a vertical and a horizontal monitor](docs/hero.webp)

The shell is written from scratch in [Quickshell](https://quickshell.org). There is no separate notification daemon, launcher, clipboard menu or settings app to theme: it is all one program.

## What it does

| | |
|---|---|
| **Island** | Shows the time, what is playing and how far you are. It grows into the panel you open and shrinks back |
| **Desktops** | Numbers only. The current one opens up and shows its apps, click an icon to focus that window |
| **Control panel** | Notifications, calendar, music, Wi-Fi, Bluetooth, night light, volume, microphone, brightness, CPU, memory and temperature |
| **Search** | Apps, files, a calculator and the web |
| **Clipboard, emoji, notes** | Same island, one shortcut each |
| **Overview** | The current desktop large, the others in a row below |
| **Settings** | Nine accents, light and dark, translucency, corners, borders and size, with a live preview of your real monitors |
| **Performance mode** | Turns off blur, shadows, animations and the animated wallpaper, turns on GameMode. Can follow your games |
| **Lock screen** | hyprlock with the clock and a music card |

## Screenshots

| Control panel | Music |
|---|---|
| ![Control panel](docs/panel.webp) | ![Music](docs/music.webp) |

| Search | Overview |
|---|---|
| ![Search](docs/search.webp) | ![Overview](docs/overview.webp) |

| Settings | Light theme |
|---|---|
| ![Settings](docs/settings.webp) | ![Light theme](docs/light.webp) |

## Requirements

Built and used on Arch Linux with Hyprland 0.57 (Lua config) and Quickshell 0.3. Older Hyprland versions without the Lua config will not work.

```sh
sudo pacman -S --needed hyprland quickshell hyprlock hypridle hyprsunset cliphist wl-clipboard \
  grim slurp jq ddcutil gamemode power-profiles-daemon gpu-screen-recorder imagemagick ffmpeg \
  libnotify playerctl kitty python python-pillow librsvg inter-font noto-fonts-emoji
```

Optional: `satty` (screenshot editor), `hyprpicker` (colour picker), `nautilus`, `btop`, `qt6ct`, `bibata-cursor-theme` (AUR), [wp-penguin](https://github.com/Helixo22/wp-penguin) (animated wallpaper).

## Install

```sh
git clone https://github.com/Helixo22/orbita-dotfiles
cd orbita-dotfiles
./install.sh --activate
```

The installer links the files to this folder, so keep it where it is. Everything it replaces goes to `~/.local/share/orbita/backup-*` first, and `orbita-ripristina` puts it back.

Then open `~/.config/hypr/local.lua` and describe your monitors. That file is yours: updates never touch it. It is also where you choose the browser and music app, and what starts at login.

## Shortcuts

| Keys | Action |
|---|---|
| `Super` | Search |
| `Super` `Tab` | Overview |
| `Super` `Shift` `D` | Control panel |
| `Super` `V` · `.` · `N` | Clipboard · emoji · notes |
| `Super` `Shift` `M` | Now playing |
| `Super` `Shift` `C` | Settings |
| `Super` `Shift` `I` | Light or dark |
| `Super` `Shift` `G` | Performance mode |
| `Super` `Shift` `S` | Screenshot of an area |
| `Super` `Shift` `R` | Record the screen |
| `Super` `L` · `Esc` | Lock · session menu |
| `Super` `Shift` `H` | All shortcuts |

In fullscreen the bar and the island hide. Touch the edge of the screen to bring them back, or pin them.

## Commands

The code and the commands are in Italian, the interface is in English.

| Command | Action |
|---|---|
| `orbita avvia` · `ferma` · `riavvia` | Start · stop · restart the shell |
| `orbita apri NAME` | Open `centro` (control panel), `cerca` (search), `panoramica` (overview), `appunti` (clipboard), `emoji`, `note`, `media`, `audio`, `sessione` |
| `orbita impostazioni` | Settings |
| `orbita tema` · `prestazioni` | Switch theme · performance mode |
| `orbita log` | Errors, if something looks wrong |
| `orbita-ripristina` | Back to the configuration you had before |

## Folders

| Path | Content |
|---|---|
| `quickshell/core` | Theme, saved settings, services such as audio, media, network and notifications |
| `quickshell/isola` | The island and every shape it takes |
| `quickshell/barra` | Bar and sidebar |
| `quickshell/panoramica`, `impostazioni` | Overview, settings |
| `quickshell/ui` | Shared components |
| `hypr` | Hyprland, shortcuts, idle and lock screen |
| `bin` | Scripts used by the shell and the shortcuts |

Settings and generated colours live in `~/.config/orbita`.

## Credits

- [Quickshell](https://quickshell.org) and [Hyprland](https://hypr.land)
- [Phosphor Icons](https://phosphoricons.com), MIT
- [Emojibase](https://emojibase.dev), MIT, for the emoji names
- [Inter](https://rsms.me/inter), not bundled

The Zen Browser mark belongs to its owners.

## License

[MIT](LICENSE)
