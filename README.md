# Master Prompt Studio Storefront

This project is now a reusable static storefront and product system for selling digital products through GitHub Pages and Lemon Squeezy without paid hosting, custom infrastructure, or backend complexity.

The current flagship product is `Developer Portfolio Launch Kit`, and the repo is structured so future products can be added with less repeated work.

## Storefront structure

- `products/`: product folders and per-product `product.json` configs
- `products/developer-portfolio-launch-kit/delivery/`: current customer-facing files for the flagship product
- `site/config/storefront.json`: brand, trust, support, and homepage-level settings
- `shared/styles/storefront.css`: shared storefront design system
- `shared/templates/product-config.template.json`: starter template for new products
- `assets/products/`: product visuals organized by slug
- `docs/`: launch operations, copy templates, pricing, design system, and growth docs
- `scripts/`: storefront generation, packaging, validation, placeholder checks, and new-product scaffolding
- `dist/`: generated site, listing assets, catalog manifest, and product ZIPs

## Preview locally

### Rebuild everything

```powershell
cd F:\Master Prompt
powershell -ExecutionPolicy Bypass -File .\scripts\build_zip.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\validate.ps1
```

### Open the generated storefront

Open `dist/site-ready/index.html` in a browser.

Optional local server if Python is already installed:

```powershell
cd F:\Master Prompt\dist\site-ready
python -m http.server 8080
```

Then visit `http://localhost:8080/`.

## Add a new product

### Fastest path

```powershell
cd F:\Master Prompt
powershell -ExecutionPolicy Bypass -File .\scripts\new_product.ps1 -Slug new-product-slug -Name "New Product Name"
```

Then:

1. Update `products/<slug>/product.json`
2. Replace `assets/products/<slug>/card.svg`
3. Add a `delivery/` folder if the product is ready to sell
4. Run `scripts/build_zip.ps1`
5. Review the generated page in `dist/site-ready/products/<slug>/`

## Rebuild product ZIPs

Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\build_zip.ps1
```

Live products with a `delivery/` folder are packaged into `dist/product-zips/`.

## Deploy to GitHub Pages

1. Run the build.
2. Upload the contents of `dist/site-ready/` to the GitHub repository you use for Pages.
3. Enable GitHub Pages from the branch or folder you publish from.
4. Test the live URLs after publishing.

## Lemon Squeezy listing prep

Use these files when preparing a listing:

- product ZIPs: `dist/product-zips/`
- listing visuals: `dist/listing-assets/products/<slug>/`
- catalog snapshot: `dist/catalog/product-catalog.json`
- pricing, positioning, and copy templates: `docs/`

## Manual publishing steps still required

- connect the real Lemon Squeezy checkout URL in each live product's `product.json`
- add the real support email in `site/config/storefront.json`
- upload the final ZIP and visuals to Lemon Squeezy
- publish the generated static site to GitHub Pages
