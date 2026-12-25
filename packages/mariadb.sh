resolve_mariadb() {   # solo Linux x64 (en macOS va por Homebrew)
  [[ $ARCH == amd64 ]] || die "mariadb: no hay tarball oficial para Linux arm64, usa apt"
  local api=https://downloads.mariadb.org/rest-api/mariadb l row
  l="${LINE:-$(cut -d. -f1,2 <<<"$(current mariadb)")}"
  [[ -n $l ]] || l="$(get "$api/" | jq -r '.major_releases[]
    | select(.release_status=="Stable" and .release_support_type=="Long Term Support") | .release_id' | sort -V | tail -1)"
  row="$(get "$api/$l/latest/" | jq -r '.releases | to_entries[0] | .key as $v | .value.files[]
    | select(.file_name=="mariadb-\($v)-linux-systemd-x86_64.tar.gz")
    | "\($v) \(.file_download_url) \(.checksum.sha256sum)"')"
  read -r VER URL SHA <<<"$row"
  KIND=tar; CMDS=(bin/mariadbd bin/mariadb bin/mariadb-dump)
}
