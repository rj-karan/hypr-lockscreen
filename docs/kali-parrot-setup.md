# Kali Linux / Parrot OS — Full Setup Guide

Kali and Parrot typically run **X11** with XFCE or i3. This guide covers both X11 and Wayland.

---

## Check your session type first

```bash
echo $XDG_SESSION_TYPE
```

- If it prints `x11` → follow the **X11** section
- If it prints `wayland` → follow the **Wayland** section

---

## X11 Setup (XFCE / i3 — most common)

### Step 1 — Install packages

```bash
sudo apt update
sudo apt install i3lock xautolock imagemagick
```

- `i3lock` → the lock screen
- `xautolock` → watches for idle and triggers the lock
- `imagemagick` → resizes your wallpaper to fit the screen

### Step 2 — Set up wallpaper folder

```bash
mkdir -p ~/Pictures/wallpapers
cp /path/to/your/image.jpg ~/Pictures/wallpapers/lockscreen.jpg
```

### Step 3 — Test lock screen

```bash
i3lock -n -i ~/Pictures/wallpapers/lockscreen.jpg
```

Type your password and press Enter to unlock.

### Step 4 — Add auto-lock on idle

**If you use i3**, add to `~/.config/i3/config`:

```bash
nano ~/.config/i3/config
```

Add at the bottom:

```bash
# Auto lock after 30 min idle
exec --no-startup-id xautolock -time 30 -locker 'i3lock -n -i /home/YOUR_USERNAME/Pictures/wallpapers/lockscreen.jpg'

# Manual lock: Super+L
bindsym $mod+l exec i3lock -n -i /home/YOUR_USERNAME/Pictures/wallpapers/lockscreen.jpg
```

Save: `Ctrl+O` → `Enter` → `Ctrl+X`

Reload i3:
```bash
i3-msg reload
```

**If you use XFCE**, use the autostart GUI:

1. Open **Session and Startup** → **Application Autostart**
2. Click **Add**
3. Name: `hypr-lockscreen`
4. Command:
```bash
xautolock -time 30 -locker 'i3lock -n -i /home/YOUR_USERNAME/Pictures/wallpapers/lockscreen.jpg'
```
5. Click OK and log out/in

### Step 5 — Add a keyboard shortcut (XFCE)

1. Open **Keyboard** → **Application Shortcuts**
2. Click **Add**
3. Command: `i3lock -n -i /home/YOUR_USERNAME/Pictures/wallpapers/lockscreen.jpg`
4. Press **Super + L** when prompted

---

## Wayland Setup (rare on Kali/Parrot)

### Step 1 — Install packages

```bash
sudo apt install swayidle swaylock
```

### Step 2 — Configure swaylock

```bash
mkdir -p ~/.config/swaylock
nano ~/.config/swaylock/config
```

Paste:

```ini
image=/home/YOUR_USERNAME/Pictures/wallpapers/lockscreen.jpg
scaling=fill
inside-color=00000099
ring-color=ffffff33
key-hl-color=ffffffcc
text-color=ffffffff
line-color=00000000
indicator-radius=80
indicator-thickness=7
show-failed-attempts
```

Save and exit.

### Step 3 — Add swayidle to autostart

```bash
nano ~/.profile
```

Add at the bottom:

```bash
swayidle -w \
  timeout 1800 'swaylock -f' \
  timeout 2100 'wlr-randr --output $(wlr-randr | head -1 | cut -d" " -f1) --off' \
  resume 'wlr-randr --output $(wlr-randr | head -1 | cut -d" " -f1) --on' \
  before-sleep 'swaylock -f' &
```

Save, log out and back in.

---

## Troubleshooting

**i3lock shows black screen instead of wallpaper**

The image might be the wrong format or resolution. Try:
```bash
convert ~/Pictures/wallpapers/lockscreen.jpg \
  -resize $(xdpyinfo | grep dimensions | awk '{print $2}')! \
  /tmp/lock.png
i3lock -n -i /tmp/lock.png
```

**xautolock not triggering**

Check it's running:
```bash
pgrep xautolock
```

Kill and restart if needed:
```bash
killall xautolock
xautolock -time 30 -locker 'i3lock -n -i ~/Pictures/wallpapers/lockscreen.jpg' &
```

**Permission denied on scripts**

Make scripts executable:
```bash
chmod +x scripts/install-debian.sh
chmod +x scripts/lock.sh
```
