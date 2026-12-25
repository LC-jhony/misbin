# misbin - Multi-Installer Bin

![misbin](https://img.shields.io/badge/misbin-v2.0.0-brightgreen)
![Platform](https://img.shields.io/badge/platform-linux|macos|windows-lightgrey)
![GitHub](https://img.shields.io/github/license/LC-jhony/misbin)

## 📌 Descripción General

**misbin** (Multi-Installer Bin) es una herramienta de línea de comandos que **instala y actualiza programas desde su fuente oficial** en Linux y macOS. Funciona de manera similar a `brew` o `apt`, pero con un enfoque en gestionar múltiples programas desde una sola configuración.

El proyecto está diseñado para ser **consumido por una interfaz UI**, proporcionando una API de línea de comandos completa para gestionar software del sistema, desarrollo y servidores.

## 🚀 Características Principales

| Característica | Descripción |
|-------------|-------------|
| 📦 **Gestión de paquetes** | Instala, actualiza, remueve y verifica programas |
| 🔄 **Sistema de listas** | Categorías `DIRECT` (descarga) y `SYS` (gestor de paquetes) |
| 🛠️ **Rollback** | Vuelve a versiones anteriores de cualquier programa |
| 🔒 **Hold/Unhold** | Congela versiones para evitar actualizaciones automáticas |
| 🤖 **Actualización diaria** | Configura actualizaciones automáticas (`misbin auto`) |
| 📋 **Lista personalizada** | Guarda tus programas en `~/.config/misbin/programs` |
| 🐳 **Soporte multiplattaforma** | Linux, macOS y compatibilidad Windows |

## 📦 Paquetes Disponibles

### 📥 Categoría "Descarga Directa" ( `$DIRECT` )

Estos programas se descargan e instalan directamente desde sus fuentes oficiales:

| Programa | Comando | Descripción |
|---------|---------|-------------|
| **node** | `misbin add node` | Entorno de ejecución JavaScript |
| **go** | `misbin add go` | Lenguaje de programación Go |
| **rust** | `misbin add rust` | Lenguaje de programación Rust |
| **cloudflared** | `misbin add cloudflared` | CLI de Cloudflare Tunnel |
| **meilisearch** | `misbin add meilisearch` | Motor de búsqueda full-text |
| **typesense** | `misbin add typesense` | Motor de búsqueda similar a Elasticsearch |
| **rustfs** | `misbin add rustfs` | Sistema de archivos en Rust |
| **mongodb** | `misbin add mongodb` | Base de datos NoSQL |
| **laravel** | `misbin add laravel` | Instalador de Laravel |
| **wp** | `misbin add wp` | WordPress CLI (requiere PHP) |
| **nginx** | `misbin add nginx` | Servidor web para virtual hosts y SSL |
| **wp-cli** | `misbin add wp-cli` | **Nuevo** - WordPress CLI completo |
| **composer** | `misbin add composer` | **Nuevo** - Administrador dependencias PHP |
| **laravel-installer** | `misbin add laravel-installer` | **Nuevo** - Instalador oficial Laravel |

### 🛠️ Categoría "Gestor del Sistema" ( `$SYS` )

Estos programas son gestionados por los paquetes del sistema operativo (apt/yum en Linux, brew en macOS):

| Programa | Sistema Operativo | Descripción |
|---------|-----------------|-------------|
| **php** | Linux/macOS | Motor de scripts PHP |
| **postgres** | Linux/macOS | Base de datos PostgreSQL |
| **redis** | Linux/macOS | Almacenamiento en memoria |
| **mysql** | Linux/macOS | Base de datos MySQL |
| **nginx** | Linux/macOS | Servidor web (también en directa) |
| **wp-cli** | Linux/macOS | **Nuevo** - WordPress CLI |
| **composer** | Linux/macOS | **Nuevo** - Composer |
| **laravel-installer** | Linux/macOS | **Nuevo** - Laravel Installer |
| **valkey** | Linux | Variante de Redis |
| **mariadb** | Linux/macOS | Variante de MySQL |

### 🌐 Extensiones PHP

Estas extensiones se gestionan automáticamente con PHP:

```
php-apcu, php-igbinary, php-imagick, php-pcov,
php-redis, php-xdebug, php-mongodb, php-memcached, php-opentelemetry
```

## 🛠️ Comandos Principales

### Gestión de Programas

| Comando | Descripción | Ejemplo |
|---------|-------------|---------|
| `misbin add <programa>` | Añade e instala programas | `misbin add node php` |
| `misbin remove <programa>` | Quita programas y carpetas | `misbin remove node` |
| `misbin update` | Actualiza todos los programas instalados | `misbin update` |
| `misbin update <programa>` | Actualiza un programa específico | `misbin update nginx` |

### Verificación y Estado

| Comando | Descripción | Ejemplo |
|---------|-------------|---------|
| `misbin check` | Muestra qué hay nuevo disponible | `misbin check` |
| `misbin check <programa>` | Estado de un programa específico | `misbin check nginx` |
| `misbin list` | Lista programas disponibles e instalados | `misbin list` |

### Gestión de Versiones

| Comando | Descripción | Ejemplo |
|---------|-------------|---------|
| `misbin rollback <programa>` | Vuelve a la versión anterior | `misbin rollback php` |
| `misbin hold <programa>` | Congela la versión actual | `misbin hold composer` |
| `misbin unhold <programa>` | Permite actualizaciones | `misbin unhold node` |

### Configuración

| Comando | Descripción | Ejemplo |
|---------|-------------|---------|
| `misbin auto` | Activa actualización diaria | `misbin auto` |
| `misbin auto-off` | Desactiva actualización diaria | `misbin auto-off` |
| `misbin selected` | Muestra tu lista configurada | `misbin selected` |

## 🔧 Instalación

### Requisitos Previos

- **Linux**: Bash 3.2+, curl, jq, sha256sum (o shasum -a 256)
- **macOS**: Bash 3.2+, curl, jq, brew (opcional para algunos programas)
- **Windows**: Usar `windows/misbin.ps1` (PowerShell)

### Instalación Rápida

```bash
# Clonar o descargar el repositorio
git clone https://github.com/LC-jhony/misbin.git
cd misbin

# O usar el script directamente
curl -fsSL https://raw.githubusercontent.com/LC-jhony/misbin/main/bin/misbin > /usr/local/bin/misbin
chmod +x /usr/local/bin/misbin

# Verificar instalación
misbin --version
# O: misbin list
```

### Configuración Inicial

```bash
# Primera ejecución (creará configuración)
misbin

# O establecer manualmente
export MISBIN_HOME="$HOME/.local/share/misbin"
export MISBIN_BIN="$HOME/.local/bin"

# Añadir a tu PATH (opcional)
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

## 📂 Estructura del Proyecto

```
/home/jhony/Documentos/misbin/
├── bin/                  # Script principal misbin
├── lib/                  # Bibliotecas auxiliares (core.sh, sys.sh)
├── packages/             # Archivos de paquete (.sh)
│   ├── node.sh           # Resolución de versiones Node.js
│   ├── go.sh             # Resolución de versiones Go
│   ├── rust.sh           # Resolución de versiones Rust
│   ├── nginx.sh          # Nginx para virtual hosts/SSL
│   ├── wp-cli.sh         # **Nuevo** WordPress CLI
│   ├── composer.sh       # **Nuevo** Composer PHP
│   ├── laravel-installer.sh  # **Nuevo** Laravel Installer
│   └── ... (otros packages)
├── .github/              # Workflows de GitHub Actions
│   └── workflows/
│       └── check.yml     # Workflow de pruebas
├── packages/             # Programas instalados
└── .config/misbin/       # Configuración de usuario
    └── programs          # Tu lista personalizada
```

## 🐕 Flujo de Trabajo de GitHub

El proyecto incluye un workflow de verificación automática:

### `.github/workflows/check.yml`

Ejecutado en cada push y pull request:

```yaml
name: Check

on:
  push:
  pull_request:
  schedule:
    - cron: "17 4 * * 1"
  workflow_dispatch:

jobs:
  unix:
    runs-on: ${{ matrix.os }}
    strategy:
      fail-fast: false
      matrix:
        os: [ubuntu-24.04, macos-15]
    steps:
      - uses: actions/checkout@v7
      - run: bash -n bin/misbin lib/*.sh packages/*.sh install.sh
      - run: bash tests/run.sh
      - name: Comprobar las fuentes reales
        run: |
          failed=0
          for p in node go cloudflared meilisearch typesense rustfs mongodb laravel wp wp-cli composer laravel-installer nginx; do
            bash bin/misbin _check "$p" || failed=1
          done
          exit $failed
  windows:
    runs-on: windows-2025
    steps:
      - uses: actions/checkout@v7
      - name: Pruebas
        shell: powershell
        run: ./tests/run.ps1
      - name: Comprobar las fuentes reales
        shell: powershell
        run: |
          ./windows/misbin.ps1 add node go php cloudflared wp
          ./windows/misbin.ps1 check
```

### Workflow de Pruebas

El archivo `tests/run.sh` ejecuta pruebas automatizadas para verificar:
- Sintaxis de bash (`bash -n`)
- Funcionamiento de descarga de programas
- Integración con gestores de paquetes del sistema

## 🤝 Cómo Contribuir

1. **Fork** el repositorio
2. **Crea una rama** (`git checkout -b feature/nuevo-paquete`)
3. **Implementa tu cambio** (agrega archivo `.sh` en `packages/` y actualiza `bin/misbin`)
4. **Commit tus cambios** (`git commit -m 'add: nuevo paquete'`)
5. **Push a la rama** (`git push origin feature/nuevo-paquete`)
6. **Abre un Pull Request**

### Guidelines para Nuevos Paquetes

Cada paquete en `packages/` debe seguir esta estructura:

```bash
resolve_<nombre>() {
  # 1. Obtener/establecer versión
  VER="1.25.4"
  
  # 2. Construir URL de descarga
  URL="https://ejemplo.com/$VER/archivo.tar.gz"
  
  # 3. Obtener checksum (opcional)
  SHA="$(get "${URL}.sha256sum" 2>/dev/null | awk '{print $1}')"
  [[ -z $SHA ]] && SHA="md5-interno"
  
  # 4. Definir tipo y comandos
  KIND=tar; CMDS=(sbin/nginx)
}
```

## 📄 Licencia

Este proyecto está bajo la licencia **MIT**. Ver el archivo `LICENSE` para más detalles.

## 👨‍💻 Autor

**LC-jhony** - [GitHub](https://github.com/LC-jhony)

Proyecto creado para conectarse con interfaces UI personalizadas para gestión de software.

## 🙏 Agradecimientos

- Proyectos fuente oficiales (Node.js, Go, Rust, Nginx, WordPress, etc.)
- Comunidad de código abierto
- Usuarios y contribuyentes

---

**misbin** - "Instala y actualiza programas desde su fuente oficial (Linux y macOS)."