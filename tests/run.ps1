# Pruebas sin red de misbin.ps1: se sustituyen las descargas por archivos de ejemplo.
$ErrorActionPreference = 'Stop'
$t = Join-Path ([IO.Path]::GetTempPath()) "misbin-$([guid]::NewGuid().ToString('N'))"
$env:MISBIN_HOME = Join-Path $t 'home'
New-Item -ItemType Directory -Force "$t/go/go/bin", "$t/php", "$t/ext" | Out-Null
'x' | Set-Content "$t/go/go/bin/go.exe"; 'x' | Set-Content "$t/go/go/bin/gofmt.exe"
'x' | Set-Content "$t/php/php.exe"; New-Item -ItemType Directory "$t/php/ext" | Out-Null; 'k' | Set-Content "$t/php/ext/keep"
'; ini' | Set-Content "$t/php/php.ini-development"
'x' | Set-Content "$t/ext/php_redis.dll"
Compress-Archive "$t/go/go" "$t/go.zip"; Compress-Archive "$t/php/*" "$t/php.zip"; Compress-Archive "$t/ext/*" "$t/ext.zip"
. (Join-Path $PSScriptRoot '../windows/misbin.ps1')

$script:ver = 'go1'; $script:bad = $false
function Get-Text($Url) {
    if ($Url -like '*go.dev*') {
        $sum = if ($script:bad) { '0' * 64 } else { (Get-FileHash "$t/go.zip").Hash }
        return "[{`"version`":`"$($script:ver)`",`"files`":[{`"filename`":`"$($script:ver).windows-amd64.zip`",`"sha256`":`"$sum`"}]}]"
    }
    if ($Url -like '*releases.json') { return "{`"8.4`":{`"version`":`"8.4.1`",`"ts-vs17-x64`":{`"zip`":{`"path`":`"p.zip`",`"sha256`":`"$((Get-FileHash "$t/php.zip").Hash)`"}}}}" }
    throw "URL inesperada: $Url"
}
function Get-File($Url, $Path) {
    $src = if ($Url -like '*go.dev*') { 'go.zip' } elseif ($Url -like '*pecl*') { 'ext.zip' } else { 'php.zip' }
    Copy-Item "$t/$src" $Path
}
function Assert($Condition, $Text) { if (-not $Condition) { throw "FALLO: $Text" }; Write-Host "ok: $Text" }

try {
    Update-One 'go' | Out-Null; Assert ((Get-Active 'go') -eq 'go1') 'instalar'
    $script:ver = 'go2'; Update-One 'go' | Out-Null; Assert ((Get-Active 'go') -eq 'go2') 'actualizar'
    $script:ver = 'go3'; $script:bad = $true
    $failed = $false; try { Update-One 'go' | Out-Null } catch { $failed = $true }
    Assert ($failed -and (Get-Active 'go') -eq 'go2') 'rechazar checksum malo'
    $Command = 'rollback'; $Names = @('go'); Invoke-Main | Out-Null; Assert ((Get-Active 'go') -eq 'go1') 'rollback'
    Update-One 'php' | Out-Null; Update-One 'php-redis' 3>$null | Out-Null
    $ini = Get-Content (Join-Path $Apps 'php/8.4.1/php.ini')
    Assert ($ini -contains 'extension=redis') 'PHP y su extensión'
    Assert (Test-Path (Join-Path $Apps 'php/8.4.1/ext/php_redis.dll')) 'DLL en ext'
} finally { Remove-Item -Recurse -Force $t }
