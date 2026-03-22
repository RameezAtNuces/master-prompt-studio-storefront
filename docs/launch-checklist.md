# Launch Checklist

## Product prep

- confirm `product.json` has final name, pricing, positioning, and FAQ
- confirm the product page reads cleanly on desktop and mobile
- confirm related products and bundle logic make sense
- confirm the product status is correct: `live` or `planned`

## Delivery prep

- confirm the `delivery/` folder exists for live products
- confirm the ZIP builds successfully in `dist/product-zips/`
- confirm the buyer docs inside the delivery folder are complete
- confirm all sample copy inside the paid product is intentional

## Storefront prep

- run `scripts/build_zip.ps1`
- run `scripts/validate.ps1`
- review `dist/site-ready/index.html`
- review the flagship product page
- review the products index and bundle page
- confirm no fake links or fake social proof appear

## Listing prep

- upload the correct ZIP from `dist/product-zips/`
- upload the correct images from `dist/listing-assets/`
- paste marketplace copy from the relevant docs
- connect the real Lemon Squeezy checkout URL in the matching `product.json`

## Publishing prep

- upload `dist/site-ready/` to GitHub Pages
- test the live site
- click every CTA once after publishing
