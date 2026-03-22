param(
    [Parameter(Mandatory = $true)]
    [string]$Slug,

    [Parameter(Mandatory = $true)]
    [string]$Name,

    [string]$ShortName = '',
    [string]$PriceLabel = '$00 planned',
    [string]$TierLabel = 'Planned offer',
    [string]$Kind = 'product'
)

$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$templatePath = Join-Path $projectRoot 'shared\templates\product-config.template.json'
$productDir = Join-Path $projectRoot (Join-Path 'products' $Slug)
$assetDir = Join-Path $projectRoot (Join-Path 'assets\products' $Slug)
$productConfigPath = Join-Path $productDir 'product.json'

if (Test-Path $productDir) {
    throw "Product directory already exists: $productDir"
}

if ([string]::IsNullOrWhiteSpace($ShortName)) {
    $ShortName = $Name
}

New-Item -ItemType Directory -Force -Path $productDir, $assetDir | Out-Null
$template = Get-Content -Path $templatePath -Raw
$template = $template.Replace('replace-with-slug', $Slug)
$template = $template.Replace('Replace With Product Name', $Name)
$template = $template.Replace('Replace With Short Name', $ShortName)
$template = $template.Replace('"kind": "product"', ('"kind": "{0}"' -f $Kind))
$template = $template.Replace('"priceLabel": "$00 planned"', ('"priceLabel": "{0}"' -f $PriceLabel))
$template = $template.Replace('"tierLabel": "Entry, Mid-tier, Flagship, or Bundle"', ('"tierLabel": "{0}"' -f $TierLabel))
Set-Content -Path $productConfigPath -Value $template -Encoding utf8

$cardSvg = @"
<svg width="1200" height="900" viewBox="0 0 1200 900" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect width="1200" height="900" rx="32" fill="#F7F3EC"/>
  <rect x="84" y="82" width="1032" height="736" rx="30" fill="#FFFDF8" stroke="#DED5C9"/>
  <text x="136" y="156" fill="#7A705F" font-size="18" letter-spacing="4">NEW PRODUCT</text>
  <text x="136" y="248" fill="#182022" font-size="64" font-family="Georgia, 'Times New Roman', serif">$Name</text>
  <text x="136" y="388" fill="#5F696B" font-size="28">Replace this card asset after finalizing positioning and sections.</text>
</svg>
"@
Set-Content -Path (Join-Path $assetDir 'card.svg') -Value $cardSvg -Encoding utf8

Write-Host "Created product scaffold: $productDir"
Write-Host "Update the config, replace the card asset, then run scripts/build_zip.ps1"
