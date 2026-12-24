#!/bin/bash
# Compiles each mod in this folder into <mod>/r6/cache with REDmod. Does not touch the game install.
cd "$(dirname "$0")/src"
G="${GAME_DIR:-$HOME/.local/share/Steam/steamapps/common/Cyberpunk 2077}"
WINE=$(ls -d "$HOME"/.local/share/Steam/steamapps/common/Proton*/files/bin/wine64 | grep -v Exper | sort -V | tail -1)
export WINEPREFIX="$HOME/.cache/cp2077-validate-prefix/pfx" WINEDEBUG=-all
win(){ printf 'Z:%s' "${1//\//\\}"; }
for m in */; do
  m=${m%/}; [ -d "$m/r6/scripts" ] || continue; rm -rf "$m/r6/cache"
  echo "== $m"
  "$WINE" "$G/tools/redmod/bin/redMod.exe" validate-mod-scripts "-root=$(win "$G")" -compile "-directory=$(win "$PWD/$m")" 2>&1 \
    | grep -E '\.script|Failed -|succeeded|has failed' | cut -c35-260
  # Converts tweak YAML to the JSON the game reads.
  [ -d "$m/r6/tweaks" ] && "$WINE" "$G/tools/redmod/bin/redMod.exe" cloud-validation -target-platform=xboxseriesx -root "$(win "$G")" -directory "$(win "$PWD/$m")" 2>&1 | grep -E 'Error|cloud-validation has' | cut -c35-260
done
