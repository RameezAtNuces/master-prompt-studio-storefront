$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$distDir = Join-Path $projectRoot 'dist'
$productZipsDir = Join-Path $distDir 'product-zips'
$listingAssetsDir = Join-Path $distDir 'listing-assets'
$catalogDir = Join-Path $distDir 'catalog'
$assetsDir = Join-Path $projectRoot 'assets'
$productConfigPaths = Get-ChildItem -Path (Join-Path $projectRoot 'products') -Filter product.json -Recurse
$legacyPaths = @(
    (Join-Path $distDir 'developer-portfolio-launch-kit.zip'),
    (Join-Path $distDir 'developer-portfolio-starter-pack.zip'),
    (Join-Path $distDir '_github-pages-repo')
)

foreach ($path in @($productZipsDir, $listingAssetsDir, $catalogDir)) {
    if (Test-Path $path) {
        Remove-Item -Path $path -Recurse -Force
    }
}

foreach ($path in $legacyPaths) {
    if (Test-Path $path) {
        Remove-Item -Path $path -Recurse -Force -ErrorAction SilentlyContinue
    }
}

& powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'build_storefront.ps1')

New-Item -ItemType Directory -Force -Path $productZipsDir, $listingAssetsDir, $catalogDir | Out-Null
Copy-Item -Path (Join-Path $assetsDir 'products') -Destination (Join-Path $listingAssetsDir 'products') -Recurse -Force
Copy-Item -Path (Join-Path $assetsDir 'brand') -Destination (Join-Path $listingAssetsDir 'brand') -Recurse -Force

$catalog = $productConfigPaths | ForEach-Object {
    $product = Get-Content -Path $_.FullName -Raw | ConvertFrom-Json
    [pscustomobject]@{
        slug = $product.slug
        name = $product.name
        kind = $product.kind
        status = $product.status
        priceLabel = $product.priceLabel
        tierLabel = $product.tierLabel
    }
}

$catalog | ConvertTo-Json -Depth 10 | Set-Content -Path (Join-Path $catalogDir 'product-catalog.json') -Encoding utf8

foreach ($configPath in $productConfigPaths) {
    $product = Get-Content -Path $configPath.FullName -Raw | ConvertFrom-Json
    if ([string]::IsNullOrWhiteSpace([string]$product.deliverySource)) {
        continue
    }

    $deliverySource = Join-Path $projectRoot ([string]$product.deliverySource)
    if (-not (Test-Path $deliverySource -PathType Container)) {
        continue
    }

    $stageDir = Join-Path $distDir ('_stage-' + $product.slug)
    $stageRoot = Join-Path $stageDir $product.slug
    $zipPath = Join-Path $productZipsDir ($product.slug + '.zip')

    if (Test-Path $stageDir) {
        Remove-Item -Path $stageDir -Recurse -Force
    }

    if (Test-Path $zipPath) {
        Remove-Item -Path $zipPath -Force
    }

    New-Item -ItemType Directory -Force -Path $stageRoot | Out-Null
    Copy-Item -Path (Join-Path $deliverySource '*') -Destination $stageRoot -Recurse -Force
    Compress-Archive -Path $stageRoot -DestinationPath $zipPath -Force
    Remove-Item -Path $stageDir -Recurse -Force

    Write-Host "Packaged product ZIP: $zipPath"
}

Write-Host "Storefront output: $(Join-Path $distDir 'site-ready')"
Write-Host "Listing assets: $listingAssetsDir"
Write-Host "Catalog manifest: $(Join-Path $catalogDir 'product-catalog.json')"
