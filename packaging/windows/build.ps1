# 建立安裝檔：下載固定版本 -> 驗證雜湊 -> 編譯到 dist\。需要 git。
param([string]$Cache = "$PSScriptRoot\..\..\.cache", [string]$TestDir,
      [ValidateSet('all','x86','amd64','arm64','universal')]
      [string]$Arch = 'all')
$ErrorActionPreference = 'Stop'
$liurCommit = (Get-Content "$PSScriptRoot\..\liur.commit" -Raw).Trim()
function Get-Pinned($Url, $File, $Sha) {
  if (-not (Test-Path $File)) { & curl.exe -fsSL -o $File $Url; if ($LASTEXITCODE) { throw "download failed: $Url" } }
  if ((Get-FileHash $File).Hash -ne $Sha) { throw "hash mismatch: $File" }
}
New-Item -ItemType Directory -Force $Cache | Out-Null
$Cache = (Resolve-Path -LiteralPath $Cache).Path
Get-Pinned 'https://github.com/rime/weasel/releases/download/0.18.0/weasel-0.18.0.0-installer.exe' "$Cache\weasel.exe" 'f2eebdc008df4516a3392fb581885974a1af4a66aef8609bbdc9f7910b9943a8'
Get-Pinned 'https://www.nuget.org/api/v2/package/Tools.InnoSetup/7.1.1' "$Cache\inno.zip" '116cc1548c861f2f9bb9aef9b3017ed834e49804b6435853a8b6ba2e8f76ba67'
if (-not (Test-Path "$Cache\inno")) { Expand-Archive "$Cache\inno.zip" "$Cache\inno" }
$liur = "$Cache\liur"
if (-not (Test-Path "$liur\.git")) {
  git init -q $liur
  git -C $liur config core.autocrlf false
}
git -C $liur cat-file -e $liurCommit
if ($LASTEXITCODE) {
  git -C $liur fetch -q --depth 1 https://github.com/ryanwuson/rime-liur $liurCommit
  if ($LASTEXITCODE) { throw 'git fetch failed' }
}
git -C $liur checkout -q -f $liurCommit
if ($LASTEXITCODE) { throw 'git checkout failed' }
$defs = @("/DWeasel=$Cache\weasel.exe", "/DLiur=$liur")
if ($TestDir) { $defs += "/DTestDir=$TestDir" }
$targets = if ($Arch -ne 'all') { $Arch.ToLowerInvariant() }
           elseif ($TestDir) { 'universal' }
           else { 'universal','x86','amd64','arm64' }
if (!$TestDir -and ($targets -contains 'universal' -or $targets -contains 'x86')) {
  & "$Cache\inno\tools\ISCC.exe" /Q "/DLiur=$liur" "/O$Cache" "$PSScriptRoot\legacy-fonts.iss"
  if ($LASTEXITCODE) { throw 'legacy font installer compile failed' }
}
foreach ($target in $targets) {
  Write-Host "Building Windows $target"
  $options = $defs + "/DTargetArch=$target"
  if (!$TestDir -and $target -in 'universal','x86') {
    $options += "/DLegacyFonts=$Cache\legacy-fonts.exe"
  }
  & "$Cache\inno\tools\ISCC.exe" /Q @options "$PSScriptRoot\setup.iss"
  if ($LASTEXITCODE) { throw "compile failed: $target" }
}
