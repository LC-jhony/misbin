resolve_go() {
  local json os=linux f
  [[ $OS == macos ]] && os=darwin
  json="$(get 'https://go.dev/dl/?mode=json')"
  VER="$(jq -r --arg l "$LINE" '[.[]|select($l=="" or (.version|startswith("go"+$l+".")))][0].version' <<<"$json")"
  f="$VER.$os-$ARCH.tar.gz"
  URL="https://go.dev/dl/$f"
  SHA="$(jq -r --arg f "$f" '.[].files[]|select(.filename==$f)|.sha256' <<<"$json")"
  KIND=tar; CMDS=(bin/go bin/gofmt)
}
