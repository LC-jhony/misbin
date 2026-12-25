#!/usr/bin/env bash
# Instala misbin para tu usuario (no necesita sudo).
set -euo pipefail
src="$(dirname "$(readlink -f "$0")")"
app="$HOME/.local/share/misbin-app"
missing=()
req="curl jq tar unzip"; [[ $(uname -s) == Linux ]] && req="$req xz sha256sum flock"
for c in $req; do command -v "$c" >/dev/null || missing+=("$c"); done
((${#missing[@]} == 0)) || { echo "faltan: ${missing[*]}" >&2; exit 1; }
mkdir -p "$app" "$HOME/.local/bin"
cp -r "$src/bin" "$src/lib" "$src/packages" "$app/"
chmod +x "$app/bin/misbin"
ln -sfn "$app/bin/misbin" "$HOME/.local/bin/misbin"
echo "listo: ejecuta 'misbin list' (~/.local/bin debe estar en tu PATH)"
