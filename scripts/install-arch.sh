#!/bin/bash
# ─────────────────────────────────────────────
#  hypr-lockscreen — Arch Linux installer
#  For Hyprland users
# ─────────────────────────────────────────────

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo -e "${GREEN}🗡️  hypr-lockscreen installer — Arch + Hyprland${NC}"
echo "────────────────────────────────────────────────"
echo ""

# ── 1. Install packages ───────────────────────
echo -e "${YELLOW}[1/5] Installing swayidle and swaylock...${NC}"
sudo pacman -S --noconfirm swayidle swaylock

# Check if yay is available for swaylock-effects
if command -v yay &> /dev/null; then
  read -p "      Install swaylock-effects (blur support)? [Y/n] " choice
  choice=${choice:-Y}
  if [[ "$choice" =~ ^[Yy]$ ]]; then
    yay -S --noconfirm swaylock-effects
    echo -e "${GREEN}      ✓ swaylock-effects installed${NC}"
  fi
else
  echo -e "      yay not found — skipping swaylock-effects (no blur)"
  echo -e "      To install later: yay -S swaylock-effects"
fi

# ── 2. Ask for username and wallpaper path ────
echo ""
echo -e "${YELLOW}[2/5] Setting up your wallpaper path...${NC}"

USERNAME=$(whoami)
DEFAULT_WALL="/home/$USERNAME/Pictures/wallpapers/lockscreen.jpg"

read -p "      Wallpaper path [$DEFAULT_WALL]: " WALLPATH
WALLPATH=${WALLPATH:-$DEFAULT_WALL}

if [ ! -f "$WALLPATH" ]; then
  echo -e "${RED}      Warning: File not found at $WALLPATH${NC}"
  echo -e "      You can update the path later in:"
  echo -e "      ~/.config/swaylock/config"
  echo -e "      ~/.config/hypr/hyprland.conf"
fi

# ── 3. Ask for idle timeouts ──────────────────
echo ""
echo -e "${YELLOW}[3/5] Setting idle timeouts...${NC}"

read -p "      Lock screen after how many minutes? [30]: " LOCK_MIN
LOCK_MIN=${LOCK_MIN:-30}
LOCK_SEC=$((LOCK_MIN * 60))

read -p "      Turn monitor off after how many minutes? [35]: " OFF_MIN
OFF_MIN=${OFF_MIN:-35}
OFF_SEC=$((OFF_MIN * 60))

echo -e "${GREEN}      ✓ Lock: ${LOCK_MIN}min | Screen off: ${OFF_MIN}min${NC}"

# ── 4. Install swaylock config ────────────────
echo ""
echo -e "${YELLOW}[4/5] Installing swaylock config...${NC}"

mkdir -p ~/.config/swaylock

# Backup existing config
if [ -f ~/.config/swaylock/config ]; then
  cp ~/.config/swaylock/config ~/.config/swaylock/config.backup
  echo -e "      Existing config backed up to config.backup"
fi

sed "s|image=.*|image=$WALLPATH|g" \
  "$(dirname "$0")/../configs/swaylock/config" \
  > ~/.config/swaylock/config

echo -e "${GREEN}      ✓ swaylock config installed${NC}"

# ── 5. Add lines to hyprland.conf ────────────
echo ""
echo -e "${YELLOW}[5/5] Adding to hyprland.conf...${NC}"

HYPR_CONF="$HOME/.config/hypr/hyprland.conf"

if [ ! -f "$HYPR_CONF" ]; then
  echo -e "${RED}      hyprland.conf not found at $HYPR_CONF${NC}"
  echo -e "      Please add these lines manually:"
  echo ""
  echo "  exec-once = swayidle -w \\"
  echo "    timeout $LOCK_SEC 'swaylock -f --image $WALLPATH' \\"
  echo "    timeout $OFF_SEC 'hyprctl dispatch dpms off' \\"
  echo "    resume 'hyprctl dispatch dpms on' \\"
  echo "    before-sleep 'swaylock -f --image $WALLPATH'"
  echo ""
  echo "  bind = SUPER, L, exec, swaylock -f --image $WALLPATH"
  exit 0
fi

# Backup hyprland.conf
cp "$HYPR_CONF" "$HYPR_CONF.backup"
echo -e "      hyprland.conf backed up to hyprland.conf.backup"

# Append config lines
cat >> "$HYPR_CONF" << EOF

# ── hypr-lockscreen ───────────────────────────
exec-once = swayidle -w \\
  timeout $LOCK_SEC 'swaylock -f --image $WALLPATH' \\
  timeout $OFF_SEC 'hyprctl dispatch dpms off' \\
  resume 'hyprctl dispatch dpms on' \\
  before-sleep 'swaylock -f --image $WALLPATH'

bind = SUPER, L, exec, swaylock -f --image $WALLPATH
# ─────────────────────────────────────────────
EOF

echo -e "${GREEN}      ✓ Lines added to hyprland.conf${NC}"

# ── Done ──────────────────────────────────────
echo ""
echo -e "${GREEN}────────────────────────────────────────────────${NC}"
echo -e "${GREEN}✅  Done! Reload Hyprland to apply:${NC}"
echo -e ""
echo -e "    hyprctl reload"
echo -e ""
echo -e "    Then test with: ${YELLOW}Super + L${NC}"
echo -e "${GREEN}────────────────────────────────────────────────${NC}"
echo ""
