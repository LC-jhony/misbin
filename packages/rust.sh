rust_update() {   # con rustup, el instalador oficial
  local rustup="${CARGO_HOME:-$HOME/.cargo}/bin/rustup" t a=x86_64 tmp url
  if [[ -x $rustup ]]; then "$rustup" update stable; return; fi
  [[ $ARCH == arm64 ]] && a=aarch64
  t="$a-unknown-linux-gnu"; [[ $OS == macos ]] && t="$a-apple-darwin"
  url="https://static.rust-lang.org/rustup/dist/$t/rustup-init"
  tmp="$(mktemp -d)"
  get -o "$tmp/rustup-init" "$url"
  SHA="$(get "$url.sha256" | awk '{print $1}')"; verify "$tmp/rustup-init"
  chmod +x "$tmp/rustup-init"; "$tmp/rustup-init" -y --no-modify-path
  rm -rf "$tmp"
}
