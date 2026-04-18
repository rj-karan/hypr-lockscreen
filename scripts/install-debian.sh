#!/bin/bash
# ─────────────────────────────────────────────
#  hypr-lockscreen — Kali / Parrot OS installer
#  Works with i3, XFCE, or any X11/Wayland WM
# ─────────────────────────────────────────────

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo -e "${GREEN}🗡️  hypr-lockscreen installer — Kali / Parrot OS${NC}"
echo "────────────────────────────────────────────────"
echo ""

# ── Detect session type ───────────────────────
SESSION_TYPE=${XDG_SESSION_TYPE:-x11}
echo -e "    Detected session: ${YELLOW}$SESSION_TYPE${NC}"

# ── 1. Install packages ───────────────────────
echo ""
echo -e "${YELLOW}[1/5] Installing packages...${NC}"

sudo apt update -qq

if [ "$SESSION_TYPE" = "wayland" ]; then
  # Wayland: use swaylock + swayidle
  sudo apt install -y swayidle swaylock
  echo -e "${GREEN}      ✓ swayidle + swaylock installed (Wayland)${NC}"
else
  # X11: use i3lock + xautolock + xset
  sudo apt install -y i3lock xautolock imagemagick
  echo -e "${GREEN}      ✓ i3lock + xautolock installed (X11)${NC}"
fi

# ── 2. Ask for wallpaper path ─────────────────
echo ""
echo -e "${YELLOW}[2/5] Setting up your wallpaper path...${NC}"

USERNAME=$(whoami)
DEFAULT_WALL="/home/$USERNAME/Pictures/wallpapers/lockscreen.jpg"

read -p "      Wallpaper path [$DEFAULT_WALL]: " WALLPATH
WALLPATH=${WALLPATH:-$DEFAULT_WALL}

if [ ! -f "$WALLPATH" ]; then
  echo -e "${RED}      Warning: File not found at $WALLPATH${NC}"
  echo -e "      You can update the path later in ~/.config/hypr-lockscreen/lock.sh"
fi

# ── 3. Ask for idle timeout ───────────────────
echo ""
echo -e "${YELLOW}[3/5] Setting idle timeout...${NC}"

read -p "      Lock screen after how many minutes? [30]: " LOCK_MIN
LOCK_MIN=${LOCK_MIN:-30}
LOCK_SEC=$((LOCK_MIN * 60))

echo -e "${GREEN}      ✓ Will lock after ${LOCK_MIN} minutes${NC}"

# ── 4. Create lock script ─────────────────────
echo ""
echo -e "${YELLOW}[4/5] Creating lock script...${NC}"

mkdir -p ~/.config/hypr-lockscreen

if [ "$SESSION_TYPE" = "wayland" ]; then
cat > ~/.config/hypr-lockscreen/lock.sh << EOF
#!/bin/bash
# Lock screen — Wayland (swaylock)
IMAGE=\${1:-$WALLPATH}
swaylock -f --image "\$IMAGE" \\
  --scaling fill \\
  --inside-color 00000099 \\
  --ring-color ffffff33 \\
  --key-hl-color ffffffcc \\
  --text-color ffffffff \\
  --line-color 00000000 \\
  --show-failed-attempts
EOF
else
cat > ~/.config/hypr-lockscreen/lock.sh << EOF
#!/bin/bash
# Lock screen — X11 (i3lock)
IMAGE=\${1:-$WALLPATH}
# Resize image to screen resolution for i3lock
RESOLUTION=\$(xdpyinfo | grep dimensions | awk '{print \$2}')
convert "\$IMAGE" -resize "\$RESOLUTION!" /tmp/lockscreen-scaled.png 2>/dev/null || cp "\$IMAGE" /tmp/lockscreen-scaled.png
i3lock -n -i /tmp/lockscreen-scaled.png
EOF
fi

chmod +x ~/.config/hypr-lockscreen/lock.sh
echo -e "${GREEN}      ✓ Lock script created at ~/.config/hypr-lockscreen/lock.sh${NC}"

# ── 5. Setup autostart ────────────────────────
echo ""
echo -e "${YELLOW}[5/5] Setting up auto-lock on idle...${NC}"

LOCK_CMD="$HOME/.config/hypr-lockscreen/lock.sh"

if [ "$SESSION_TYPE" = "wayland" ]; then
  # Add swayidle to shell profile (works for most Wayland compositors)
  AUTOSTART_LINE="swayidle -w timeout $LOCK_SEC '$LOCK_CMD' before-sleep '$LOCK_CMD' &"
  
  if ! grep -q "swayidle" ~/.profile 2>/dev/null; then
    echo "$AUTOSTART_LINE" >> ~/.profile
    echo -e "${GREEN}      ✓ Added swayidle to ~/.profile${NC}"
  else
    echo -e "      swayidle already in ~/.profile — skipping"
  fi

else
  # X11: add xautolock to autostart
  AUTOSTART_LINE="xautolock -time $LOCK_MIN -locker '$LOCK_CMD' &"

  # Try common autostart locations
  if [ -f ~/.config/i3/config ]; then
    if ! grep -q "xautolock" ~/.config/i3/config; then
      echo "exec --no-startup-id $AUTOSTART_LINE" >> ~/.config/i3/config
      echo -e "${GREEN}      ✓ Added to i3 config${NC}"
    fi
  elif [ -d ~/.config/autostart ]; then
    cat > ~/.config/autostart/hypr-lockscreen.desktop << EOF2
[Desktop Entry]
Type=Application
Name=hypr-lockscreen
Exec=$AUTOSTART_LINE
Hidden=false
X-GNOME-Autostart-enabled=true
EOF2
    echo -e "${GREEN}      ✓ Added to ~/.config/autostart${NC}"
  else
    echo -e "      Add this to your WM autostart manually:"
    echo -e "      ${YELLOW}$AUTOSTART_LINE${NC}"
  fi

  # Add keyboard shortcut hint
  echo ""
  echo -e "      For manual lock in i3, add to ~/.config/i3/config:"
  echo -e "      ${YELLOW}bindsym \$mod+l exec $LOCK_CMD${NC}"
fi

# ── Done ──────────────────────────────────────
echo ""
echo -e "${GREEN}────────────────────────────────────────────────${NC}"
echo -e "${GREEN}✅  Done!${NC}"
echo ""
if [ "$SESSION_TYPE" = "wayland" ]; then
  echo -e "    Log out and back in to activate auto-lock."
  echo -e "    Manual lock anytime: ${YELLOW}bash ~/.config/hypr-lockscreen/lock.sh${NC}"
else
  echo -e "    Restart your WM or log out to activate auto-lock."
  echo -e "    Manual lock anytime: ${YELLOW}bash ~/.config/hypr-lockscreen/lock.sh${NC}"
  echo -e "    Or bind ${YELLOW}Super+L${NC} in your WM config."
fi
echo -e "${GREEN}────────────────────────────────────────────────${NC}"
echo ""
