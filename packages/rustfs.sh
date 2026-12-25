resolve_rustfs() {
  local a=x86_64 t; [[ $ARCH == arm64 ]] && a=aarch64
  if [[ $OS == macos ]]; then t="macos-$a"; else t="linux-$a-gnu"; fi
  from_github rustfs/rustfs "rustfs-$t-v{v}.zip"
  KIND=zip; CMDS=(rustfs)
}
