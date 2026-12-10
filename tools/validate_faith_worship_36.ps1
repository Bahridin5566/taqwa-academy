$ErrorActionPreference = 'Stop'

$topicRoot = Join-Path $PSScriptRoot '..\content_inbox\topics\faith_worship_36_multilingual'
$minimumCharacters = 35000
$maximumCharacters = 45000
$expectedCount = 36
$requiredMarkers = @(
  '===== RU',
  '===== TG',
  '===== UZ',
  '===== EN',
  '===== SOURCES'
)

$files = @(Get-ChildItem -LiteralPath $topicRoot -Filter '*.txt' -File | Sort-Object Name)
$results = foreach ($file in $files) {
  $text = Get-Content -LiteralPath $file.FullName -Raw -Encoding UTF8
  $missingMarkers = @($requiredMarkers | Where-Object { -not $text.Contains($_) })
  $lengthOk = $text.Length -ge $minimumCharacters -and $text.Length -le $maximumCharacters
  $markersOk = $missingMarkers.Count -eq 0
  [pscustomobject]@{
    File = $file.Name
    Characters = $text.Length
    Length = if ($lengthOk) { 'PASS' } else { 'FAIL' }
    LanguagesAndSources = if ($markersOk) { 'PASS' } else { 'FAIL' }
    Missing = $missingMarkers -join ', '
    Result = if ($lengthOk -and $markersOk) { 'PASS' } else { 'FAIL' }
  }
}

$results | Format-Table -AutoSize
$passing = @($results | Where-Object Result -eq 'PASS').Count
Write-Output "SUMMARY files=$($files.Count)/$expectedCount passing=$passing/$expectedCount"

if ($files.Count -ne $expectedCount -or $passing -ne $expectedCount) {
  exit 1
}
