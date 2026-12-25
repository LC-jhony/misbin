resolve_valkey() {   # solo Linux (en macOS va por Homebrew)
  local a=x86_64; [[ $ARCH == arm64 ]] && a=arm64
  VER="$(gh_get valkey-io/valkey/releases/latest | jq -r .tag_name)"
  URL="https://download.valkey.io/releases/valkey-$VER-noble-$a.tar.gz"
  SHA="$(get "$URL.sha256" | awk '{print $1}')"
  KIND=tar; CMDS=(bin/valkey-server bin/valkey-cli)
}
