# Exports link preview images (1200x630) from template.html with headless Chrome.
# Usage: pwsh -NoProfile -File tools/og/export.ps1 [-Variants default,ddd-payment-gateway]
param(
  [string[]]$Variants = @("default", "ddd-payment-gateway")
)
$ErrorActionPreference = "Stop"

$chrome = "C:\Program Files\Google\Chrome\Application\chrome.exe"
if (-not (Test-Path $chrome)) { $chrome = "C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe" }

$template = (Resolve-Path (Join-Path $PSScriptRoot "template.html")).Path
$outDir = Join-Path $PSScriptRoot "..\..\src\images\og"
New-Item -ItemType Directory -Force $outDir | Out-Null
$outDir = (Resolve-Path $outDir).Path

foreach ($v in $Variants) {
  $out = Join-Path $outDir "$v.png"
  $url = "file:///" + ($template -replace '\\', '/') + "?v=$v"
  & $chrome --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=1 `
    --window-size=1200,630 --virtual-time-budget=3000 --screenshot="$out" $url 2>$null | Out-Null
  $kb = [math]::Round((Get-Item $out).Length / 1KB)
  Write-Output "$v -> $out ($kb KB)"
}
