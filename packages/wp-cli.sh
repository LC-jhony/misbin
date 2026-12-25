# WordPress CLI - Interfaz de línea de comandos para WordPress
# Sintaxis: misbin add wp-cli[@versión] | wp-cli
resolve_wp_cli() {
  local name="$1"
  
  # Manejo de versión opcional (@versión o none)
  local VER
  if [[ $name == *@* ]]; then
    VER="${name#*@}"
    name="${name%@*}"
  else
    # Versión por defecto: última estable
    VER="$(get https://api.wordpress.org/cli/version/ 2>/dev/null | tr -d 'v')"
    : "${VER:=6.8}"
  fi

  local os=linux; [[ $OS == macos ]] && os=darwin
  local arch=amd64; [[ $(uname -m) == aarch64 || $(uname -m) == arm64 ]] && arch=arm64

  # Descargar la versión específica o última
  local url="https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli-${VER}.phar"
  local sha_url="https://api.github.com/repos/wp-cli/wp-cli/contents/phar/wp-cli-${VER}.phar?ref=gh-pages"

  if command -v jq >/dev/null 2>&1; then
    local sha
    if [[ -n $VER ]]; then
      sha="$(get "$sha_url" 2>/dev/null | jq -r .sha_url // "")"
    else
      # Obtener última versión y su sha
      local latest
      latest="$(get "https://api.wordpress.org/cli/version/ 2>/dev/null")"
      VER="$(echo "$latest" | tr -d 'v')"
      sha="$(get "$sha_url" 2>/dev/null | jq -r .sha_url // "")"
    fi
    
    if [[ -n $sha ]]; then
      URL="$(echo "$sha" | cut -d'\"' -f2)"
    fi
  fi

  URL="${URL:-https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli-${VER}.phar}"
  SHA="md5-interno"
  KIND=bin; CMDS=(wp)
}
