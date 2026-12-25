# Laravel Installer - Instalador oficial de Laravel
# Sintaxis: misbin add laravel-installer[@versión] | laravel-installer
resolve_laravel_installer() {
  local name="$1"
  
  # Manejo de versión opcional
  local VER
  if [[ $name == *@* ]]; then
    VER="${name#*@}"
    name="${name%@*}"
  else
    # Versión por defecto: latest
    VER="4.0"
  fi

  local os=linux; [[ $OS == macos ]] && os=darwin
  local arch=amd64; [[ $(uname -m) == aarch64 || $(uname -m) == arm64 ]] && arch=arm64

  # Laravel Installer se distribuye como phar en Packagist
  # O se puede instalar via: composer global require laravel/installer
  # O el script oficial: curl -sS https://laravel.com/installer | sh
  
  # Método 1: Descargar installer.phar directamente
  local url="https://raw.githubusercontent.com/laravel/laravel/master/vendor/laravel/installer/laravel.phar"
  
  # Método 2: Desde Packagist API
  local packagist_api="https://packagist.org/packages/laravel/installer.json"
  local latest_version
  latest_version="$(curl -s "$packagist_api" 2>/dev/null | jq -r '.packages."laravel/installer".release.version // empty')"
  
  if [[ -n $latest_version ]]; then
    VER="$latest_version"
    url="https://download.packagist1.laravel.com/laravel/installer/$VER/laravel.phar"
  fi
  
  URL="${url}"
  SHA="md5-interno"
  KIND=bin; CMDS=(laravel)
}
