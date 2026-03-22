param(
    [switch]$FailOnLiveMissingCheckout
)

$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$siteReadyDir = Join-Path $projectRoot 'dist\site-ready'
$productConfigPaths = Get-ChildItem -Path (Join-Path $projectRoot 'products') -Filter product.json -Recurse
$storefrontConfigPath = Join-Path $projectRoot 'site\config\storefront.json'
$errors = [System.Collections.Generic.List[string]]::new()
$warnings = [System.Collections.Generic.List[string]]::new()
$patterns = @('YOUR-LEMON-SQUEEZY-LINK', 'replace-with-', 'todo@example.com')

if (Test-Path $siteReadyDir) {
    $htmlFiles = Get-ChildItem -Path $siteReadyDir -Recurse -File -Include *.html,*.css,*.json
    foreach ($file in $htmlFiles) {
        $content = Get-Content -Path $file.FullName -Raw
        foreach ($pattern in $patterns) {
            if ($content -like "*$pattern*") {
                $errors.Add("Found placeholder '$pattern' in generated file: $($file.FullName)")
            }
        }
    }
}

$storefront = Get-Content -Path $storefrontConfigPath -Raw | ConvertFrom-Json
if ([string]::IsNullOrWhiteSpace([string]$storefront.supportEmail)) {
    $warnings.Add('Storefront supportEmail is not configured in site/config/storefront.json.')
}

foreach ($configPath in $productConfigPaths) {
    $product = Get-Content -Path $configPath.FullName -Raw | ConvertFrom-Json

    if ([string]::IsNullOrWhiteSpace([string]$product.priceLabel)) {
        $errors.Add("Missing priceLabel in product config: $($configPath.FullName)")
    }

    if ([string]::IsNullOrWhiteSpace([string]$product.cardAsset)) {
        $errors.Add("Missing cardAsset in product config: $($configPath.FullName)")
    }

    if ($product.status -eq 'live' -and [string]::IsNullOrWhiteSpace([string]$product.checkoutUrl)) {
        $message = "Live product '$($product.slug)' has no checkoutUrl configured."
        if ($FailOnLiveMissingCheckout) {
            $errors.Add($message)
        } else {
            $warnings.Add($message)
        }
    }
}

if ($warnings.Count -gt 0) {
    Write-Host 'Placeholder check warnings:' -ForegroundColor Yellow
    $warnings | ForEach-Object { Write-Host "- $_" -ForegroundColor Yellow }
}

if ($errors.Count -gt 0) {
    Write-Host 'Placeholder check failed:' -ForegroundColor Red
    $errors | ForEach-Object { Write-Host "- $_" -ForegroundColor Red }
    exit 1
}

Write-Host 'Placeholder check passed.' -ForegroundColor Green
