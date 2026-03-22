$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$requiredFolders = @(
    'products',
    'products\developer-portfolio-launch-kit',
    'shared',
    'shared\styles',
    'shared\templates',
    'site',
    'site\config',
    'assets',
    'assets\products',
    'docs',
    'scripts',
    'dist'
)

$requiredFiles = @(
    'README.md',
    'TODO.md',
    'FINAL_REPORT.md',
    'site\config\storefront.json',
    'shared\styles\storefront.css',
    'shared\templates\product-config.template.json',
    'products\developer-portfolio-launch-kit\product.json',
    'products\developer-portfolio-launch-kit\delivery\buyer-readme.md',
    'products\freelancer-landing-page-kit\product.json',
    'products\resume-portfolio-bundle\product.json',
    'products\agency-starter-site-kit\product.json',
    'products\github-profile-readme-kit\product.json',
    'products\career-launch-bundle\product.json',
    'assets\products\developer-portfolio-launch-kit\cover.svg',
    'assets\products\freelancer-landing-page-kit\card.svg',
    'assets\products\resume-portfolio-bundle\card.svg',
    'assets\products\agency-starter-site-kit\card.svg',
    'assets\products\github-profile-readme-kit\card.svg',
    'assets\products\career-launch-bundle\card.svg',
    'assets\brand\store-mark.svg',
    'docs\product-system.md',
    'docs\launch-checklist.md',
    'docs\prelaunch-qa.md',
    'docs\lemon-squeezy-upload-guide.md',
    'docs\pricing-and-positioning.md',
    'docs\copy-templates.md',
    'docs\design-system.md',
    'docs\growth-roadmap.md',
    'scripts\build_storefront.ps1',
    'scripts\build_zip.ps1',
    'scripts\validate.ps1',
    'scripts\check_placeholders.ps1',
    'scripts\new_product.ps1',
    'scripts\preview_instructions.md',
    'dist\site-ready\index.html',
    'dist\site-ready\products\index.html',
    'dist\site-ready\products\developer-portfolio-launch-kit\index.html',
    'dist\site-ready\bundles\index.html',
    'dist\site-ready\about\index.html',
    'dist\site-ready\support\index.html',
    'dist\product-zips\developer-portfolio-launch-kit.zip',
    'dist\listing-assets\products\developer-portfolio-launch-kit\cover.svg',
    'dist\catalog\product-catalog.json'
)

$errors = [System.Collections.Generic.List[string]]::new()

foreach ($relativePath in $requiredFolders) {
    $fullPath = Join-Path $projectRoot $relativePath
    if (-not (Test-Path -Path $fullPath -PathType Container)) {
        $errors.Add("Missing folder: $relativePath")
    }
}

foreach ($relativePath in $requiredFiles) {
    $fullPath = Join-Path $projectRoot $relativePath
    if (-not (Test-Path -Path $fullPath -PathType Leaf)) {
        $errors.Add("Missing file: $relativePath")
    }
}

$productZip = Join-Path $projectRoot 'dist\product-zips\developer-portfolio-launch-kit.zip'
if (Test-Path $productZip) {
    $zipItem = Get-Item $productZip
    if ($zipItem.Length -le 0) {
        $errors.Add('Flagship product ZIP exists but is empty.')
    }
}

if ($errors.Count -gt 0) {
    Write-Host 'Validation failed:' -ForegroundColor Red
    $errors | ForEach-Object { Write-Host "- $_" -ForegroundColor Red }
    exit 1
}

& powershell -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot 'check_placeholders.ps1')

Write-Host 'Validation passed.' -ForegroundColor Green

