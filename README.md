# 🗡️ hypr-lockscreen

A clean, minimal screensaver + auto-lock setup for **Hyprland** (Arch Linux) and **Kali / Parrot OS** (i3, XFCE, or any WM).

Locks your screen after idle, turns off the monitor after longer idle, and lets you lock instantly with a keybind. Supports a custom wallpaper on the lock screen.

---

## 📸 Preview

> Lock screen shows your chosen wallpaper with a password prompt in the center.
> Works great with anime, game art, or any 4K wallpaper.

---

## 🖥️ Supported Systems

| OS | Desktop / WM | Status |
|---|---|---|
| Arch Linux | Hyprland | ✅ Full support |
| Arch Linux | Sway | ✅ Works |
| Kali Linux | XFCE / i3 | ✅ See Kali/Parrot guide |
| Parrot OS | XFCE / i3 | ✅ See Kali/Parrot guide |

---

## ⚡ Quick Install

### Arch Linux (Hyprland)

```bash
bash scripts/install-arch.sh
```

### Kali / Parrot OS

```bash
bash scripts/install-debian.sh
```

---

## 📁 Repo Structure

```
hypr-lockscreen/
├── configs/
│   ├── hyprland/
│   │   └── hyprland-lock.conf     # swayidle + keybind lines to add
│   └── swaylock/
│       └── config                 # swaylock appearance config
├── scripts/
│   ├── install-arch.sh            # auto installer for Arch + Hyprland
│   ├── install-debian.sh          # auto installer for Kali / Parrot
│   └── lock.sh                    # universal lock script
├── docs/
│   ├── arch-setup.md              # detailed Arch guide
│   └── kali-parrot-setup.md       # detailed Kali/Parrot guide
└── README.md
```

---

## 🔧 Manual Setup (Arch + Hyprland)

See full guide → [docs/arch-setup.md](docs/arch-setup.md)

## 🔧 Manual Setup (Kali / Parrot)

See full guide → [docs/kali-parrot-setup.md](docs/kali-parrot-setup.md)

---

## ⚙️ Default Behavior

| Event | Action |
|---|---|
| `Super + L` | Lock screen instantly |
| 30 min idle | Auto lock screen |
| 35 min idle | Monitor turns off |
| Any key / mouse | Monitor turns back on |
| Suspend / sleep | Lock before sleep |

All timeouts are easily changed in one place — see the guides.

---

## 🖼️ Using Your Own Wallpaper

Edit `configs/swaylock/config` and change the `image=` line:

```ini
image=/home/YOUR_USERNAME/Pictures/wallpapers/your-image.jpg
```

Or run the lock script with a custom image:

```bash
bash scripts/lock.sh /path/to/your/image.jpg
```

---

## 🤝 Contributing

PRs welcome! If you get it working on another distro or WM, open a PR with a guide in `docs/`.

---

## 📄 License

MIT — free to use, share, and modify.
