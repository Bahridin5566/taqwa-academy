param(
    [ValidateSet('release', 'debug')]
    [string]$Variant = 'release'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$adb = Join-Path $env:LOCALAPPDATA 'Android\sdk\platform-tools\adb.exe'

if (-not (Test-Path $adb)) {
    throw "adb not found. Install Android SDK platform-tools."
}

$apk = if ($Variant -eq 'debug') {
    Join-Path $root 'release\test\taqwa-academy-100.5.0-debug.apk'
} else {
    Join-Path $root 'release\test\taqwa-academy-100.5.0-arm64-release.apk'
}

if (-not (Test-Path $apk)) {
    throw "APK not found: $apk`nRun: flutter build apk --release --target-platform android-arm64"
}

Write-Host "Checking devices..."
$devices = (& $adb devices) | Select-String 'device$'
if (-not $devices) {
    throw "No device connected. Enable USB debugging and connect phone."
}

Write-Host "Device: $devices"

$installed = & $adb shell pm path com.taqwaacademy.app 2>&1
if ($installed -match 'package:') {
    Write-Host "Removing existing com.taqwaacademy.app (avoids signature/version conflicts)..."
    & $adb uninstall com.taqwaacademy.app
}

Write-Host "Installing $apk ..."
& $adb install -r $apk
if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "Install failed. Common fix: uninstall Play Store version manually, then retry."
    Write-Host "See release\test\INSTALL_DEVICE.md"
    exit 1
}

Write-Host "OK. Launching app..."
& $adb shell monkey -p com.taqwaacademy.app -c android.intent.category.LAUNCHER 1 | Out-Null
Write-Host "Done."
