# Windows + Docker Desktop (Linux containers)
$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
  $version = (Select-String -Path packaging/windows/setup.iss -Pattern '^#define AppVer "([0-9.]+)"').Matches[0].Groups[1].Value
  & .\packaging\windows\build.ps1
  & .\tests\windows.ps1 -Version $version
  docker build -t rime-liur-builder packaging
  if ($LASTEXITCODE) { throw 'Docker build failed' }
  docker run --rm -v "${PSScriptRoot}:/src" rime-liur-builder bash packaging/build.sh
  if ($LASTEXITCODE) { throw 'Package build failed' }
  docker run --rm -v "${PSScriptRoot}:/src:ro" rime-liur-builder bash tests/test.sh $version
  if ($LASTEXITCODE) { throw 'Package tests failed' }
  $win = "windows/RimeLiur-$version-Windows-Offline"
  Copy-Item -LiteralPath INSTALL.md -Destination dist/INSTALL.md -Force
  $files = @("INSTALL.md", "$win.exe", "$win-32bit-x86.exe", "$win-64bit-amd64.exe", "$win-arm64.exe",
             "macos/RimeLiur-$version-macos.tar.gz", "macos/RimeLiur-$version-macos.zip",
             "linux/RimeLiur-$version-linux.tar.gz", "linux/rime-liur_${version}-1_all.deb", "linux/rime-liur-$version-1.noarch.rpm")
  $checksums = foreach ($name in $files) {
    (Get-FileHash "dist\$name" -Algorithm SHA256).Hash.ToLowerInvariant() + "  $name"
  }
  [IO.File]::WriteAllText("$PSScriptRoot\dist\SHA256SUMS", ($checksums -join "`n") + "`n", [Text.Encoding]::ASCII)
  Write-Host "Release files in dist:"
  $files
} finally {
  Pop-Location
}
