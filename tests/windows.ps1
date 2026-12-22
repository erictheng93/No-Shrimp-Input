# Validate PE headers without launching Setup or modifying the user's IME.
param([Parameter(Mandatory)][string]$Version)
$ErrorActionPreference = 'Stop'
$prefix = "$PSScriptRoot\..\dist\windows\RimeLiur-$Version-Windows-Offline"
foreach ($suffix in '.exe','-32bit-x86.exe','-64bit-amd64.exe','-arm64.exe') {
  # On Windows ARM64 the x86 bootstrapper runs under emulation.
  $machine = if ($suffix -eq '-64bit-amd64.exe') { 0x8664 } else { 0x014c }
  $path = "$prefix$suffix"
  $reader = [IO.BinaryReader]::new([IO.File]::OpenRead($path))
  try {
    if ($reader.ReadUInt16() -ne 0x5a4d) { throw "Invalid executable: $path" }
    $reader.BaseStream.Position = 0x3c
    $reader.BaseStream.Position = $reader.ReadUInt32()
    if ($reader.ReadUInt32() -ne 0x4550 -or $reader.ReadUInt16() -ne $machine) {
      throw "Unexpected launcher architecture: $path"
    }
    Write-Host ('{0}: PE machine 0x{1:X4}' -f (Split-Path $path -Leaf), $machine)
  } finally {
    $reader.Dispose()
  }
}
