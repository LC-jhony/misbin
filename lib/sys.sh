# Programas y extensiones que instala el gestor del sistema: apt (Linux) o Homebrew (macOS).
PHP_EXTS="apcu igbinary imagick pcov redis xdebug mongodb memcached opentelemetry"
PG_EXTS="pgvector postgis pgrouting timescaledb"

as_root() {
  if ((EUID == 0)); then "$@"; return; fi
  [[ -t 0 ]] || sudo -n true 2>/dev/null || { echo "omitido: necesita sudo ($*)"; return 0; }
  sudo "$@"
}
apt_install() {
  command -v apt-get >/dev/null || die "hace falta apt (Debian/Ubuntu)"
  as_root apt-get update -qq
  as_root apt-get install -y "$@"
}
brew_install() {
  command -v brew >/dev/null || die "instala Homebrew: https://brew.sh"
  local f
  for f; do
    if brew list --formula "$f" >/dev/null 2>&1; then brew upgrade "$f"; else brew install "$f"; fi
  done
}
pecl_install() {
  command -v pecl >/dev/null || die "falta pecl (instala php, y en Linux php-pear y php-dev)"
  if pecl list 2>/dev/null | grep -qi "^$1 "; then pecl upgrade "$1"; else printf '\n' | pecl install "$1"; fi
  echo "php-$1: comprueba con 'php -m'; si no aparece, añade la extensión a tu php.ini"
}
php_ext() {   # extensión, versión de PHP (opcional)
  if [[ $OS == macos ]]; then
    case $1 in imagick) brew_install imagemagick pkg-config ;; memcached) brew_install libmemcached zlib pkg-config ;; esac
    pecl_install "$1"
  elif [[ $1 == opentelemetry ]]; then
    apt_install php-pear "php${2}-dev"; as_root "$SELF" _pecl "$1"
  else apt_install "php${2}-$1"; fi
}
sys_update() {   # nombre, línea
  local n="$1" l="$2" e
  case $n in
    php-exts) for e in $PHP_EXTS; do "$SELF" _one "php-$e${l:+@$l}" || echo "php-$e: falló" >&2; done ;;
    php-*) php_ext "${n#php-}" "$l" ;;
    php) if [[ $OS == macos ]]; then brew_install "php${l:+@$l}"; else apt_install "php${l}-cli" "php${l}-fpm"; fi ;;
    postgres) if [[ $OS == macos ]]; then brew_install "postgresql@${l:-18}"; else apt_install "postgresql${l:+-$l}"; fi ;;
    pgvector|postgis|pgrouting|timescaledb)
      if [[ $OS == macos ]]; then
        if [[ $n == timescaledb ]]; then brew tap timescale/tap; brew_install timescale/tap/timescaledb; else brew_install "$n"; fi
      else
        case $n in
          pgvector) apt_install "postgresql-${l:-18}-pgvector" ;;
          postgis) apt_install "postgresql-${l:-18}-postgis-3" ;;
          pgrouting) apt_install "postgresql-${l:-18}-pgrouting" ;;
          timescaledb) apt_install "timescaledb-2-postgresql-${l:-18}" ;;   # requiere el repositorio de Timescale
        esac
      fi ;;
    redis) if [[ $OS == macos ]]; then brew_install redis; else apt_install redis-server; fi ;;
    mysql) if [[ $OS == macos ]]; then brew_install "mysql${l:+@$l}"; else apt_install mysql-server; fi ;;
    mariadb) brew_install "mariadb${l:+@$l}" ;;
    valkey) brew_install valkey ;;
  esac
}
