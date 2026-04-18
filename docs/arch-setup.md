# Arch Linux + Hyprland — Full Setup Guide

## What you'll have after this

- **Super + L** → locks screen instantly with your wallpaper
- **30 min idle** → auto locks
- **35 min idle** → monitor turns off
- **Any key / mouse** → monitor turns back on
- **Before suspend** → auto locks

---

## Step 1 — Install packages

```bash
sudo pacman -S swayidle swaylock
```

For **blur effect** on the lock screen (recommended):

```bash
yay -S swaylock-effects
```

> If you don't have `yay`, install it first:
> ```bash
> sudo pacman -S --needed git base-devel
> git clone https://aur.archlinux.org/yay.git
> cd yay && makepkg -si
> ```

---

## Step 2 — Set up your wallpaper folder

Keep your lock wallpaper somewhere safe (not Downloads):

```bash
mkdir -p ~/Pictures/wallpapers
cp /path/to/your/image.jpg ~/Pictures/wallpapers/lockscreen.jpg
```

---

## Step 3 — Configure swaylock

```bash
mkdir -p ~/.config/swaylock
nano ~/.config/swaylock/config
```

Paste this (change the image path to yours):

```ini
image=/home/YOUR_USERNAME/Pictures/wallpapers/lockscreen.jpg
scaling=fill

# Blur — only works with swaylock-effects
blur-size=7
blur-passes=3

# Colors
inside-color=00000099
ring-color=ffffff33
key-hl-color=ffffffcc
text-color=ffffffff
line-color=00000000
separator-color=00000000
inside-wrong-color=ff000066
ring-wrong-color=ff0000aa

# Indicator
indicator-radius=80
indicator-thickness=7
font-size=20

show-failed-attempts
```

Save: `Ctrl+O` → `Enter` → `Ctrl+X`

---

## Step 4 — Add to hyprland.conf

```bash
nano ~/.config/hypr/hyprland.conf
```

Scroll to the bottom and add:

```bash
# ── Lock screen setup ─────────────────────────
exec-once = swayidle -w \
  timeout 1800 'swaylock -f --image /home/YOUR_USERNAME/Pictures/wallpapers/lockscreen.jpg' \
  timeout 2100 'hyprctl dispatch dpms off' \
  resume 'hyprctl dispatch dpms on' \
  before-sleep 'swaylock -f --image /home/YOUR_USERNAME/Pictures/wallpapers/lockscreen.jpg'

bind = SUPER, L, exec, swaylock -f --image /home/YOUR_USERNAME/Pictures/wallpapers/lockscreen.jpg
```

> Replace `YOUR_USERNAME` with your actual username. Check it with: `whoami`

Save: `Ctrl+O` → `Enter` → `Ctrl+X`

---

## Step 5 — Reload Hyprland

```bash
hyprctl reload
```

---

## Step 6 — Test everything

Test lock screen now:
```bash
swaylock -f
```

Test screen off:
```bash
hyprctl dispatch dpms off
# move mouse to turn back on
```

Test the keybind:
- Press **Super + L**

---

## Changing the idle timeout

Timeouts are in **seconds** in the hyprland.conf:

| Seconds | Minutes |
|---|---|
| 900 | 15 min |
| 1800 | 30 min |
| 2700 | 45 min |
| 3600 | 60 min |

Edit the values and run `hyprctl reload`.

---

## Troubleshooting

**Blur not working**
→ You need `swaylock-effects` not plain `swaylock`. Install with `yay -S swaylock-effects` and remove `blur-size`/`blur-passes` from config if using plain swaylock.

**Two swayidle processes running**
```bash
killall swayidle
hyprctl reload
```

**Super+L not working**
Check for conflicts:
```bash
grep -n "bind.*L" ~/.config/hypr/hyprland.conf
```

**Screen doesn't turn off**
Test manually:
```bash
hyprctl dispatch dpms off
```
If that works, swayidle timeout is just not reached yet.
