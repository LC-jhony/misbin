# Utilidades comunes. Compatible con bash 3.2 (el de macOS).
die() { echo "error: $*" >&2; exit 1; }
get() { curl -fsSL --retry 3 --proto '=https' "$@"; }
gh_get() {   # ruta de la API de GitHub
  if [[ -n "${GITHUB_TOKEN:-}" ]]; then get -H "Authorization: Bearer $GITHUB_TOKEN" "https://api.github.com/repos/$1"
  else get "https://api.github.com/repos/$1"; fi
}
asset() {   # json, nombre -> URL y SHA
  URL="$(jq -r --arg n "$2" '.assets[]|select(.name==$n)|.browser_download_url' <<<"$1")"
  SHA="$(jq -r --arg n "$2" '.assets[]|select(.name==$n)|.digest//""|sub("^sha256:";"")' <<<"$1")"
}
from_github() {   # repo, archivo ({v} = versión sin "v")
  local json n
  json="$(gh_get "$1/releases/latest")"
  VER="$(jq -r .tag_name <<<"$json")"
  n="${2//\{v\}/${VER#v}}"
  asset "$json" "$n"
}
sha256() { if command -v sha256sum >/dev/null; then sha256sum; else shasum -a 256; fi <"$1" | awk '{print $1}'; }
md5() { if command -v md5sum >/dev/null; then md5sum <"$1" | awk '{print $1}'; else command md5 -q "$1"; fi; }
verify() {
  [[ $SHA == md5-interno ]] && return 0
  [[ "$(sha256 "$1")" == "$SHA" ]] || die "el checksum no coincide"
}
current() { local t; t="$(readlink "$ROOT/$1/current" 2>/dev/null || true)"; echo "${t##*/}"; }
link() {   # cambio atómico de un enlace (GNU: mv -T, BSD: mv -h)
  ln -sfn "$1" "$2.tmp"
  mv -Tf "$2.tmp" "$2" 2>/dev/null || mv -fh "$2.tmp" "$2"
}
unpack() {   # archivo destino
  local bin="${CMDS[0]}" x
  case $KIND in
    tar) tar -xzf "$1" -C "$2" --strip-components=1 ;;
    flat) tar -xzf "$1" -C "$2"
      if [[ $SHA == md5-interno ]]; then
        [[ "$(awk '{print $1}' "$2/$bin.md5.txt")" == "$(md5 "$2/$bin")" ]] || die "MD5 no coincide"
      fi ;;
    bin) install -m 755 "$1" "$2/$bin" ;;
    zip|xz)
      mkdir "$2.x"
      if [[ $KIND == zip ]]; then unzip -q "$1" -d "$2.x"; else tar -xJf "$1" -C "$2.x"; fi
      x="$(find "$2.x" -type f -name "$bin" -print -quit)"
      [[ -n $x ]] || die "no encuentro $bin en la descarga"
      install -m 755 "$x" "$2/$bin" ;;
  esac
  for x in "${CMDS[@]}"; do [[ -f "$2/$x" ]] || die "falta $x en la descarga"; done
}
expose() {
  local c
  for c in "${CMDS[@]}"; do
    if [[ -e "$BIN/${c##*/}" && ! -L "$BIN/${c##*/}" ]]; then
      echo "aviso: $BIN/${c##*/} ya existe y no es un enlace; no lo toco" >&2
    else link "$ROOT/$1/current/$c" "$BIN/${c##*/}"; fi
  done
}
