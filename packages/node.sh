resolve_node() {   # node (última LTS) o node@22
  local os=linux; [[ $OS == macos ]] && os=darwin
  VER="$(get https://nodejs.org/dist/index.json | jq -r --arg l "$LINE" '[.[]|select(if $l=="" then .lts!=false else (.version|startswith("v"+$l+".")) end)][0].version')"
  local f="node-$VER-$os-$NARCH.tar.gz"
  URL="https://nodejs.org/dist/$VER/$f"
  SHA="$(get "https://nodejs.org/dist/$VER/SHASUMS256.txt" | awk -v f="$f" '$2==f{print $1}')"
  KIND=tar; CMDS=(bin/node bin/npm bin/npx)
}
