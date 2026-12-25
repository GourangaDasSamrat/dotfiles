# Termux Native Desktop Setup

## Initial Setup

### Grant Storage Permission

```bash
termux-setup-storage
```

## Installation

### Install Core Packages and Dependencies

Update the system and install essential packages:

```bash
apt update && apt upgrade -y
apt install x11-repo tur-repo -y
apt install git curl termux-x11-nightly termux-services termux-api pulseaudio ttf-jetbrains-mono-nerd -y

apt install xfce4 xfce4-whiskermenu-plugin xfce4-clipman-plugin xfce4-screenshooter xfce4-docklike-plugin xfce4-panel-profiles xfce4-taskmanager xorg-setxkbmap xclip -y
```

### Setup Startup Script

```bash
ln -s $HOME/dotfiles/docs/termux/native-desktop.sh $PREFIX/bin/desktop
chmod +x $HOME/dotfiles/docs/termux/native-desktop.sh
```

#### Usage

```bash
desktop start   # Start XFCE Desktop + Termux-X11
desktop stop    # Stop XFCE Desktop + Termux-X11
```

### SSH

### Register ssh-agent in `termux-services`

```bash
sv-enable ssh-agent
sv up ssh-agent
```

### Unregister sshd in `termux-services`

```bash
sv down sshd
sv-disable sshd
```

## Customization

> Desktop themes, icons, keyboard shortcuts and keymap tweaks that work on any Linux desktop environment are in [Linux Desktop Customization](/linux/desktop-customization).

### Install Termux Theme

```bash
cd ~/.termux
wget https://github.com/adi1090x/termux-style/raw/refs/heads/master/colors/dracula.properties
mv dracula.properties colors.properties
```

### Update Termux Homepage

Edit the MOTD (Message of the Day) file:

```bash
nano $PREFIX/etc/motd
```

### Symlink font

```bash
ln -s $PREFIX/share/fonts/TTF/JetBrainsMonoNerdFont-Regular.ttf $HOME/.termux/font.ttf
```

### Configure GPG Agent

Edit the GPG configuration:

```bash
nano ~/.gnupg/gpg-agent.conf
```

Add the following line:

```bash
pinentry-program $PREFIX/bin/pinentry-gnome3
```
