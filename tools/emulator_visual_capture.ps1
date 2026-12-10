param(
    [ValidateSet('ru', 'en')]
    [string]$Locale = 'ru',
    [ValidateSet('light', 'dark')]
    [string]$Theme = 'light',
    [ValidateSet('gesture', '3button')]
    [string]$Navigation = 'gesture',
    [string]$DeviceSerial = '',
    [string]$OutDir = 'release/visual-qa/100.5'
)

$ErrorActionPreference = 'Stop'
$adb = Join-Path $env:LOCALAPPDATA 'Android\sdk\platform-tools\adb.exe'
if (-not (Test-Path $adb)) { throw "adb not found at $adb" }

if ($DeviceSerial) { $adbArgs = @('-s', $DeviceSerial) } else { $adbArgs = @() }

function Invoke-Adb {
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Args)
    & $adb @adbArgs @Args
}

$devices = (& $adb devices) | Select-String 'device$'
if (-not $devices) { throw 'No booted Android device/emulator. Start AVD first.' }

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$model = (Invoke-Adb shell getprop ro.product.model).Trim()
$api = (Invoke-Adb shell getprop ro.build.version.sdk).Trim()
$size = (Invoke-Adb shell wm size).Trim().Split(':')[-1].Trim().Replace('x', 'x')

Write-Host "Device: $model API $api $size"

if ($Navigation -eq '3button') {
    Invoke-Adb shell cmd overlay enable com.android.internal.systemui.navbar.threebutton | Out-Null
} else {
    Invoke-Adb shell cmd overlay enable com.android.internal.systemui.navbar.gestural | Out-Null
}

if ($Theme -eq 'dark') {
    Invoke-Adb shell uimode night yes | Out-Null
} else {
    Invoke-Adb shell uimode night no | Out-Null
}

$prefix = "android_api${api}_pixel7_${Locale}_${Theme}_${Navigation}"

function Save-Shot {
    param([string]$Name)
    $path = Join-Path $OutDir "${prefix}_${Name}.png"
    Invoke-Adb exec-out screencap -p | Set-Content -Path $path -Encoding Byte
    Write-Host "Saved $path"
}

# Launch app
Invoke-Adb shell am force-stop com.taqwaacademy.app | Out-Null
Invoke-Adb shell monkey -p com.taqwaacademy.app -c android.intent.category.LAUNCHER 1 | Out-Null
Start-Sleep -Seconds 4
Save-Shot '01_home'

# Tabs: Topics, Learning, My, Settings (approximate nav bar taps for 1080x2400 gesture)
$navY = 2280
Invoke-Adb shell input tap 220 $navY; Start-Sleep -Seconds 2; Save-Shot '02_topics'
Invoke-Adb shell input tap 540 $navY; Start-Sleep -Seconds 2; Save-Shot '03_learning'
Invoke-Adb shell input tap 860 $navY; Start-Sleep -Seconds 2; Save-Shot '04_my'
Invoke-Adb shell input tap 980 $navY; Start-Sleep -Seconds 2; Save-Shot '05_settings'

Write-Host "Done. Review PNGs in $OutDir"
