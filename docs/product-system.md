# Product System

## Purpose

The storefront is now driven by shared structure plus per-product config files.

The goal is to make future launches mostly a content and packaging task, not a redesign task.

## Core structure

- `products/<slug>/product.json`: source of truth for product pricing, positioning, sections, and related offers
- `products/<slug>/delivery/`: optional downloadable customer files for products that are already live
- `site/config/storefront.json`: store-level brand, trust, support, and homepage settings
- `shared/styles/storefront.css`: shared visual system for every storefront page
- `shared/templates/product-config.template.json`: starter template for new products
- `scripts/build_storefront.ps1`: generates the static storefront pages
- `scripts/build_zip.ps1`: builds the storefront plus packaged ZIPs and listing assets

## Current product ladder

- Entry offer: GitHub Profile and README Kit
- Flagship: Developer Portfolio Launch Kit
- Mid-tier: Freelancer Landing Page Kit
- Career bundle: Resume + Portfolio Bundle
- Higher-ticket: Agency Starter Site Kit
- Bundle page: Career Launch Bundle

## How a product becomes launch-ready

1. Create or scaffold the product folder.
2. Fill in `product.json` with real positioning, pricing, and section content.
3. Add product visuals to `assets/products/<slug>/`.
4. Add a `delivery/` folder if the product has customer files ready.
5. Run `scripts/build_zip.ps1`.
6. Review the generated product page in `dist/site-ready/products/<slug>/`.
7. Upload the relevant ZIP and listing assets when the product is ready to sell.

## Reused page sections

All product pages can reuse these patterns:

- hero with pricing rail
- what is included
- why it saves time
- who it is for and not for
- comparison against alternatives
- FAQ
- related products

## Store-level design rule

Do not create a new visual language for every product.

Adjust the product content, product visuals, and value framing while preserving the shared storefront system.
