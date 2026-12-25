# misbin para Windows x64 (PowerShell 5.1 o 7). Uso: misbin add|remove|update|check|list|rollback|hold|unhold|auto|auto-off
[CmdletBinding()]
param([Parameter(Position = 0)][string]$Command, [Parameter(Position = 1, ValueFromRemainingArguments)][string[]]$Names)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$Base = if ($env:MISBIN_HOME) { $env:MISBIN_HOME } else { Join-Path $env:LOCALAPPDATA 'misbin' }
$Apps = Join-Path $Base 'apps'
$Bin = Join-Path $Base 'bin'
$AppDir = Split-Path $PSScriptRoot -Parent
$Direct = 'node', 'go', 'php', 'cloudflared', 'meilisearch', 'rustfs', 'laravel', 'mongodb', 'mariadb', 'wp'
$PhpExts = 'apcu', 'igbinary', 'imagick', 'pcov', 'redis', 'xdebug', 'mongodb', 'opentelemetry'
$Other = @('rust', 'postgres', 'mysql', 'pgvector', 'postgis', 'pgrouting', 'timescaledb', 'php-exts') + ($PhpExts | ForEach-Object { "php-$_" })
$Defaults = 'node', 'go', 'cloudflared', 'meilisearch'

function Get-Text($Url) {
    $h = @{ 'User-Agent' = 'misbin' }
    if ($env:GITHUB_TOKEN -and $Url -like 'https://api.github.com/*') { $h.Authorization = "Bearer $env:GITHUB_TOKEN" }
    $r = (Invoke-WebRequest -Uri $Url -Headers $h -UseBasicParsing).Content
    if ($r -is [byte[]]) { [Text.Encoding]::UTF8.GetString($r) } else { $r }
}
function Get-Json($Url) { Get-Text $Url | ConvertFrom-Json }
function Get-File($Url, $Path) { Invoke-WebRequest -Uri $Url -OutFile $Path -UseBasicParsing -UserAgent 'misbin' }
function Test-Hash($Path, $Sum, $Algorithm = 'SHA256') {
    if ((Get-FileHash $Path -Algorithm $Algorithm).Hash -ne $Sum) { throw 'el checksum no coincide' }
}

# --- Estado ---
function Read-List($File, $Default) { $p = Join-Path $Base $File; if (Test-Path $p) { @(Get-Content $p | Where-Object { $_ }) } else { @($Default) } }
function Write-List($File, $Items) { New-Item -ItemType Directory -Force $Base | Out-Null; Set-Content (Join-Path $Base $File) @($Items | Sort-Object -Unique) }
function Split-Spec($Spec) {
    $n, $l = $Spec -split '@', 2
    if ($Direct + $Other -notcontains $n) { throw "programa no disponible en Windows: $n" }
    if ($l -and $l -notmatch '^\d+(\.\d+)?$') { throw "línea no válida: $l" }
    @{ Name = $n; Line = [string]$l }
}
function Get-Active($Name) { $f = Join-Path $Apps "$Name\active.txt"; if (Test-Path $f) { (Get-Content $f -First 1) } else { '' } }

# --- De dónde sale cada programa ---
function New-Pkg($Ver, $Url, $Sum, $Kind, $Cmds, $Alg = 'SHA256') { @{ Ver = $Ver; Url = $Url; Sum = $Sum; Kind = $Kind; Cmds = @($Cmds); Alg = $Alg } }
function Get-GitHubPkg($Repo, $Pattern, $Kind, $Cmds) {
    $r = Get-Json "https://api.github.com/repos/$Repo/releases/latest"
    $name = $Pattern.Replace('{v}', $r.tag_name.TrimStart('v'))
    $a = $r.assets | Where-Object { $_.name -eq $name }
    if (-not $a) { throw "$Repo no tiene $name" }
    New-Pkg $r.tag_name $a.browser_download_url ($a.digest -replace '^sha256:') $Kind $Cmds
}
function Resolve-Pkg($Name, $Line) {
    switch ($Name) {
        'node' {
            $rel = @(Get-Json 'https://nodejs.org/dist/index.json') | ForEach-Object { $_ } |
                Where-Object { if ($Line) { $_.version.StartsWith("v$Line.") } else { $_.lts } } | Select-Object -First 1
            $v = $rel.version; $f = "node-$v-win-x64.zip"
            $sum = ((Get-Text "https://nodejs.org/dist/$v/SHASUMS256.txt") -split "`n" | Where-Object { $_.Trim().EndsWith(" $f") }) -replace '\s.*'
            New-Pkg $v "https://nodejs.org/dist/$v/$f" $sum 'zip' 'node.exe', 'npm.cmd', 'npx.cmd'
        }
        'go' {
            $rel = @(Get-Json 'https://go.dev/dl/?mode=json') | ForEach-Object { $_ } |
                Where-Object { -not $Line -or $_.version.StartsWith("go$Line.") } | Select-Object -First 1
            $f = $rel.files | Where-Object { $_.filename -eq "$($rel.version).windows-amd64.zip" }
            New-Pkg $rel.version "https://go.dev/dl/$($f.filename)" $f.sha256 'zip' 'bin\go.exe', 'bin\gofmt.exe'
        }
        'php' {
            $root = 'https://downloads.php.net/~windows/releases'
            $all = Get-Json "$root/releases.json"
            $minor = $Line
            if (-not $minor) { $minor = $all.PSObject.Properties.Name | Sort-Object { [version]$_ } | Select-Object -Last 1 }
            $rel = $all.$minor
            if (-not $rel) { throw "windows.php.net no publica PHP $minor" }
            $key = $rel.PSObject.Properties.Name | Where-Object { $_ -match '^ts-v[sc]\d+-x64$' } | Select-Object -First 1
            New-Pkg $rel.version "$root/$($rel.$key.zip.path)" $rel.$key.zip.sha256 'zip' 'php.exe'
        }
        'cloudflared' { Get-GitHubPkg 'cloudflare/cloudflared' 'cloudflared-windows-amd64.exe' 'bin' 'cloudflared.exe' }
        'meilisearch' { Get-GitHubPkg 'meilisearch/meilisearch' 'meilisearch-windows-amd64.exe' 'bin' 'meilisearch.exe' }
        'rustfs' { Get-GitHubPkg 'rustfs/rustfs' 'rustfs-windows-x86_64-v{v}.zip' 'zip' 'rustfs.exe' }
        'laravel' { Get-GitHubPkg 'laravel/cli-releases' 'laravel-cli-x86_64-pc-windows-msvc.zip' 'zip' 'laravel.exe' }
        'wp' { Get-GitHubPkg 'wp-cli/wp-cli' 'wp-cli-{v}.phar' 'bin' 'wp.phar' }
        'mongodb' {
            if (-not $Line) { $Line = ((Get-Active 'mongodb') -split '\.' | Select-Object -First 2) -join '.' }
            $best = (Get-Json 'https://downloads.mongodb.org/full.json').versions |
                Where-Object { $_.production_release -and (-not $Line -or $_.version.StartsWith("$Line.")) } |
                Sort-Object { [version]$_.version } -Descending | Select-Object -First 1
            $d = $best.downloads | Where-Object { $_.target -eq 'windows' -and $_.arch -eq 'x86_64' } | Select-Object -First 1
            New-Pkg $best.version $d.archive.url $d.archive.sha256 'zip' 'bin\mongod.exe'
        }
        'mariadb' {
            $api = 'https://downloads.mariadb.org/rest-api/mariadb'
            if (-not $Line) { $Line = ((Get-Active 'mariadb') -split '\.' | Select-Object -First 2) -join '.' }
            if (-not $Line) {
                $Line = (Get-Json "$api/").major_releases |
                    Where-Object { $_.release_status -eq 'Stable' -and $_.release_support_type -eq 'Long Term Support' } |
                    Sort-Object { [version]$_.release_id } | Select-Object -Last 1 -ExpandProperty release_id
            }
            $p = (Get-Json "$api/$Line/latest/").releases.PSObject.Properties | Select-Object -First 1
            $f = $p.Value.files | Where-Object { $_.file_name -eq "mariadb-$($p.Name)-winx64.zip" }
            New-Pkg $p.Name $f.file_download_url $f.checksum.sha256sum 'zip' 'bin\mariadbd.exe', 'bin\mariadb.exe'
        }
    }
}

# --- Instalación ---
function Set-Shim($Name, $Version, $Cmd) {
    New-Item -ItemType Directory -Force $Bin | Out-Null
    $target = Join-Path $Apps "$Name\$Version\$Cmd"
    $short = [IO.Path]::GetFileNameWithoutExtension(($Cmd -split '\\')[-1])
    $run = if ($Name -eq 'wp') { "php `"$target`" %*" } elseif ($Cmd -like '*.cmd') { "call `"$target`" %*" } else { "`"$target`" %*" }
    Set-Content (Join-Path $Bin "$short.cmd") "@echo off`r`n$run" -Encoding Default
}
function Set-Active($Name, $Version, $Cmds) {
    foreach ($c in $Cmds) { Set-Shim $Name $Version $c }
    Set-Content (Join-Path $Apps "$Name\active.txt") $Version
    Set-Content (Join-Path $Apps "$Name\cmds.txt") $Cmds
}
function Install-Pkg($Name, $Line) {
    $p = Resolve-Pkg $Name $Line
    if ($p.Ver -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$') { throw "versión no válida: $($p.Ver)" }
    if ($p.Url -notlike 'https://*' -or $p.Sum -notmatch '^[0-9a-fA-F]{64}$') { throw "$Name $($p.Ver): sin descarga o sin checksum, no instalo" }
    $old = Get-Active $Name
    if ($old -eq $p.Ver) { Write-Output "$Name $($p.Ver): al día"; return }
    if ($old -and $Name -eq 'meilisearch' -and $env:MISBIN_MAJOR -ne '1' -and
        (($old.TrimStart('v') -split '\.')[0..1] -join '.') -ne (($p.Ver.TrimStart('v') -split '\.')[0..1] -join '.')) {
        throw "meilisearch $($p.Ver) es un salto de versión: respalda y repite con MISBIN_MAJOR=1"
    }
    $dir = Join-Path $Apps $Name
    $dest = Join-Path $dir $p.Ver
    if (-not (Test-Path $dest)) {
        $tmp = Join-Path $dir ".tmp-$([guid]::NewGuid().ToString('N'))"
        New-Item -ItemType Directory -Force "$tmp\out" | Out-Null
        try {
            $file = Join-Path $tmp 'dl.zip'
            Get-File $p.Url $file
            Test-Hash $file $p.Sum $p.Alg
            $out = Join-Path $tmp 'out'
            if ($p.Kind -eq 'bin') { Copy-Item $file (Join-Path $out $p.Cmds[0]) }
            else {
                Expand-Archive $file $out
                # quita la carpeta superior si la descarga la trae
                $top = @(Get-ChildItem $out)
                if ($top.Count -eq 1 -and $top[0].PSIsContainer) { $out = $top[0].FullName }
            }
            foreach ($c in $p.Cmds) { if (-not (Test-Path (Join-Path $out $c))) { throw "falta $c en la descarga" } }
            Move-Item $out $dest
        } finally { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue }
    }
    if ($Name -eq 'php') { Initialize-PhpIni $dest }
    Set-Active $Name $p.Ver $p.Cmds
    if ($old) { Set-Content (Join-Path $dir 'previous.txt') $old }
    Get-ChildItem $dir -Directory | Where-Object { $_.Name -ne $p.Ver -and $_.Name -ne $old } | Remove-Item -Recurse -Force
    $was = if ($old) { $old } else { 'nada' }
    Write-Output "$Name`: $was -> $($p.Ver)"
}
function Initialize-PhpIni($Dir) {
    $ini = Join-Path $Dir 'php.ini'
    if (Test-Path $ini) { return }
    # conserva tu php.ini entre parches de la misma versión menor
    $old = Get-Active 'php'
    $prev = Join-Path $Apps "php\$old\php.ini"
    if ($old -and (Test-Path $prev) -and (($old -split '\.')[0..1] -join '.') -eq (((Split-Path $Dir -Leaf) -split '\.')[0..1] -join '.')) {
        (Get-Content $prev) | Where-Object { $_ -notmatch '^(zend_)?extension=(apcu|igbinary|imagick|pcov|redis|xdebug|mongodb|opentelemetry)$' } | Set-Content $ini
    } else {
        Copy-Item (Join-Path $Dir 'php.ini-development') $ini
        Add-Content $ini 'extension_dir="ext"'
    }
}

# --- Extensiones de PHP ---
function Install-PhpExt($Ext) {
    $php = Get-Active 'php'
    if (-not $php) { throw 'primero: misbin add php' }
    $dir = Join-Path $Apps "php\$php"
    $minor = ($php -split '\.')[0..1] -join '.'
    $ver = (Get-Content (Join-Path $AppDir 'versions.json') -Raw | ConvertFrom-Json).php_exts_windows.$Ext
    $marker = Join-Path $dir "ext\.misbin-$Ext"
    if ((Test-Path $marker) -and (Get-Content $marker -First 1) -eq $ver) { Write-Output "php-$Ext $ver`: al día"; return }
    $vs = if ([version]$minor -ge [version]'8.4') { 'vs17' } elseif ([version]$minor -ge [version]'8.0') { 'vs16' } else { 'vc15' }
    $tmp = Join-Path $Base "tmp-$Ext"
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force $tmp | Out-Null
    try {
        $zip = Join-Path $tmp 'e.zip'
        if ($Ext -eq 'xdebug') {
            Get-File "https://xdebug.org/files/php_xdebug-$ver-$minor-ts-$vs-x86_64.dll" (Join-Path $tmp 'php_xdebug.dll')
            Write-Warning 'xdebug: descarga sin checksum publicado'
        } elseif ($Ext -eq 'mongodb') {
            $r = Get-Json "https://api.github.com/repos/mongodb/mongo-php-driver/releases/tags/$ver"
            $a = $r.assets | Where-Object { $_.name -match "php_mongodb.*-$([regex]::Escape($minor))-ts-.*(x64|x86_64)\.zip$" } | Select-Object -First 1
            if (-not $a) { throw "no hay mongodb $ver para PHP $minor" }
            Get-File $a.browser_download_url $zip
            Test-Hash $zip ($a.digest -replace '^sha256:')
            Expand-Archive $zip $tmp
        } else {
            Get-File "https://downloads.php.net/~windows/pecl/releases/$Ext/$ver/php_$Ext-$ver-$minor-ts-$vs-x64.zip" $zip
            Write-Warning "$Ext`: descarga sin checksum publicado"
            Expand-Archive $zip $tmp
        }
        if (-not (Test-Path (Join-Path $tmp "php_$Ext.dll"))) { throw "no encuentro php_$Ext.dll" }
        Copy-Item (Join-Path $tmp "php_$Ext.dll") (Join-Path $dir 'ext') -Force
        Get-ChildItem $tmp -Filter *.dll | Where-Object { $_.Name -ne "php_$Ext.dll" } | Copy-Item -Destination $dir -Force
    } finally { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue }
    $ini = Join-Path $dir 'php.ini'
    $line = if ($Ext -eq 'xdebug') { 'zend_extension=xdebug' } else { "extension=$Ext" }
    if (-not (Select-String -Path $ini -SimpleMatch -Pattern $line | Where-Object { $_.Line -eq $line })) { Add-Content $ini $line }
    Set-Content $marker $ver
    Write-Output "php-$Ext $ver instalada en PHP $php"
}

# --- PostgreSQL, extensiones, winget y rustup ---
function Invoke-Winget($Id) {
    winget list --id $Id -e | Out-Null
    $action = if ($LASTEXITCODE -eq 0) { 'upgrade' } else { 'install' }
    winget $action --id $Id -e --accept-package-agreements --accept-source-agreements
}
function Get-PgDir($Major) {
    $d = Join-Path $env:ProgramFiles "PostgreSQL\$Major"
    if (-not (Test-Path (Join-Path $d 'bin\pg_config.exe'))) { throw "no está PostgreSQL $Major (misbin add postgres@$Major)" }
    $d
}
function Install-PgExt($Name, $Major) {
    $pg = Get-PgDir $Major
    $tmp = Join-Path $Base "tmp-$Name"
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force $tmp | Out-Null
    try {
        if ($Name -eq 'pgvector') {
            if (-not (Get-Command nmake -ErrorAction SilentlyContinue) -or -not (Get-Command git -ErrorAction SilentlyContinue)) {
                throw 'pgvector no publica binarios para Windows: abre "x64 Native Tools Command Prompt" (Visual Studio Build Tools, con git) como administrador y repite'
            }
            $tag = (Get-Json 'https://api.github.com/repos/pgvector/pgvector/tags') | ForEach-Object { $_ } |
                Where-Object { $_.name -match '^v\d+\.\d+\.\d+$' } | Sort-Object { [version]$_.name.Substring(1) } | Select-Object -Last 1 -ExpandProperty name
            git clone --depth 1 --branch $tag https://github.com/pgvector/pgvector.git "$tmp\src"
            $env:PGROOT = $pg
            Push-Location "$tmp\src"
            try {
                nmake /F Makefile.win; if ($LASTEXITCODE) { throw 'falló la compilación' }
                nmake /F Makefile.win install; if ($LASTEXITCODE) { throw 'falló la instalación (¿administrador?)' }
            } finally { Pop-Location }
        } elseif ($Name -eq 'timescaledb') {
            $p = Get-GitHubPkg 'timescale/timescaledb' "timescaledb-postgresql-$Major-windows-amd64.zip" 'zip' @()
            Get-File $p.Url "$tmp\t.zip"; Test-Hash "$tmp\t.zip" $p.Sum
            Expand-Archive "$tmp\t.zip" "$tmp\x"
            Get-ChildItem "$tmp\x" -Recurse -Filter *.dll | Copy-Item -Destination "$pg\lib" -Force
            Get-ChildItem "$tmp\x" -Recurse -Include *.control, *.sql | Copy-Item -Destination "$pg\share\extension" -Force
            Write-Output "añade shared_preload_libraries = 'timescaledb' a postgresql.conf y reinicia PostgreSQL"
        } else {
            # postgis y pgrouting vienen juntos en el paquete de OSGeo
            $url = "https://download.osgeo.org/postgis/windows/pg$Major/"
            $zipName = [regex]::Matches((Get-Text $url), "postgis-bundle-pg$Major-(\d+\.\d+\.\d+)x64\.zip(?=`")") |
                Sort-Object { [version]$_.Groups[1].Value } | Select-Object -Last 1 -ExpandProperty Value
            if (-not $zipName) { throw "OSGeo no tiene paquete para PostgreSQL $Major" }
            Get-File "$url$zipName" "$tmp\g.zip"
            Test-Hash "$tmp\g.zip" (((Get-Text "$url$zipName.md5").Trim() -split '\s+')[0]) 'MD5'
            Expand-Archive "$tmp\g.zip" "$tmp\x"
            $src = (Get-ChildItem "$tmp\x" -Directory | Select-Object -First 1).FullName
            foreach ($sub in 'bin', 'lib', 'share') {
                Get-ChildItem "$src\$sub" -Recurse -File | ForEach-Object {
                    $to = Join-Path $pg $_.FullName.Substring($src.Length + 1)
                    # no pisa archivos del servidor, solo los propios de estas extensiones
                    if ((Test-Path $to) -and $_.Name -notmatch 'postgis|rtpostgis|pgrouting|address_standardizer') { return }
                    New-Item -ItemType Directory -Force (Split-Path $to) | Out-Null
                    Copy-Item $_.FullName $to -Force
                }
            }
        }
        Write-Output "$Name instalado en PostgreSQL $Major (actívalo con CREATE EXTENSION)"
    } finally { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue }
}
function Update-Rust {
    $rustup = Join-Path $env:USERPROFILE '.cargo\bin\rustup.exe'
    if (Test-Path $rustup) { & $rustup update stable; return }
    $url = 'https://static.rust-lang.org/rustup/dist/x86_64-pc-windows-msvc/rustup-init.exe'
    $exe = Join-Path $env:TEMP 'rustup-init.exe'
    Get-File $url $exe
    Test-Hash $exe (((Get-Text "$url.sha256").Trim() -split '\s+')[0])
    & $exe -y
}

function Update-One($Spec) {
    $s = Split-Spec $Spec
    $n = $s.Name; $l = $s.Line
    if ((Read-List 'hold' @()) -contains $n) { Write-Output "$n`: retenido"; return }
    switch -Regex ($n) {
        '^rust$' { Update-Rust; break }
        '^postgres$' { $m = if ($l) { $l } else { '18' }; Invoke-Winget "PostgreSQL.PostgreSQL.$m"; break }
        '^mysql$' { Invoke-Winget 'Oracle.MySQL'; break }
        '^(pgvector|postgis|pgrouting|timescaledb)$' { $m = if ($l) { $l } else { '18' }; Install-PgExt $n $m; break }
        '^php-exts$' { foreach ($e in $PhpExts) { try { Install-PhpExt $e } catch { Write-Warning "php-$e`: $_" } }; break }
        '^php-' { Install-PhpExt $n.Substring(4); break }
        default { Install-Pkg $n $l }
    }
}

function Invoke-Main {
    $list = Read-List 'programs' $Defaults
    switch ($Command) {
        { $_ -in 'add', 'update' } {
            if ($Command -eq 'add') {
                if (-not $Names) { throw 'indica qué programas' }
                $new = foreach ($x in $Names) { (Split-Spec $x).Name }
                Write-List 'programs' (@($list | Where-Object { $new -notcontains ($_ -split '@')[0] }) + $Names)
                $todo = $Names
            } else { $todo = if ($Names) { $Names } else { $list } }
            $failed = 0
            foreach ($x in ($todo | Sort-Object)) { try { Update-One $x } catch { Write-Warning "$x`: $_"; $failed = 1 } }
            if ($failed) { exit 1 }
        }
        'remove' {
            foreach ($x in $Names) {
                $n = (Split-Spec $x).Name
                $list = @($list | Where-Object { ($_ -split '@')[0] -ne $n }); Write-List 'programs' $list
                $cmds = Join-Path $Apps "$n\cmds.txt"
                if (Test-Path $cmds) { Get-Content $cmds | ForEach-Object { Remove-Item (Join-Path $Bin ([IO.Path]::GetFileNameWithoutExtension(($_ -split '\\')[-1]) + '.cmd')) -ErrorAction SilentlyContinue } }
                Remove-Item -Recurse -Force (Join-Path $Apps $n) -ErrorAction SilentlyContinue
                Write-Output "$n`: quitado de misbin"
            }
        }
        'check' {
            foreach ($x in $list) {
                $s = Split-Spec $x
                if ($Direct -notcontains $s.Name) { Write-Output "$($s.Name): sin comprobación previa"; continue }
                try { $p = Resolve-Pkg $s.Name $s.Line; Write-Output "$($s.Name): instalada '$(Get-Active $s.Name)', última $($p.Ver)" } catch { Write-Warning "$x`: $_" }
            }
        }
        'list' {
            Write-Output "Disponibles: $(($Direct + $Other) -join ' ')"
            Write-Output "Tu lista: $($list -join ' ')"
            foreach ($n in $Direct) { if (Get-Active $n) { Write-Output "  $n $(Get-Active $n)" } }
        }
        'rollback' {
            $n = (Split-Spec $Names[0]).Name
            $prevFile = Join-Path $Apps "$n\previous.txt"
            if (-not (Test-Path $prevFile)) { throw 'no hay versión anterior' }
            $prev = Get-Content $prevFile -First 1; $now = Get-Active $n
            Set-Active $n $prev @(Get-Content (Join-Path $Apps "$n\cmds.txt"))
            Set-Content $prevFile $now
            Write-Output "$n -> $prev (usa hold para que no vuelva a subir)"
        }
        { $_ -in 'hold', 'unhold' } {
            $n = (Split-Spec $Names[0]).Name
            $h = @(Read-List 'hold' @() | Where-Object { $_ -ne $n })
            if ($Command -eq 'hold') { $h += $n }
            New-Item -ItemType Directory -Force $Base | Out-Null
            Set-Content (Join-Path $Base 'hold') $h
            Write-Output "$n`: $Command"
        }
        'auto' {
            $a = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$PSCommandPath`" update"
            $t = New-ScheduledTaskTrigger -Daily -At 12:00
            $set = New-ScheduledTaskSettingsSet -StartWhenAvailable
            Register-ScheduledTask -TaskName misbin -Action $a -Trigger $t -Settings $set -Force | Out-Null
            Write-Output 'actualización diaria activada'
        }
        'auto-off' { Unregister-ScheduledTask -TaskName misbin -Confirm:$false; Write-Output 'desactivada' }
        default { Write-Output 'uso: misbin add|remove|update|check|list|rollback|hold|unhold|auto|auto-off [programa[@línea]...]' }
    }
}
if ($MyInvocation.InvocationName -ne '.') { Invoke-Main }
