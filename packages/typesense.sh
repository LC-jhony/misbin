resolve_typesense() {   # sin SHA-256 publicado: se comprueba el MD5 que trae el archivo
  local os=linux; [[ $OS == macos ]] && os=darwin
  VER="$(gh_get typesense/typesense/releases/latest | jq -r .tag_name)"; VER="${VER#v}"
  URL="https://dl.typesense.org/releases/$VER/typesense-server-$VER-$os-$ARCH.tar.gz"
  SHA=md5-interno; KIND=flat; CMDS=(typesense-server)
}
