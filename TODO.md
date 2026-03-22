# TODO

## Audit Findings

### What currently works well

- The original flagship product already had a credible visual direction and real buyer value.
- The static delivery model was strong and worth preserving.
- The project already had packaging and validation logic, which made the operational refactor easier.
- The copy direction avoided fake hype and fake proof.

### What originally hurt trust

- Checkout links were hardcoded into a single HTML page.
- The site felt like one polished demo rather than a real storefront.
- There was no reusable support, trust, or about layer.

### What originally hurt conversion

- No homepage, product index, or bundle path
- No reusable offer ladder
- No scalable CTA system across products
- No cross-sell or related-product structure

### What originally hurt scalability

- Single hand-authored product page
- No centralized product data
- No multi-product packaging flow
- No product scaffolding helper
- Flat asset organization

### What should be preserved

- The flagship product bundle
- The strongest template visuals
- The premium but restrained visual tone
- The static-first low-cost operating model

## Refactor Phases

- [x] Inspect current repository
- [x] Document audit findings and preserve/replace decisions
- [x] Refactor into a reusable storefront architecture
- [x] Add centralized product data and shared design system
- [x] Rebuild the flagship product page inside the new storefront
- [x] Add future product pages and a bundle page
- [x] Create reusable docs, copy templates, and launch operations guidance
- [x] Add scalable scripts for storefront generation, packaging, validation, and placeholder checks
- [x] Build final dist outputs
- [x] Validate all deliverables
- [x] Write final documentation and report

## Completed Tasks

- Created a multi-page static storefront with homepage, products index, flagship product page, future product pages, bundle page, about page, and support page
- Added centralized product configs for the flagship and future planned products
- Moved the flagship delivery files into a scalable `products/` structure
- Added shared design tokens and reusable storefront components
- Added `build_storefront.ps1`, `check_placeholders.ps1`, and `new_product.ps1`
- Refactored packaging into `dist/product-zips/`, `dist/listing-assets/`, and `dist/catalog/`
- Created internal docs for product operations, launch prep, pricing, copy, design, and roadmap
- Rebuilt and validated the full dist output successfully

## Remaining Improvements

- add a real support email to `site/config/storefront.json`
- add the real Lemon Squeezy checkout URL to the flagship product config
- replace planned-product placeholder card visuals with final product-specific preview assets as those products get built
