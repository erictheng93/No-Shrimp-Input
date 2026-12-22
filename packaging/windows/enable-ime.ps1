# Add Weasel to the current user's zh-TW input methods (adds zh-TW if missing). ASCII only: runs on PowerShell 5.1.
param([switch]$DryRun, $List = (Get-WinUserLanguageList))
$ErrorActionPreference = 'Stop'
$tip = '0404:{A3F4CDED-B1E9-41EE-9CA6-7B4D0DE6CB0A}{3D02CAB6-2B8E-4781-BA20-1C9267529467}'
$isTw = { $_.LanguageTag -in 'zh-Hant-TW', 'zh-TW' }
$zh = $List | Where-Object $isTw | Select-Object -First 1
if (-not $zh) { $List.Add('zh-Hant-TW'); $zh = $List | Where-Object $isTw | Select-Object -First 1 }
if ($zh.InputMethodTips -notcontains $tip) {
  $zh.InputMethodTips.Add($tip)
  if (-not $DryRun) { Set-WinUserLanguageList $List -Force }
}
if ($DryRun) { $List | ForEach-Object { $_.LanguageTag + ' | ' + ($_.InputMethodTips -join ',') } }
