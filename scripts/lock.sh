#!/bin/bash
# ─────────────────────────────────────────────
#  hypr-lockscreen — universal lock script
#  Works on Wayland (swaylock) and X11 (i3lock)
#  Usage: bash lock.sh [/path/to/image.jpg]
# ─────────────────────────────────────────────

IMAGE=${1:-""}

if [ "$XDG_SESSION_TYPE" = "wayland" ]; then
  # ── Wayland ───────────────────────────────
  if ! command -v swaylock &> /dev/null; then
    echo "Error: swaylock not installed. Run: sudo pacman -S swaylock"
    exit 1
  fi

  ARGS="-f"
  [ -n "$IMAGE" ] && [ -f "$IMAGE" ] && ARGS="$ARGS --image $IMAGE --scaling fill"

  swaylock $ARGS \
    --inside-color 00000099 \
    --ring-color ffffff33 \
    --key-hl-color ffffffcc \
    --text-color ffffffff \
    --line-color 00000000 \
    --separator-color 00000000 \
    --inside-wrong-color ff000066 \
    --ring-wrong-color ff0000aa \
    --indicator-radius 80 \
    --indicator-thickness 7 \
    --show-failed-attempts

else
  # ── X11 ───────────────────────────────────
  if ! command -v i3lock &> /dev/null; then
    echo "Error: i3lock not installed. Run: sudo apt install i3lock"
    exit 1
  fi

  if [ -n "$IMAGE" ] && [ -f "$IMAGE" ]; then
    RESOLUTION=$(xdpyinfo 2>/dev/null | grep dimensions | awk '{print $2}')
    if [ -n "$RESOLUTION" ] && command -v convert &> /dev/null; then
      convert "$IMAGE" -resize "${RESOLUTION}!" /tmp/lockscreen-scaled.png 2>/dev/null
      i3lock -n -i /tmp/lockscreen-scaled.png
    else
      i3lock -n -i "$IMAGE"
    fi
  else
    i3lock -n -c 000000
  fi
fi
