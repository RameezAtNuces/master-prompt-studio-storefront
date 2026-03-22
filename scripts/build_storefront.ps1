$ErrorActionPreference = 'Stop'

$projectRoot = Split-Path -Parent $PSScriptRoot
$distDir = Join-Path $projectRoot 'dist'
$siteReadyDir = Join-Path $distDir 'site-ready'
$stylesSource = Join-Path $projectRoot 'shared\styles\storefront.css'
$assetsSource = Join-Path $projectRoot 'assets'
$storefrontConfigPath = Join-Path $projectRoot 'site\config\storefront.json'
$productConfigPaths = Get-ChildItem -Path (Join-Path $projectRoot 'products') -Filter product.json -Recurse

function Escape-Html {
    param([string]$Value)

    if ([string]::IsNullOrEmpty($Value)) {
        return ''
    }

    return $Value.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;').Replace('"', '&quot;')
}

function Get-Array {
    param($Value)

    if ($null -eq $Value) {
        return @()
    }

    if ($Value -is [System.Array]) {
        return $Value
    }

    return @($Value)
}

function Get-ProductHref {
    param($Product, [string]$RootPrefix)

    if ($Product.kind -eq 'bundle') {
        return "$($RootPrefix)bundles/"
    }

    return "$($RootPrefix)products/$($Product.slug)/"
}

function Get-AssetHref {
    param([string]$RootPrefix, [string]$AssetPath)

    if ([string]::IsNullOrWhiteSpace($AssetPath)) {
        return ''
    }

    return "$RootPrefix$AssetPath"
}

function Get-StatusPill {
    param($Product)

    $label = switch ($Product.status) {
        'live' { 'Live' }
        'planned' { 'Planned' }
        default { 'Draft' }
    }

    if ($Product.isFlagship -eq $true) {
        $label = 'Flagship'
    }

    if ($Product.kind -eq 'bundle') {
        $label = 'Bundle'
    }

    return ('<span class="status-pill status-{0}">{1}</span>' -f ([string]$Product.status), (Escape-Html $label))
}

function Render-NavLink {
    param([string]$Href, [string]$Label, [bool]$IsCurrent)

    $class = if ($IsCurrent) { ' class="current"' } else { '' }
    return ('<a{0} href="{1}">{2}</a>' -f $class, $Href, (Escape-Html $Label))
}

function Render-Header {
    param([string]$RootPrefix, [string]$CurrentNav, $StoreConfig)

    $homeHref = if ([string]::IsNullOrEmpty($RootPrefix)) { './' } else { $RootPrefix }
    $homeLink = Render-NavLink -Href $homeHref -Label 'Home' -IsCurrent ($CurrentNav -eq 'home')
    $products = Render-NavLink -Href "${RootPrefix}products/" -Label 'Products' -IsCurrent ($CurrentNav -eq 'products')
    $bundles = Render-NavLink -Href "${RootPrefix}bundles/" -Label 'Bundles' -IsCurrent ($CurrentNav -eq 'bundles')
    $about = Render-NavLink -Href "${RootPrefix}about/" -Label 'About' -IsCurrent ($CurrentNav -eq 'about')
    $support = Render-NavLink -Href "${RootPrefix}support/" -Label 'Support' -IsCurrent ($CurrentNav -eq 'support')

    return @"
<header class="site-header">
  <a class="brand-block" href="$homeHref" aria-label="$(Escape-Html $StoreConfig.brandName) home">
    <img class="brand-logo" src="${RootPrefix}assets/brand/logo.svg" alt="$(Escape-Html $StoreConfig.brandName)">
  </a>
  <nav class="nav" aria-label="Primary">
    $homeLink
    $products
    $bundles
    $about
    $support
  </nav>
</header>
"@
}

function Render-Footer {
    param([string]$RootPrefix, $StoreConfig)

    return @"
<footer class="site-footer">
  <div class="footer-brand-wrap">
    <img class="footer-logo" src="${RootPrefix}assets/brand/logo.svg" alt="$(Escape-Html $StoreConfig.brandName)">
    <p class="footer-note">$(Escape-Html $StoreConfig.footerNote)</p>
  </div>
  <div class="footer-links">
    <a href="${RootPrefix}products/">Products</a>
    <a href="${RootPrefix}bundles/">Bundles</a>
    <a href="${RootPrefix}about/">About</a>
    <a href="${RootPrefix}support/">Support</a>
  </div>
</footer>
"@
}

function Render-FactList {
    param($Facts)

    $items = Get-Array $Facts
    if ($items.Count -eq 0) {
        return ''
    }

    $rows = $items | ForEach-Object {
        ('<li><span class="fact-label">{0}</span><strong>{1}</strong></li>' -f (Escape-Html ([string]$_.label)), (Escape-Html ([string]$_.value)))
    }

    return ('<ul class="fact-list">{0}</ul>' -f ($rows -join ''))
}

function Render-StringList {
    param($Items)

    $list = Get-Array $Items
    return ($list | ForEach-Object { '<li>{0}</li>' -f (Escape-Html ([string]$_)) }) -join ''
}

function Render-QuickValueCards {
    param($Points)

    $items = Get-Array $Points
    if ($items.Count -eq 0) {
        return ''
    }

    $cards = $items | ForEach-Object {
        @"
<article class="info-card shell-card">
  <h3>$(Escape-Html ([string]$_.title))</h3>
  <p>$(Escape-Html ([string]$_.text))</p>
</article>
"@
    }

    return @"
<section class="section">
  <div class="section-head">
    <p class="eyebrow">Why it saves time</p>
    <h2>Clear value, lower friction, and fewer avoidable launch decisions.</h2>
  </div>
  <div class="section-grid section-grid-3">
    $($cards -join "`n")
  </div>
</section>
"@
}

function Render-IncludedBlocks {
    param($Blocks)

    $items = Get-Array $Blocks
    if ($items.Count -eq 0) {
        return ''
    }

    $cards = $items | ForEach-Object {
        $listMarkup = Render-StringList $_.items
        @"
<article class="info-card shell-card">
  <h3>$(Escape-Html ([string]$_.title))</h3>
  <ul class="list-clean">$listMarkup</ul>
</article>
"@
    }

    return @"
<section class="section" id="included">
  <div class="section-head">
    <p class="eyebrow">What is included</p>
    <h2>The offer is structured to feel complete before the buyer even opens the ZIP.</h2>
  </div>
  <div class="section-grid section-grid-3">
    $($cards -join "`n")
  </div>
</section>
"@
}

function Render-FitSection {
    param($Product)

    $whoFor = Render-StringList $Product.whoFor
    $notFor = Render-StringList $Product.notFor

    return @"
<section class="section">
  <div class="section-head">
    <p class="eyebrow">Buyer fit</p>
    <h2>Stronger trust comes from saying who the product is for and who it is not for.</h2>
  </div>
  <div class="section-grid section-grid-2">
    <article class="info-card shell-card">
      <h3>Good fit</h3>
      <ul class="list-clean">$whoFor</ul>
    </article>
    <article class="info-card shell-card">
      <h3>Not a fit</h3>
      <ul class="list-clean">$notFor</ul>
    </article>
  </div>
</section>
"@
}

function Render-ComparisonSection {
    param($Comparison, [string]$ImageHtml)

    return @"
<section class="section">
  <div class="section-head">
    <p class="eyebrow">Comparison</p>
    <h2>Show why the product saves time instead of asking the buyer to infer it.</h2>
  </div>
  <div class="compare-grid">
    <article class="compare-card shell-card">
      <h3>$(Escape-Html ([string]$Comparison.leftTitle))</h3>
      <ul class="list-clean">$(Render-StringList $Comparison.leftItems)</ul>
    </article>
    <article class="compare-card shell-card compare-strong">
      <h3>$(Escape-Html ([string]$Comparison.rightTitle))</h3>
      <ul class="list-clean">$(Render-StringList $Comparison.rightItems)</ul>
    </article>
  </div>
  $ImageHtml
</section>
"@
}

function Render-FaqSection {
    param($FaqItems, [string]$Title = 'Use clear answers to lower hesitation.')

    $items = Get-Array $FaqItems
    if ($items.Count -eq 0) {
        return ''
    }

    $cards = $items | ForEach-Object {
        @"
<article class="info-card shell-card faq-card">
  <h3>$(Escape-Html ([string]$_.question))</h3>
  <p>$(Escape-Html ([string]$_.answer))</p>
</article>
"@
    }

    return @"
<section class="section" id="faq">
  <div class="section-head">
    <p class="eyebrow">FAQ</p>
    <h2>$(Escape-Html $Title)</h2>
  </div>
  <div class="section-grid section-grid-3">
    $($cards -join "`n")
  </div>
</section>
"@
}

function Render-Gallery {
    param($Product, [string]$RootPrefix)

    $assets = Get-Array $Product.galleryAssets
    if ($assets.Count -eq 0) {
        return ''
    }

    $index = 0
    $cards = $assets | ForEach-Object {
        $index += 1
        @"
<figure class="media-card shell-card">
  <img src="$(Get-AssetHref $RootPrefix ([string]$_))" alt="$(Escape-Html $Product.name) preview $index">
  <figcaption>Preview $index</figcaption>
</figure>
"@
    }

    return @"
<section class="section">
  <div class="section-head">
    <p class="eyebrow">Previews</p>
    <h2>Visuals, documentation depth, and structure all work together to improve perceived value.</h2>
  </div>
  <div class="gallery-grid">
    $($cards -join "`n")
  </div>
</section>
"@
}

function Get-PrimaryAction {
    param($Product, [string]$RootPrefix, [string]$SecondaryTarget, [string]$SecondaryLabel)

    if (-not $SecondaryTarget) {
        $SecondaryTarget = '#included'
    }

    if (-not $SecondaryLabel) {
        $SecondaryLabel = 'See what is included'
    }

    if ($Product.status -eq 'live' -and -not [string]::IsNullOrWhiteSpace([string]$Product.checkoutUrl)) {
        return @"
<div class="cta-row">
  <a class="button primary" href="$([string]$Product.checkoutUrl)" target="_blank" rel="noreferrer">$(Escape-Html ([string]$Product.ctaLabel))</a>
  <a class="button secondary" href="$SecondaryTarget">$(Escape-Html $SecondaryLabel)</a>
</div>
"@
    }

    if ($Product.status -eq 'live') {
        return @"
<div class="cta-row">
  <span class="button primary is-disabled" aria-disabled="true">$(Escape-Html ([string]$Product.ctaLabel))</span>
  <a class="button secondary" href="$SecondaryTarget">$(Escape-Html $SecondaryLabel)</a>
</div>
<p class="micro-note">This preview build keeps checkout centralized in product data, so the page avoids fake sales links before the real Lemon Squeezy URL is connected.</p>
"@
    }

    return @"
<div class="cta-row">
  <span class="button primary is-disabled" aria-disabled="true">$(Escape-Html ([string]$Product.ctaLabel))</span>
  <a class="button secondary" href="${RootPrefix}products/">View the product lineup</a>
</div>
<p class="micro-note">$(Escape-Html ([string]$Product.statusNote))</p>
"@
}

function Render-PriceRail {
    param($Product, [string]$RootPrefix)

    return @"
<aside class="price-rail shell-card">
  <div class="stack-small">
    $(Get-StatusPill $Product)
    <p class="price-tier">$(Escape-Html ([string]$Product.tierLabel))</p>
  </div>
  <p class="price-tag">$(Escape-Html ([string]$Product.priceLabel))</p>
  <p class="price-subtag">$(Escape-Html ([string]$Product.secondaryPriceLabel))</p>
  <p class="supporting-copy">$(Escape-Html ([string]$Product.positioningNote))</p>
  $(Render-FactList $Product.quickFacts)
  $(Get-PrimaryAction -Product $Product -RootPrefix $RootPrefix -SecondaryTarget '#included' -SecondaryLabel 'See what is included')
</aside>
"@
}

function Render-ProductCards {
    param($Items, [string]$RootPrefix)

    $products = Get-Array $Items
    $cards = $products | ForEach-Object {
        $href = Get-ProductHref -Product $_ -RootPrefix $RootPrefix
        $assetTag = ''
        if (-not [string]::IsNullOrWhiteSpace([string]$_.cardAsset)) {
            $assetTag = '<img src="{0}" alt="{1} preview">' -f (Get-AssetHref $RootPrefix ([string]$_.cardAsset)), (Escape-Html ([string]$_.name))
        }

        @"
<article class="product-card shell-card">
  <a class="card-visual" href="$href">$assetTag</a>
  <div class="card-copy">
    <div class="card-topline">
      $(Get-StatusPill $_)
      <span class="tier-label">$(Escape-Html ([string]$_.tierLabel))</span>
    </div>
    <h3><a href="$href">$(Escape-Html ([string]$_.name))</a></h3>
    <p class="price-inline">$(Escape-Html ([string]$_.priceLabel))</p>
    <p>$(Escape-Html ([string]$_.cardSummary))</p>
    <a class="text-link" href="$href">Open the product page</a>
  </div>
</article>
"@
    }

    return $cards -join "`n"
}

function Render-RelatedProducts {
    param($Product, $Catalog, [string]$RootPrefix)

    $slugs = Get-Array $Product.related
    $relatedItems = $Catalog | Where-Object { $slugs -contains $_.slug }
    if ($relatedItems.Count -eq 0) {
        return ''
    }

    return @"
<section class="section">
  <div class="section-head">
    <p class="eyebrow">Related offers</p>
    <h2>Use the storefront as a system, not only a single checkout page.</h2>
  </div>
  <div class="catalog-grid">
    $(Render-ProductCards -Items $relatedItems -RootPrefix $RootPrefix)
  </div>
</section>
"@
}

function New-PageLayout {
    param(
        [string]$Title,
        [string]$Description,
        [string]$RootPrefix,
        [string]$CurrentNav,
        [string]$BodyClass,
        [string]$Content,
        $StoreConfig
    )

    return @"
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>$(Escape-Html $Title)</title>
  <meta name="description" content="$(Escape-Html $Description)">
  <link rel="icon" type="image/svg+xml" href="${RootPrefix}assets/brand/favicon.svg">
  <link rel="shortcut icon" href="${RootPrefix}assets/brand/favicon.svg">
  <link rel="stylesheet" href="${RootPrefix}styles.css">
</head>
<body class="$BodyClass">
  <a class="skip-link" href="#main-content">Skip to content</a>
  $(Render-Header -RootPrefix $RootPrefix -CurrentNav $CurrentNav -StoreConfig $StoreConfig)
  <main id="main-content" class="site-main">
    $Content
  </main>
  $(Render-Footer -RootPrefix $RootPrefix -StoreConfig $StoreConfig)
</body>
</html>
"@
}

function Write-Page {
    param([string]$RelativePath, [string]$Html)

    $targetPath = Join-Path $siteReadyDir $RelativePath
    $targetDir = Split-Path -Parent $targetPath
    New-Item -ItemType Directory -Force -Path $targetDir | Out-Null
    Set-Content -Path $targetPath -Value $Html -Encoding utf8
}

$storeConfig = Get-Content -Path $storefrontConfigPath -Raw | ConvertFrom-Json
$catalog = $productConfigPaths | ForEach-Object {
    $item = Get-Content -Path $_.FullName -Raw | ConvertFrom-Json
    $item | Add-Member -NotePropertyName configPath -NotePropertyValue $_.FullName
    $item
} | Sort-Object sortOrder

$products = @($catalog | Where-Object { $_.kind -eq 'product' })
$bundle = @($catalog | Where-Object { $_.slug -eq $storeConfig.bundleProductSlug })[0]
$featured = @($catalog | Where-Object { $_.slug -eq $storeConfig.featuredProductSlug })[0]

if (-not $featured) {
    throw 'Featured product not found in the product catalog.'
}

if (Test-Path $siteReadyDir) {
    Remove-Item -Path $siteReadyDir -Recurse -Force
}

New-Item -ItemType Directory -Force -Path $siteReadyDir | Out-Null
Copy-Item -Path $assetsSource -Destination (Join-Path $siteReadyDir 'assets') -Recurse -Force
Copy-Item -Path $stylesSource -Destination (Join-Path $siteReadyDir 'styles.css') -Force

$featuredHref = Get-ProductHref -Product $featured -RootPrefix ''
$bundleHref = Get-ProductHref -Product $bundle -RootPrefix ''

$homeContent = @"
<section class="page-hero">
  <div class="hero-copy shell-card">
    <p class="eyebrow">Static digital storefront system</p>
    <h1>$(Escape-Html ([string]$storeConfig.storeHeadline))</h1>
    <p class="lede">$(Escape-Html ([string]$storeConfig.storeSubheadline))</p>
    <div class="cta-row">
      <a class="button primary" href="$featuredHref">Explore the flagship product</a>
      <a class="button secondary" href="products/">Browse the product lineup</a>
    </div>
    <ul class="list-clean hero-list">
      <li>Flagship product fully packaged and ready to sell</li>
      <li>Future products already structured for repeatable launches</li>
      <li>Static-first delivery keeps the platform low-maintenance and GitHub Pages-ready</li>
    </ul>
  </div>
  <div class="hero-side">
    <aside class="price-rail shell-card">
      <p class="eyebrow">Featured offer</p>
      <h2>$(Escape-Html ([string]$featured.name))</h2>
      <p class="price-tag">$(Escape-Html ([string]$featured.priceLabel))</p>
      <p class="price-subtag">$(Escape-Html ([string]$featured.secondaryPriceLabel))</p>
      <p class="supporting-copy">$(Escape-Html ([string]$featured.positioningNote))</p>
      <a class="button secondary" href="$featuredHref">Open flagship page</a>
    </aside>
    <figure class="media-card shell-card hero-media">
      <img src="$(Get-AssetHref '' ([string]$featured.heroAsset))" alt="$(Escape-Html ([string]$featured.name)) cover preview">
    </figure>
  </div>
</section>

<section class="section">
  <div class="section-head">
    <p class="eyebrow">Offer ladder</p>
    <h2>The platform is ready for an entry offer, a flagship, a bundle, and higher-tier launches.</h2>
  </div>
  <div class="section-grid section-grid-4">
    $(Render-ProductCards -Items @($catalog | Where-Object { $_.slug -in @('github-profile-readme-kit','developer-portfolio-launch-kit','freelancer-landing-page-kit','career-launch-bundle') }) -RootPrefix '')
  </div>
</section>

<section class="section">
  <div class="section-head">
    <p class="eyebrow">Product lineup</p>
    <h2>One real flagship offer, plus future launch-ready pages already structured for the next releases.</h2>
  </div>
  <div class="catalog-grid">
    $(Render-ProductCards -Items $products -RootPrefix '')
  </div>
</section>

<section class="section bundle-callout">
  <div class="cta-panel shell-card">
    <div>
      <p class="eyebrow">Bundle strategy</p>
      <h2>Use bundles to increase perceived completeness and average order value without changing the delivery model.</h2>
      <p>The bundle page is already prepared so the storefront can grow from a single flagship product into a more coherent catalog.</p>
    </div>
    <a class="button secondary" href="$bundleHref">Open the bundle page</a>
  </div>
</section>

<section class="section">
  <div class="section-head">
    <p class="eyebrow">Why this platform scales</p>
    <h2>Growth comes from cleaner structure, not from more manual repetition.</h2>
  </div>
  <div class="section-grid section-grid-2">
    <article class="info-card shell-card">
      <h3>What the structure improves</h3>
      <ul class="list-clean">$(Render-StringList $storeConfig.trustPrinciples)</ul>
    </article>
    <article class="info-card shell-card">
      <h3>What stays intentionally simple</h3>
      <ul class="list-clean"><li>No backend or database required</li><li>No paid hosting required</li><li>No dependency-heavy app stack required</li><li>No fake proof needed to make the site feel credible</li></ul>
    </article>
  </div>
</section>

$(Render-FaqSection -FaqItems $storeConfig.storeFaq -Title 'Trust improves when the storefront explains how it works.')

<section class="section">
  <div class="cta-panel shell-card cta-panel-dark">
    <div>
      <p class="eyebrow">Start with the strongest offer</p>
      <h2>The flagship product should carry the store. Everything else should make future launches easier.</h2>
      <p>Use the storefront to position the catalog, then use the flagship product page to close the highest-intent buyers first.</p>
    </div>
    <a class="button primary" href="$featuredHref">Open the flagship product</a>
  </div>
</section>
"@

Write-Page -RelativePath 'index.html' -Html (New-PageLayout -Title "$($storeConfig.brandName) | Static Storefront" -Description ([string]$storeConfig.storeSubheadline) -RootPrefix '' -CurrentNav 'home' -BodyClass 'page-home' -Content $homeContent -StoreConfig $storeConfig)

$productsPageContent = @"
<section class="page-intro shell-card">
  <p class="eyebrow">Products</p>
  <h1>Product pages designed to launch cleanly, cross-sell clearly, and stay easy to maintain.</h1>
  <p class="lede">Every product page in this storefront comes from product data plus shared page logic. That means new launches inherit the same visual system, conversion structure, and operational workflow.</p>
</section>

<section class="section">
  <div class="section-head">
    <p class="eyebrow">Catalog</p>
    <h2>Use one storefront structure to support the current flagship and the next launches.</h2>
  </div>
  <div class="catalog-grid">
    $(Render-ProductCards -Items $products -RootPrefix '../')
  </div>
</section>

<section class="section">
  <div class="section-head">
    <p class="eyebrow">Why this matters</p>
    <h2>Future product launches should be a content task, not a full redesign.</h2>
  </div>
  <div class="section-grid section-grid-3">
    <article class="info-card shell-card"><h3>Central pricing</h3><p>Each product page pulls pricing, tier, and status from one config file.</p></article>
    <article class="info-card shell-card"><h3>Reusable page sections</h3><p>Hero, included stack, comparison, FAQ, and related products are shared patterns across the catalog.</p></article>
    <article class="info-card shell-card"><h3>Repeatable launch ops</h3><p>Packaging, validation, placeholder checks, and docs reduce repeated manual work for each new release.</p></article>
  </div>
</section>
"@

Write-Page -RelativePath 'products\index.html' -Html (New-PageLayout -Title "$($storeConfig.brandName) | Products" -Description 'Catalog of live and planned digital products built on the reusable storefront system.' -RootPrefix '../' -CurrentNav 'products' -BodyClass 'page-products' -Content $productsPageContent -StoreConfig $storeConfig)

foreach ($product in $products) {
    $comparisonImage = ''
    if ($product.slug -eq 'developer-portfolio-launch-kit') {
        $comparisonImage = @"
<div class="comparison-media shell-card">
  <img src="$(Get-AssetHref '../../' 'assets/products/developer-portfolio-launch-kit/comparison-card.svg')" alt="Comparison graphic for the Developer Portfolio Launch Kit">
</div>
"@
    }

    $productContent = @"
<section class="page-hero product-hero">
  <div class="hero-copy shell-card">
    <p class="eyebrow">$(Escape-Html ([string]$product.tierLabel))</p>
    <h1>$(Escape-Html ([string]$product.headline))</h1>
    <p class="lede">$(Escape-Html ([string]$product.subheadline))</p>
    <p class="supporting-copy">$(Escape-Html ([string]$product.targetBuyer))</p>
    $(Get-PrimaryAction -Product $product -RootPrefix '../../' -SecondaryTarget '#included' -SecondaryLabel 'See what is included')
  </div>
  <div class="hero-side">
    $(Render-PriceRail -Product $product -RootPrefix '../../')
    <figure class="media-card shell-card hero-media">
      <img src="$(Get-AssetHref '../../' ([string]$product.heroAsset))" alt="$(Escape-Html ([string]$product.name)) cover preview">
    </figure>
  </div>
</section>

$(Render-IncludedBlocks -Blocks $product.includedBlocks)
$(Render-QuickValueCards -Points $product.valuePoints)
$(Render-FitSection -Product $product)
$(Render-Gallery -Product $product -RootPrefix '../../')
$(Render-ComparisonSection -Comparison $product.comparison -ImageHtml $comparisonImage)
$(Render-FaqSection -FaqItems $product.faq -Title 'Buyer objections should be handled on the page, not left unanswered.')
$(Render-RelatedProducts -Product $product -Catalog $catalog -RootPrefix '../../')

<section class="section">
  <div class="cta-panel shell-card cta-panel-dark">
    <div>
      <p class="eyebrow">Launch system</p>
      <h2>Each product page is generated from config so future launches inherit the same structure.</h2>
      <p>This product currently reuses: $(Escape-Html ((Get-Array $product.reusedSections) -join ', ')).</p>
    </div>
    <a class="button secondary" href="../../products/">Back to the product lineup</a>
  </div>
</section>
"@

    Write-Page -RelativePath "products\$($product.slug)\index.html" -Html (New-PageLayout -Title "$($product.name) | $($storeConfig.brandName)" -Description ([string]$product.positioningNote) -RootPrefix '../../' -CurrentNav 'products' -BodyClass 'page-product' -Content $productContent -StoreConfig $storeConfig)
}

if ($bundle) {
    $bundleProducts = $catalog | Where-Object { (Get-Array $bundle.related) -contains $_.slug }

    $bundleContent = @"
<section class="page-hero product-hero">
  <div class="hero-copy shell-card">
    <p class="eyebrow">Bundle offer</p>
    <h1>$(Escape-Html ([string]$bundle.headline))</h1>
    <p class="lede">$(Escape-Html ([string]$bundle.subheadline))</p>
    <p class="supporting-copy">$(Escape-Html ([string]$bundle.targetBuyer))</p>
    $(Get-PrimaryAction -Product $bundle -RootPrefix '../' -SecondaryTarget '#bundle-includes' -SecondaryLabel 'See bundle composition')
  </div>
  <div class="hero-side">
    $(Render-PriceRail -Product $bundle -RootPrefix '../')
    <figure class="media-card shell-card hero-media">
      <img src="$(Get-AssetHref '../' ([string]$bundle.heroAsset))" alt="$(Escape-Html ([string]$bundle.name)) preview">
    </figure>
  </div>
</section>

<section class="section" id="bundle-includes">
  <div class="section-head">
    <p class="eyebrow">Bundle composition</p>
    <h2>Prepare the bundle page now so future cross-sells feel planned, not improvised.</h2>
  </div>
  <div class="catalog-grid">
    $(Render-ProductCards -Items $bundleProducts -RootPrefix '../')
  </div>
</section>

$(Render-IncludedBlocks -Blocks $bundle.includedBlocks)
$(Render-QuickValueCards -Points $bundle.valuePoints)
$(Render-FitSection -Product $bundle)
$(Render-ComparisonSection -Comparison $bundle.comparison -ImageHtml '')
$(Render-FaqSection -FaqItems $bundle.faq -Title 'Bundle pages should explain the upgrade path clearly.')

<section class="section">
  <div class="cta-panel shell-card">
    <div>
      <p class="eyebrow">Cross-sell logic</p>
      <h2>Bundles increase perceived completeness and make the storefront feel like a real catalog.</h2>
      <p>Once the adjacent products are live, this page becomes the cleanest way to show value above the flagship product alone.</p>
    </div>
    <a class="button secondary" href="../products/">Open the product lineup</a>
  </div>
</section>
"@

    Write-Page -RelativePath 'bundles\index.html' -Html (New-PageLayout -Title "$($bundle.name) | $($storeConfig.brandName)" -Description ([string]$bundle.positioningNote) -RootPrefix '../' -CurrentNav 'bundles' -BodyClass 'page-bundle' -Content $bundleContent -StoreConfig $storeConfig)
}

$aboutContent = @"
<section class="page-intro shell-card">
  <p class="eyebrow">About the storefront</p>
  <h1>Built to help one product become a reusable digital product engine.</h1>
  <p class="lede">The goal of this storefront is not to look bigger than it is. It is to look credible, stay easy to maintain, and make future launches feel faster and more consistent.</p>
</section>

<section class="section">
  <div class="section-head">
    <p class="eyebrow">What the platform preserves</p>
    <h2>The strongest parts of the original product stay intact while the structure around them becomes reusable.</h2>
  </div>
  <div class="section-grid section-grid-2">
    <article class="info-card shell-card">
      <h3>Preserved strengths</h3>
      <ul class="list-clean"><li>Flagship product bundle with real buyer value</li><li>Premium but restrained visual tone</li><li>Static-first delivery model</li><li>Practical copy without fake hype</li></ul>
    </article>
    <article class="info-card shell-card">
      <h3>Refactored for scale</h3>
      <ul class="list-clean"><li>Central product configs</li><li>Reusable product page structure</li><li>Central packaging and validation scripts</li><li>Repeatable launch docs and templates</li></ul>
    </article>
  </div>
</section>

<section class="section">
  <div class="section-head">
    <p class="eyebrow">Trust principles</p>
    <h2>Credibility improves when the storefront is clear about what it sells and how it works.</h2>
  </div>
  <div class="section-grid section-grid-2">
    <article class="info-card shell-card">
      <h3>Operating rules</h3>
      <ul class="list-clean">$(Render-StringList $storeConfig.trustPrinciples)</ul>
    </article>
    <article class="info-card shell-card">
      <h3>Why static-first matters</h3>
      <p>Static delivery keeps the site portable, cheaper to run, and easier to QA. That matters when the goal is repeatable launches rather than one complex stack.</p>
    </article>
  </div>
</section>
"@

Write-Page -RelativePath 'about\index.html' -Html (New-PageLayout -Title "$($storeConfig.brandName) | About" -Description 'About the reusable static storefront and product system.' -RootPrefix '../' -CurrentNav 'about' -BodyClass 'page-about' -Content $aboutContent -StoreConfig $storeConfig)

$supportEmail = [string]$storeConfig.supportEmail
$supportPrimary = if ([string]::IsNullOrWhiteSpace($supportEmail)) {
    '<span class="button primary is-disabled" aria-disabled="true">Support email not configured yet</span>'
} else {
    '<a class="button primary" href="mailto:{0}">Email support</a>' -f $supportEmail
}

$supportContent = @"
<section class="page-intro shell-card">
  <p class="eyebrow">Support and operations</p>
  <h1>Support wording should reduce uncertainty before and after launch.</h1>
  <p class="lede">Use this page to explain where checkout happens, how delivery works, and what still needs to be configured before going fully live.</p>
  <div class="cta-row">$supportPrimary<a class="button secondary" href="../products/">View products</a></div>
  <p class="micro-note">$(Escape-Html ([string]$storeConfig.supportNote))</p>
</section>

<section class="section">
  <div class="section-head">
    <p class="eyebrow">Storefront support model</p>
    <h2>What customers should understand clearly.</h2>
  </div>
  <div class="section-grid section-grid-3">
    <article class="info-card shell-card"><h3>Checkout destination</h3><p>Checkout is intended to happen through Lemon Squeezy. Links are configured centrally in product data rather than hardcoded across the site.</p></article>
    <article class="info-card shell-card"><h3>Delivery format</h3><p>Products remain static ZIP-based digital downloads that are easy to upload and easy for customers to receive.</p></article>
    <article class="info-card shell-card"><h3>Manual launch steps</h3><p>The remaining manual work is limited to uploading files, connecting checkout URLs, and publishing the generated static site.</p></article>
  </div>
</section>

<section class="section">
  <div class="section-head">
    <p class="eyebrow">Before going fully live</p>
    <h2>Use the platform configuration to finish the last operational details.</h2>
  </div>
  <div class="section-grid section-grid-2">
    <article class="info-card shell-card">
      <h3>Update these centrally</h3>
      <ul class="list-clean"><li>Support email in <code>site/config/storefront.json</code></li><li>Checkout URLs in each <code>product.json</code> file</li><li>Pricing or positioning changes in the same config files</li></ul>
    </article>
    <article class="info-card shell-card">
      <h3>Then rebuild</h3>
      <ul class="list-clean"><li>Run <code>scripts/build_storefront.ps1</code></li><li>Run <code>scripts/build_zip.ps1</code></li><li>Run <code>scripts/validate.ps1</code></li><li>Upload <code>dist/site-ready</code> and the generated product ZIPs</li></ul>
    </article>
  </div>
</section>
"@

Write-Page -RelativePath 'support\index.html' -Html (New-PageLayout -Title "$($storeConfig.brandName) | Support" -Description 'Support model, checkout handling, and launch operations for the static storefront.' -RootPrefix '../' -CurrentNav 'support' -BodyClass 'page-support' -Content $supportContent -StoreConfig $storeConfig)

Write-Host "Storefront build complete"
Write-Host "Output: $siteReadyDir"






