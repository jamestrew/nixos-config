#!/usr/bin/env bash
set -euo pipefail
binary="$(realpath "${1:?Usage: $0 /path/to/unwrapped/flameshot-cursor}")"
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
export PATH="$tmp:$PATH" CALLS="$tmp/calls"
export XDG_RUNTIME_DIR="$tmp"
export XDG_CACHE_HOME="$tmp/cache"
export QT_QPA_PLATFORM="offscreen:configfile=$tmp/screens.json"
export QT_QPA_OFFSCREEN_NO_GLX=1
export FONTCONFIG_FILE="$tmp/fonts.conf" LC_ALL=C.UTF-8
printf '<fontconfig></fontconfig>\n' > "$FONTCONFIG_FILE"

# Qt screens deliberately differ from Hyprland's IDs and spatial order.
# The left portrait output has negative coordinates and fractional scaling.
cat > "$tmp/screens.json" <<'JSON'
{"screens":[
  {"name":"DP-2","x":0,"y":1080,"width":3440,"height":1440},
  {"name":"HDMI-A-1","x":760,"y":0,"width":1920,"height":1080},
  {"name":"DP-1","x":-1080,"y":0,"width":1080,"height":1920,"dpr":1.5}
]}
JSON
cat > "$tmp/hyprctl" <<'SH'
#!/usr/bin/env bash
[[ "$*" == '-j cursorpos' ]] || exit 99
printf '%s\n' "$CURSOR"
exit "${HYPRCTL_STATUS:-0}"
SH
cat > "$tmp/flameshot" <<'SH'
#!/usr/bin/env bash
printf '%s\n' "$*" > "$CALLS"
exit "${FLAMESHOT_STATUS:-0}"
SH
for command in hyprctl flameshot; do
  sed -i "1c#!$(command -v bash)" "$tmp/$command"
  chmod +x "$tmp/$command"
done

check() {
  export CURSOR="$1"
  "$binary"
  if [[ $(cat "$CALLS") != "screen --number $2 --edit --clipboard" ]]; then
    echo "Wrong screen for $CURSOR: $(cat "$CALLS") (expected $2)" >&2
    exit 1
  fi
}
check '{"x":100,"y":1080}' 1
check '{"x":760,"y":1079}' 2
check '{"x":-1,"y":100}' 0
check '{"x":-1080,"y":1919}' 0

# Diagnostic mode must not launch Flameshot or touch the clipboard.
rm "$CALLS"
[[ $("$binary" --print-screen) == $'0\tDP-1' ]]
[[ ! -e "$CALLS" ]]

for CURSOR in '{"x":0,"y":0}' '{}' 'not json'; do
  export CURSOR
  if "$binary"; then echo 'Expected failure' >&2; exit 1; fi
  [[ ! -e "$CALLS" ]]
done
export CURSOR='{"x":100,"y":1080}' HYPRCTL_STATUS=1
if "$binary"; then echo 'Expected IPC failure' >&2; exit 1; fi
[[ ! -e "$CALLS" ]]
unset HYPRCTL_STATUS
export FLAMESHOT_STATUS=23
status=0
"$binary" || status=$?
[[ $status == 23 ]]
echo 'flameshot-cursor: PASS'
