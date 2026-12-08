# Linux Desktop Customization

Themes, shortcuts and keymap tweaks for any standard **Linux** desktop
environment (XFCE, GNOME, KDE and so on).
These steps rely on
Linux tools (`setxkbmap`, `~/.themes`, XFCE) and do not apply to macOS.

::: tip Termux users
For the Termux specific setup (packages, startup script, Termux theme and font),
see [Native Desktop](/termux/native-desktop).
:::

## Themes and Icons

```bash
mkdir -p ~/.themes && cd ~/.themes
wget https://github.com/vinceliuice/MacTahoe-gtk-theme/raw/refs/heads/main/release/MacTahoe-Dark.tar.xz
tar -xf MacTahoe-Dark.tar.xz
rm -rf MacTahoe-Dark.tar.xz

git clone https://github.com/vinceliuice/MacTahoe-icon-theme
cd MacTahoe-icon-theme
./install.sh -t default -d ~/.icons
rm -rf ../MacTahoe-icon-theme

mkdir -p ~/.local/share/xfce4/terminal/colorschemes
cd ~/.local/share/xfce4/terminal/colorschemes
wget https://github.com/dracula/xfce4-terminal/raw/refs/heads/master/Dracula.theme

mkdir -p ~/.local/share/gtksourceview-4/styles
cd ~/.local/share/gtksourceview-4/styles
wget https://github.com/dracula/mousepad/raw/refs/heads/master/dracula.xml
```

## Keyboard Shortcuts

| Function             | Command                   | Shortcut      |
| -------------------- | ------------------------- | ------------- |
| Application Launcher | `rofi -show drun`         | `Alt+Space`   |
| Clipboard Manager    | `xfce4-clipman-history`   | `Super+Alt+V` |
| Main Menu            | `xfce4-popup-whiskermenu` | `Super`       |

## Keymap

> All things here are need to add in autostart menu.

1. Set `caps_lock` key as `esc`

```
Name        : Caps to Esc
Description : Remaps Caps Lock to Escape
Command     : sh -c "sleep 2 && setxkbmap -option '' && setxkbmap -layout us -option caps:escape"
```
