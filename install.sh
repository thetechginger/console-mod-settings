#!/bin/bash
# Installs compiled patches as <game>/r6/c77/<mod>/{about.json, r6/cache/final.redscripts[.h64]}.
# mod.io's guide omits this folder layout; it comes from github.com/wopss/RED4ext/issues/168.
# Usage: ./install.sh settings_menu settings_example
#        ./install.sh --check     after playing: did the game open the files?
#        ./install.sh --remove
cd "$(dirname "$0")/src"
G="${GAME_DIR:-$HOME/.local/share/Steam/steamapps/common/Cyberpunk 2077}"
C="$G/r6/c77"
T="$G/r6/cache/tweaks"   # where -LoadScriptMods reads tweak JSON from
remove() {
  rm -f "$C/final.redscripts" "$C/final.redscripts.h64"
  for m in settings_menu settings_example example_two; do
    rm -f "$T/$m.json" "$C/$m/about.json" "$C/$m/r6/cache/final.redscripts" "$C/$m/r6/cache/final.redscripts.h64"
    rm -f "$C/$m/r6/tweaks/$m/$m.json"
    rmdir "$C/$m/r6/tweaks/$m" "$C/$m/r6/tweaks" "$C/$m/r6/cache" "$C/$m/r6" "$C/$m" 2>/dev/null
  done
  rmdir "$T" 2>/dev/null
}
case "$1" in
  --remove) remove; echo "Removed." ;;
  --check)
    find "$C" "$T" -type f 2>/dev/null | while read -r f; do
      if [ "$(stat -c %X "$f")" -gt "$(stat -c %Y "$f")" ]; then echo "OPENED    ${f#$C/}"; else echo "not read  ${f#$C/}"; fi
    done ;;
  "") echo "Name a mod, or use --check or --remove."; exit 1 ;;
  *)
    for m in "$@"; do [ -f "$m/r6/cache/final.redscripts" ] || { echo "No build for $m"; exit 1; }; done
    remove
    for m in "$@"; do
      mkdir -p "$C/$m/r6/cache" && cp "$m/about.json" "$C/$m/" && cp "$m/r6/cache/final.redscripts" "$m/r6/cache/final.redscripts.h64" "$C/$m/r6/cache/" && { [ ! -f "$m/r6/tweaks/$m/$m.json" ] || { mkdir -p "$T" && cp "$m/r6/tweaks/$m/$m.json" "$T/"; }; } && echo "Installed $m"
    done ;;
esac
