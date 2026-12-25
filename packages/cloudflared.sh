resolve_cloudflared() {
  if [[ $OS == macos ]]; then from_github cloudflare/cloudflared "cloudflared-darwin-$ARCH.tgz"; KIND=flat
  else from_github cloudflare/cloudflared "cloudflared-linux-$ARCH"; KIND=bin; fi
  CMDS=(cloudflared)
}
