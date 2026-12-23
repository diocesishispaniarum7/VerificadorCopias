# Genera el instalador de Windows a partir de la carpeta desplegada en dist\.
#
# Uso en Windows 11:
#   powershell -ExecutionPolicy Bypass -File packaging\build-windows-installer.ps1
#
# Requiere NSIS (winget install -e --id NSIS.NSIS). La carpeta
# dist\VerificadorCopias-<versión>-win64 se genera con packaging\build-windows.sh
# (compilación cruzada desde Linux) o compilando el proyecto para Windows y
# copiando los DLL de Qt, plugins y qml con windeployqt.

[CmdletBinding()]
param(
    [string]$Version,
    [string]$SourceDir,
    [string]$Makensis
)

$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot

if (-not $Version) {
    $cmake = Get-Content -LiteralPath (Join-Path $Root "CMakeLists.txt") -Raw
    $match = [regex]::Match($cmake, 'project\([^\)]*\sVERSION\s+([0-9]+(?:\.[0-9]+){1,3})')
    if (-not $match.Success) { throw "No se pudo leer la versión de CMakeLists.txt." }
    $Version = $match.Groups[1].Value
}

if (-not $SourceDir) {
    $SourceDir = Join-Path $Root "dist\VerificadorCopias-$Version-win64"
}
if (-not (Test-Path -LiteralPath (Join-Path $SourceDir "VerificadorCopias.exe"))) {
    throw "No existe la carpeta desplegada: $SourceDir"
}

if (-not $Makensis) {
    $cmd = Get-Command "makensis.exe" -ErrorAction SilentlyContinue
    if ($cmd) { $Makensis = $cmd.Source }
    else {
        foreach ($candidate in @("$env:ProgramFiles\NSIS\makensis.exe", "${env:ProgramFiles(x86)}\NSIS\makensis.exe")) {
            if (Test-Path -LiteralPath $candidate) { $Makensis = $candidate; break }
        }
    }
}
if (-not $Makensis) {
    throw "No se encontró NSIS. Instálalo con: winget install -e --id NSIS.NSIS"
}

Write-Host "==> Generando instalador para la versión $Version" -ForegroundColor Cyan
& $Makensis "/DAPP_VERSION=$Version" "/DSOURCE_DIR=$SourceDir" (Join-Path $Root "installer\verificadorcopias.nsi")
if ($LASTEXITCODE -ne 0) { throw "NSIS falló al generar el instalador." }

$setup = Join-Path $Root "dist\VerificadorCopias-$Version-win64-setup.exe"
Get-Item -LiteralPath $setup | Format-List FullName, Length, LastWriteTime
