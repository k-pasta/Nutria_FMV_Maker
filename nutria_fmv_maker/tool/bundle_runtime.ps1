# Builds Nutria FMV Player and puts it where "Export as a game" finds it:
# windows/runtime/, which the Maker's build installs next to its program as
# runtime/. Run it again after the Player changes.
#
# usage (from nutria_fmv_maker/): powershell -File tool/bundle_runtime.ps1 [-Player <path>]
# By default the Player is next to the Maker's repository, in a folder named
# player (C:\dev\nutria\maker and C:\dev\nutria\player).
param(
  [string]$Player = (Join-Path $PSScriptRoot '..\..\..\player')
)
$ErrorActionPreference = 'Stop'
$Player = (Resolve-Path $Player).Path
$target = Join-Path $PSScriptRoot '..\windows\runtime'

# Built anew: a file left by an earlier build would go into every game.
$release = Join-Path $Player 'build\windows\x64\runner\Release'
if (Test-Path $release) { Remove-Item $release -Recurse -Force }
Push-Location $Player
try {
  flutter build windows --release
  if ($LASTEXITCODE -ne 0) { throw 'The Player did not build.' }
} finally {
  Pop-Location
}

if (Test-Path $target) { Remove-Item $target -Recurse -Force }
Copy-Item $release $target -Recurse

# Flutter keeps the libraries' licences gzipped (NOTICES.Z): written out as
# text.
$packed = [IO.File]::ReadAllBytes((Join-Path $target 'data\flutter_assets\NOTICES.Z'))
$in = New-Object IO.MemoryStream(,$packed)
$inflate = New-Object IO.Compression.GZipStream($in, [IO.Compression.CompressionMode]::Decompress)
$out = New-Object IO.MemoryStream
$inflate.CopyTo($out)
[IO.File]::WriteAllBytes((Join-Path $target 'THIRD_PARTY_NOTICES.txt'), $out.ToArray())
Write-Host "Runtime ready in $((Resolve-Path $target).Path)"
