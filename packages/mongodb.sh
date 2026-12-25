resolve_mongodb() {   # se queda en la línea instalada, o mongodb@8.0
  local a=x86_64 t=ubuntu2404 l row
  [[ $ARCH == arm64 ]] && a=aarch64
  if [[ $OS == macos ]]; then t=macos; [[ $ARCH == arm64 ]] && a=arm64; fi
  l="${LINE:-$(cut -d. -f1,2 <<<"$(current mongodb)")}"
  row="$(get https://downloads.mongodb.org/full.json | jq -r --arg a "$a" --arg t "$t" --arg l "$l" '
    .versions[] | select(.production_release) | select($l=="" or (.version|startswith($l+"."))) | .version as $v
    | .downloads[] | select(.target==$t and .arch==$a and (.edition=="targeted" or .edition=="base"))
    | "\($v) \(.archive.url) \(.archive.sha256)"' | sort -V | tail -1)"
  read -r VER URL SHA <<<"$row"
  KIND=tar; CMDS=(bin/mongod)
}
