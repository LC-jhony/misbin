#!/usr/bin/env bash
# Pruebas sin red: un curl falso sirve versiones y archivos de ejemplo.
set -euo pipefail
repo="$(cd "$(dirname "$0")/.." && pwd)"
t="$(mktemp -d)"; trap 'rm -rf "$t"' EXIT
mkdir -p "$t/fake" "$t/src/go/bin"
for c in go gofmt; do printf '#!/bin/sh\n' >"$t/src/go/bin/$c"; chmod +x "$t/src/go/bin/$c"; done
tar -C "$t/src" -czf "$t/go.tgz" go
cat >"$t/fake/curl" <<'FAKE'
#!/usr/bin/env bash
out=; url="${@: -1}"; while (($#)); do [[ $1 == -o ]] && out=$2; shift; done
v="$(cat "$T/ver")"
if command -v sha256sum >/dev/null; then sum="$(sha256sum "$T/go.tgz")"; else sum="$(shasum -a 256 "$T/go.tgz")"; fi
sum="${sum%% *}"
[[ -f $T/bad ]] && sum="$(printf '0%.0s' {1..64})"
case "$url" in
  *mode=json*)   # el mismo sistema y arquitectura que pedirá misbin
    o=linux; [[ $(uname -s) == Darwin ]] && o=darwin
    a=amd64; case "$(uname -m)" in aarch64|arm64) a=arm64 ;; esac
    echo "[{\"version\":\"$v\",\"files\":[{\"filename\":\"$v.$o-$a.tar.gz\",\"sha256\":\"$sum\"}]}]" ;;
  *) cp "$T/go.tgz" "$out" ;;
esac
FAKE
chmod +x "$t/fake/curl"
export T="$t" PATH="$t/fake:$PATH" MISBIN_HOME="$t/home" MISBIN_BIN="$t/bin" XDG_CONFIG_HOME="$t/conf"
m() { bash "$repo/bin/misbin" "$@"; }
# bin/misbin se vuelve a llamar a sí mismo: necesita ser ejecutable
chmod +x "$repo/bin/misbin"
is() { [[ "$(readlink "$t/home/go/current")" == */"$1" ]] || { echo "FALLO: se esperaba $1" >&2; exit 1; }; echo "ok: $2"; }

echo go1 >"$t/ver"; m add go >/dev/null; is go1 instalar
echo go2 >"$t/ver"; m update go >/dev/null; is go2 actualizar
m rollback go >/dev/null; is go1 rollback
m hold go >/dev/null; m update go >/dev/null; is go1 retener
m unhold go >/dev/null; m update go >/dev/null; is go2 liberar
echo go3 >"$t/ver"; touch "$t/bad"
if m update go >/dev/null 2>&1; then echo "FALLO: aceptó un checksum malo" >&2; exit 1; fi
is go2 "rechazar checksum malo"
rm "$t/bad"; m remove go >/dev/null
[[ ! -e $t/home/go && ! -L $t/bin/go ]] || { echo "FALLO: remove" >&2; exit 1; }
echo "ok: quitar"

# Gestor del sistema: apt y brew falsos que solo anotan lo que se les pide
for c in apt-get brew pecl sudo; do
  printf '#!/usr/bin/env bash\necho "%s $*" >>"$T/calls"\n[[ %s == brew && $1 == list ]] && exit 1\n[[ %s == sudo && $1 != -n ]] && exec "$@"\nexit 0\n' $c $c $c >"$t/fake/$c"
  chmod +x "$t/fake/$c"
done
asked() { grep -q -- "$1" "$t/calls" || { echo "FALLO: no se pidió $1" >&2; exit 1; }; echo "ok: $2"; }
MISBIN_OS=linux m update pgvector@17 php-redis@8.3 </dev/null >/dev/null
asked "install -y postgresql-17-pgvector" "extensión de PostgreSQL (apt)"
asked "install -y php8.3-redis" "extensión de PHP (apt)"
MISBIN_OS=macos m update postgis php-xdebug postgres@17 >/dev/null
asked "brew install postgis" "extensión de PostgreSQL (brew)"
asked "pecl install xdebug" "extensión de PHP (pecl)"
asked "brew install postgresql@17" "PostgreSQL (brew)"