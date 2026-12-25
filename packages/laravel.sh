resolve_laravel() {
  local a=x86_64 t; [[ $ARCH == arm64 ]] && a=aarch64
  if [[ $OS == macos ]]; then t="$a-apple-darwin"
  elif [[ $a == x86_64 ]]; then t=x86_64-unknown-linux-musl; else t=aarch64-unknown-linux-gnu; fi
  from_github laravel/cli-releases "laravel-cli-$t.tar.xz"
  KIND=xz; CMDS=(laravel)
}
