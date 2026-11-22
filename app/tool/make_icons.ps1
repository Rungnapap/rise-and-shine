# Turns tool/screens/icon.png (1024 px, from tool/icon_test.dart) into the
# Android launcher icons and a 512 px icon for the Play Store listing.
#   powershell -File tool/make_icons.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$app = Split-Path $PSScriptRoot
$source = [Drawing.Image]::FromFile("$app\tool\screens\icon.png")

function Save-Resized([int]$size, [string]$path) {
  $bmp = New-Object Drawing.Bitmap $size, $size
  $g = [Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = 'HighQualityBicubic'
  $g.SmoothingMode = 'HighQuality'
  $g.PixelOffsetMode = 'HighQuality'
  $g.DrawImage($source, 0, 0, $size, $size)
  $g.Dispose()
  New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
  $bmp.Save($path, [Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  "$size px -> $path"
}

$sizes = @{ 'mdpi' = 48; 'hdpi' = 72; 'xhdpi' = 96; 'xxhdpi' = 144; 'xxxhdpi' = 192 }
foreach ($k in $sizes.Keys) {
  Save-Resized $sizes[$k] "$app\android\app\src\main\res\mipmap-$k\ic_launcher.png"
}
Save-Resized 512 "$(Split-Path $app)\docs\store\icon-512.png"
$source.Dispose()
