#!/usr/bin/env bash
# Takes the README screenshots in a headless Xvfb display.
set -euo pipefail
cd "$(dirname "$0")/.."
D=:77
OUT=screenshots
Xvfb $D -noreset -screen 0 2000x900x24 >/dev/null 2>&1 &
XVFB=$!
trap 'kill $XVFB 2>/dev/null; rm -f "${MENU:-}"' EXIT
sleep 1
export DISPLAY=$D
xrdb -load ~/.Xresources
MENU=$(mktemp)
cat > "$MENU" <<'EOF'
#!/bin/sh
exec dmenu -l 12 -fn "Fira Code:size=16" -nb black -nf "#faf7f7" -sb black -sf "#F689FF" "$@"
EOF
chmod +x "$MENU"
xterm -geometry 96x18+0+0 \
    -xrm "XTerm*printerCommand: env XTERM_LINK_HINT_MENU=$MENU $PWD/xterm-link-hint" \
    -e bash -c "cat screenshots/demo.txt; exec sleep 60" &
sleep 2
W=$(xdotool search --class xterm | head -1)
xdotool windowfocus --sync "$W"
eval "$(xdotool getwindowgeometry --shell "$W")"
shot() { import -window root -crop "${WIDTH}x${HEIGHT}+0+0" +repage "$OUT/$1.png"; }
xdotool key ctrl+shift+l
sleep 1.5
shot menu
xdotool type --delay 100 d
sleep 0.5
shot menu-filtered
xdotool key Escape
