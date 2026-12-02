# Builds Nutria FMV Player and puts it where "Export as a game" finds it:
# windows/runtime/, which the Maker's build installs next to its program as
# runtime/. Run it again after the Player changes.
#
# usage (from nutria_fmv_maker/): powershell -File tool/bundle_runtime.ps1 [-Player <path>]
param(
  [string]$Player = (Join-Path $PSScriptRoot '..\..\..\Nutria_FMV_Player\nutria_fmv_player')
)
$ErrorActionPreference = 'Stop'
$Player = (Resolve-Path $Player).Path
$target = Join-Path $PSScriptRoot '..\windows\runtime'

Push-Location $Player
try {
  flutter build windows --release
  if ($LASTEXITCODE -ne 0) { throw 'The Player did not build.' }
} finally {
  Pop-Location
}

$release = Join-Path $Player 'build\windows\x64\runner\Release'
if (Test-Path $target) { Remove-Item $target -Recurse -Force }
Copy-Item $release $target -Recurse
Copy-Item (Join-Path $Player 'LICENSE') (Join-Path $target 'LICENSE.txt')

# Games are made of the Player, which is free software: they carry its
# licence and say where its source is.
$notice = @'
This game plays with Nutria FMV Player, free software under the GNU
General Public License, version 3 (see LICENSE.txt). You may share and
change it under that licence. Its source code is at
  https://github.com/k-pasta/Nutria_FMV_Player
  https://github.com/k-pasta/Nutria_FMV_Maker (the packages it uses)

The licences of the libraries it includes (Flutter, media_kit and
others) are in THIRD_PARTY_NOTICES.txt. Video and sound are played by
libmpv-2.dll: mpv and FFmpeg, under the GNU GPL and LGPL, built by
media_kit. Their source code is at
  https://github.com/mpv-player/mpv
  https://ffmpeg.org
  https://github.com/media-kit/libmpv-win32-video-build

The story itself (story.fmvpack: its videos, sounds, images and texts)
belongs to its author and isn't covered by these licences.
'@
Set-Content -Path (Join-Path $target 'NOTICE.txt') -Value $notice -Encoding utf8

# Flutter keeps the libraries' licences gzipped (NOTICES.Z): written out as
# text.
$packed = [IO.File]::ReadAllBytes((Join-Path $target 'data\flutter_assets\NOTICES.Z'))
$in = New-Object IO.MemoryStream(,$packed)
$inflate = New-Object IO.Compression.GZipStream($in, [IO.Compression.CompressionMode]::Decompress)
$out = New-Object IO.MemoryStream
$inflate.CopyTo($out)
[IO.File]::WriteAllBytes((Join-Path $target 'THIRD_PARTY_NOTICES.txt'), $out.ToArray())
Write-Host "Runtime ready in $((Resolve-Path $target).Path)"
