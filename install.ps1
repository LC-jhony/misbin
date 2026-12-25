# Instala misbin para tu usuario en Windows.
$ErrorActionPreference = 'Stop'
$app = Join-Path $env:LOCALAPPDATA 'misbin\app'
$bin = Join-Path $env:LOCALAPPDATA 'misbin\bin'
New-Item -ItemType Directory -Force $app, $bin | Out-Null
Copy-Item "$PSScriptRoot\windows" $app -Recurse -Force
Copy-Item "$PSScriptRoot\versions.json" $app -Force
Set-Content (Join-Path $bin 'misbin.cmd') "@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"$app\windows\misbin.ps1`" %*" -Encoding Default
$path = [Environment]::GetEnvironmentVariable('Path', 'User')
if (($path -split ';') -notcontains $bin) { [Environment]::SetEnvironmentVariable('Path', "$bin;$path", 'User') }
Write-Output 'listo: abre una terminal nueva y ejecuta: misbin list'
