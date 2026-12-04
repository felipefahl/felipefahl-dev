# Builds the favicons from icon.html (headless Chrome at 512 px, then downscaled).
# Usage:
#   pwsh -NoProfile -File tools/favicon/export.ps1 -Variant ink              # writes src/ icons
#   pwsh -NoProfile -File tools/favicon/export.ps1 -Variant paper -Preview   # writes previews to tools/favicon/preview/
param(
  [string]$Variant = "ink",
  [switch]$Preview
)
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

$chrome = "C:\Program Files\Google\Chrome\Application\chrome.exe"
if (-not (Test-Path $chrome)) { $chrome = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" }

$here = $PSScriptRoot
$src = (Resolve-Path (Join-Path $here "..\..\src")).Path
$outDir = if ($Preview) { Join-Path $here "preview" } else { $src }
New-Item -ItemType Directory -Force $outDir | Out-Null

$master = Join-Path ([IO.Path]::GetTempPath()) "favicon-$Variant-512.png"
$url = "file:///" + ((Join-Path $here "icon.html") -replace '\\', '/') + "?v=$Variant"
& $chrome --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 `
  --default-background-color=00000000 --window-size=512,512 --virtual-time-budget=3000 `
  --screenshot="$master" $url 2>$null | Out-Null

function Resize([string]$from, [int]$size, [string]$to) {
  $img = [System.Drawing.Image]::FromFile($from)
  $bmp = [System.Drawing.Bitmap]::new($size, $size)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
  $g.DrawImage($img, 0, 0, $size, $size)
  $bmp.Save($to, [System.Drawing.Imaging.ImageFormat]::Png)
  $g.Dispose(); $bmp.Dispose(); $img.Dispose()
}

$prefix = if ($Preview) { "$Variant-" } else { "" }
Resize $master 180 (Join-Path $outDir "${prefix}apple-touch-icon.png")
Resize $master 192 (Join-Path $outDir "${prefix}icon-192.png")
Resize $master 512 (Join-Path $outDir "${prefix}icon-512.png")

# favicon.ico with 16, 32 and 48 px PNG entries.
$sizes = 16, 32, 48
$pngs = foreach ($s in $sizes) {
  $p = Join-Path ([IO.Path]::GetTempPath()) "favicon-$Variant-$s.png"
  Resize $master $s $p
  if ($Preview) { Copy-Item $p (Join-Path $outDir "$Variant-$s.png") -Force }
  , [IO.File]::ReadAllBytes($p)
}
$ms = [IO.MemoryStream]::new()
$w = [IO.BinaryWriter]::new($ms)
$w.Write([UInt16]0); $w.Write([UInt16]1); $w.Write([UInt16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
  $s = $sizes[$i]; $len = $pngs[$i].Length
  $w.Write([byte]($s % 256)); $w.Write([byte]($s % 256)); $w.Write([byte]0); $w.Write([byte]0)
  $w.Write([UInt16]1); $w.Write([UInt16]32); $w.Write([UInt32]$len); $w.Write([UInt32]$offset)
  $offset += $len
}
foreach ($b in $pngs) { $w.Write($b) }
$w.Flush()
[IO.File]::WriteAllBytes((Join-Path $outDir "${prefix}favicon.ico"), $ms.ToArray())

Get-ChildItem $outDir -Filter "${prefix}*" | Where-Object { $_.Name -match 'icon|favicon' } |
  ForEach-Object { "{0} ({1} KB)" -f $_.Name, [math]::Round($_.Length / 1KB, 1) }
