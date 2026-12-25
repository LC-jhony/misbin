# misbin

Instala y actualiza programas en Linux, macOS y Windows desde sus fuentes oficiales
o desde el gestor de paquetes del sistema. No empaqueta ni publica releases.

## Instalar

Linux y macOS (macOS 12.3 o posterior; `jq`, y Homebrew para lo marcado "brew"):

    bash install.sh
    misbin add node php wp
    misbin auto

Windows 10/11 x64, en PowerShell:

    powershell -ExecutionPolicy Bypass -File install.ps1
    misbin add node php php-redis wp
    misbin auto

## Comandos

`add`, `remove`, `update`, `check`, `list`, `rollback`, `hold`, `unhold`, `auto`, `auto-off`.
Para elegir línea: `node@22`, `postgres@17`, `pgvector@17`. Para PHP, `php@8.3`.

## De dónde sale cada programa

| Programa | Linux | macOS | Windows |
|---|---|---|---|
| node, go, cloudflared, meilisearch, rustfs, laravel, mongodb, wp | directo | directo (meilisearch: Apple Silicon) | directo |
| rust | rustup | rustup | rustup |
| php | apt | brew | directo (windows.php.net) |
| php-apcu, igbinary, imagick, pcov, redis, xdebug, mongodb, opentelemetry, php-exts | apt / pecl | pecl | DLL (versiones en `versions.json`) |
| php-memcached | apt | pecl | no disponible |
| postgres | apt | brew | winget |
| pgvector | apt | brew | se compila (Visual Studio Build Tools) |
| postgis, pgrouting | apt | brew | paquete de OSGeo |
| timescaledb | apt (repositorio de Timescale) | brew (tap de Timescale) | directo |
| mariadb | directo (x64) | brew | directo |
| mysql | apt | brew | winget |
| valkey | directo | brew | no disponible |
| redis | apt | brew | no disponible |
| typesense | directo | directo | no disponible |

FrankenPHP no está incluido.

## Notas

- **WP-CLI** necesita PHP. Se usa como `wp`, por ejemplo `wp core download --locale=es_ES`.
- En **Windows**, PHP necesita el Visual C++ Redistributable. Las extensiones de PostgreSQL
  piden una terminal de administrador y detener el servidor si un DLL está en uso.
- Tras actualizar PHP en Windows, `misbin update` repone las extensiones que estén en tu lista.
- Las DLL de PECL y Xdebug no publican checksum: se avisa al instalarlas.
- `GITHUB_TOKEN` evita el límite de 60 consultas por hora.
- `apt` y `winget` instalan la versión que ofrezcan sus repositorios. En la actualización diaria
  lo que pida contraseña se omite; usa `unattended-upgrades` para eso.
- Con `apt`, pedir una versión concreta de PHP puede requerir un repositorio adicional.

## Estructura

    bin/misbin           Linux y macOS
    lib/                 utilidades y gestor del sistema
    packages/            un archivo por programa de descarga directa
    windows/misbin.ps1   Windows
    versions.json        versiones de las extensiones PHP para Windows
    tests/               pruebas sin red
