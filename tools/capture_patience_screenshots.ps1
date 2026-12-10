$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
$pkg = "com.taqwaacademy.app"
$out = "c:\Taqwa Academy\screenshots"

function Capture($name) {
  $path = Join-Path $out $name
  cmd /c "`"$adb`" -s emulator-5554 exec-out screencap -p > `"$path`""
  Write-Host "Saved $name ($((Get-Item $path).Length) bytes)"
}

function Tap($x, $y) {
  & $adb -s emulator-5554 shell input tap $x $y
  Start-Sleep -Milliseconds 900
}

New-Item -ItemType Directory -Force -Path $out | Out-Null

& $adb -s emulator-5554 shell am force-stop $pkg
& $adb -s emulator-5554 shell pm clear $pkg | Out-Null
Start-Sleep -Seconds 1
& $adb -s emulator-5554 shell monkey -p $pkg -c android.intent.category.LAUNCHER 1 | Out-Null
Start-Sleep -Seconds 6
Capture "patience_08_home_empty.png"

Tap 324 2280
Start-Sleep -Seconds 2
Tap 270 900
Start-Sleep -Seconds 2
Tap 540 650
Start-Sleep -Seconds 2
Capture "patience_01_path_screen.png"

Tap 540 2100
Start-Sleep -Seconds 1
Capture "patience_02_after_chapter_confirm.png"

Tap 540 2100
Start-Sleep -Seconds 2
Capture "patience_03_self_reflection.png"

Tap 756 2280
Start-Sleep -Seconds 2
Capture "patience_07_my_screen.png"

Tap 108 2280
Start-Sleep -Seconds 2
Capture "patience_06_home_active.png"
