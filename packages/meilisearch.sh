resolve_meilisearch() {
  local f="meilisearch-linux-$ARCH"
  [[ $ARCH == arm64 ]] && f=meilisearch-linux-aarch64
  if [[ $OS == macos ]]; then [[ $ARCH == arm64 ]] || die "meilisearch: en macOS solo Apple Silicon"; f=meilisearch-macos-apple-silicon; fi
  from_github meilisearch/meilisearch "$f"
  KIND=bin; CMDS=(meilisearch)
}
