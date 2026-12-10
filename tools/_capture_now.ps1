param(
    [string]$Adb = "$env:LOCALAPPDATA\Android\sdk\platform-tools\adb.exe",
    [string]$Serial = 'emulator-5554',
    [string]$OutDir = 'release/visual-qa/100.5/emulator-2026-07-18'
)

$ErrorActionPreference = 'Stop'
$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
if (Test-Path (Join-Path $PSScriptRoot '..\pubspec.yaml')) { $root = Split-Path $PSScriptRoot -Parent }
Set-Location $root
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

function Adb { param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Args)
    & $Adb -s $Serial @Args
}

function Shot {
    param([string]$Name)
    $path = Join-Path $OutDir $Name
    $bytes = Adb exec-out screencap -p
    [IO.File]::WriteAllBytes($path, $bytes)
    Write-Host "Saved $path"
}

function LaunchApp {
    Adb shell am force-stop com.taqwaacademy.app | Out-Null
    Start-Sleep -Milliseconds 800
    Adb shell monkey -p com.taqwaacademy.app -c android.intent.category.LAUNCHER 1 | Out-Null
    Start-Sleep -Seconds 3
}

function Set-NavMode {
    param([ValidateSet('gesture','3button')]$Mode)
    if ($Mode -eq '3button') {
        Adb shell cmd overlay enable com.android.internal.systemui.navbar.threebutton | Out-Null
    } else {
        Adb shell cmd overlay enable com.android.internal.systemui.navbar.gestural | Out-Null
    }
    Start-Sleep -Seconds 1
}

function Set-NightMode {
    param([bool]$Night)
    if ($Night) { Adb shell uimode night yes | Out-Null } else { Adb shell uimode night no | Out-Null }
    Start-Sleep -Seconds 1
}

function Tap { param([int]$X,[int]$Y)
    Adb shell input tap $X $Y
    Start-Sleep -Milliseconds 900
}

function Back { Adb shell input keyevent 4; Start-Sleep -Milliseconds 700 }

# --- Initial setup (RU) ---
Set-NightMode $false
Set-NavMode gesture
LaunchApp
Shot 'android_api36_gphone64_ru_light_gesture_00_initial_setup.png'
Tap 540 1180   # Choose language
Start-Sleep -Milliseconds 600
Tap 540 980    # Russian
Start-Sleep -Seconds 3
Shot 'android_api36_gphone64_ru_light_gesture_01_home.png'

# Tabs: Topics, Learning, My, Settings
Tap 270 2280; Start-Sleep -Seconds 2
Shot 'android_api36_gphone64_ru_light_gesture_02_topics.png'
Tap 540 2280; Start-Sleep -Seconds 2
Shot 'android_api36_gphone64_ru_light_gesture_03_learning.png'
Tap 810 2280; Start-Sleep -Seconds 2
Shot 'android_api36_gphone64_ru_light_gesture_04_my.png'
Tap 980 2280; Start-Sleep -Seconds 2
Shot 'android_api36_gphone64_ru_light_gesture_05_settings.png'

# Scroll settings for About
Adb shell input swipe 540 1800 540 800 400 | Out-Null
Start-Sleep -Milliseconds 800
Shot 'android_api36_gphone64_ru_light_gesture_06_settings_scrolled.png'

# Dark theme RU gesture home
Set-NightMode $true
Tap 980 2280; Start-Sleep -Seconds 1
Tap 540 2280; Start-Sleep -Seconds 1
Tap 270 2280; Start-Sleep -Seconds 1
Tap 135 2280; Start-Sleep -Seconds 2
Shot 'android_api36_gphone64_ru_dark_gesture_01_home.png'
Tap 980 2280; Start-Sleep -Seconds 2
Shot 'android_api36_gphone64_ru_dark_gesture_05_settings.png'

# 3-button nav RU dark home
Set-NavMode 3button
Tap 135 2280; Start-Sleep -Seconds 2
Shot 'android_api36_gphone64_ru_dark_3button_01_home.png'

# Switch to English via settings
Tap 980 2280; Start-Sleep -Seconds 2
Tap 540 520; Start-Sleep -Seconds 1   # Language row approx
Tap 540 1450; Start-Sleep -Seconds 1  # English option
Back; Start-Sleep -Seconds 1
Tap 135 2280; Start-Sleep -Seconds 2
Shot 'android_api36_gphone64_en_dark_3button_01_home.png'
Tap 980 2280; Start-Sleep -Seconds 2
Shot 'android_api36_gphone64_en_dark_3button_05_settings.png'

Set-NightMode $false
Tap 135 2280; Start-Sleep -Seconds 2
Shot 'android_api36_gphone64_en_light_3button_01_home.png'

Write-Host "Done. Output: $OutDir"
