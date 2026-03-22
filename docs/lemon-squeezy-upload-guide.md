# Lemon Squeezy Upload Guide

## What to upload for a live product

- the ZIP from `dist/product-zips/<slug>.zip`
- the relevant visuals from `dist/listing-assets/products/<slug>/`
- the product title, subtitle, and listing copy from your launch docs

## Where checkout links are managed

Checkout URLs are not hardcoded into the HTML.

They live in `products/<slug>/product.json` under `checkoutUrl`.

After adding the real Lemon Squeezy link, rebuild the storefront so the CTA becomes live on the generated product page.

## Recommended listing flow

1. Create the Lemon Squeezy product.
2. Upload the ZIP.
3. Upload listing visuals.
4. Copy final title, subtitle, and description.
5. Copy the checkout URL into the matching `product.json` file.
6. Run `scripts/build_zip.ps1` again.
7. Republish `dist/site-ready/` to GitHub Pages.

## Minimal manual step rule

Only these things should change per product launch:

- the product config
- the delivery ZIP contents
- the listing visuals
- the Lemon Squeezy checkout URL
