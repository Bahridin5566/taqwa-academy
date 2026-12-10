$ErrorActionPreference = 'Stop'
$folder = Join-Path (Get-Location) 'content_inbox/topics/heart_character_family_life_75_multilingual'
$files = @(Get-ChildItem -LiteralPath $folder -Filter '*.txt' -File | Sort-Object Name)
$errors = [System.Collections.Generic.List[string]]::new()
$rows = @()
$ids = @()

if ($files.Count -ne 75) { $errors.Add("Expected 75 TXT files, found $($files.Count)") }

foreach ($file in $files) {
  $text = Get-Content -Raw -LiteralPath $file.FullName -Encoding UTF8
  $length = $text.Length
  $idMatch = [regex]::Match($text, '(?m)^id:\s*(\S+)\s*$')
  $id = if ($idMatch.Success) { $idMatch.Groups[1].Value } else { '' }
  if (-not $id) { $errors.Add("$($file.Name): missing id") } else { $ids += $id }
  if ($length -lt 35000 -or $length -gt 45000) { $errors.Add("$($file.Name): $length characters") }
  foreach ($marker in @('RU:', 'TG:', 'UZ:', 'EN:', '===== RU =====', '===== TG =====', '===== UZ =====', '===== EN =====', '===== SOURCES AND REVIEW NOTES =====', 'religiousReviewStatus: pending', 'publicationStatus: not_connected')) {
    if (-not $text.Contains($marker)) { $errors.Add("$($file.Name): missing $marker") }
  }
  $rows += [pscustomobject]@{ File = $file.Name; Id = $id; Characters = $length }
}

$duplicateIds = $ids | Group-Object | Where-Object Count -gt 1
foreach ($duplicate in $duplicateIds) { $errors.Add("Duplicate id: $($duplicate.Name)") }

$expectedIds = @(
  $ruIndex = Get-Content -Raw -LiteralPath 'assets/content/ru/development_topics/index.json' | ConvertFrom-Json
  $ruIndex.topics | Where-Object {
    ($_.area -eq 'heart' -and $_.globalSortOrder -ge 58 -and $_.globalSortOrder -le 87) -or
    $_.id -eq 'topic_character_good_akhlaq' -or
    ($_.area -eq 'family' -and $_.globalSortOrder -ge 136 -and $_.globalSortOrder -le 171) -or
    ($_.area -eq 'life_responsibility' -and $_.globalSortOrder -ge 225 -and $_.globalSortOrder -le 231) -or
    $_.id -eq 'topic_life_redressing_harm'
  } | ForEach-Object id
)
foreach ($expected in $expectedIds) { if ($expected -notin $ids) { $errors.Add("Missing catalog id: $expected") } }

$rows | Format-Table -AutoSize
Write-Host "Count: $($files.Count)"
if ($rows.Count) {
  Write-Host "Minimum: $(($rows.Characters | Measure-Object -Minimum).Minimum)"
  Write-Host "Maximum: $(($rows.Characters | Measure-Object -Maximum).Maximum)"
}
Write-Host "Unique IDs: $(($ids | Sort-Object -Unique).Count)"

if ($errors.Count) {
  Write-Host "FAILED ($($errors.Count) issue(s))" -ForegroundColor Red
  $errors | ForEach-Object { Write-Host "- $_" -ForegroundColor Red }
  exit 1
}

Write-Host 'PASS: 75/75 files satisfy structural, catalog, language, status, and length checks.' -ForegroundColor Green
