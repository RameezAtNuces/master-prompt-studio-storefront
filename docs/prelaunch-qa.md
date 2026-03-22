# Prelaunch QA

## Trust checks

- no fake testimonials
- no fake metrics
- no fake urgency
- no placeholder checkout links in generated HTML
- no unsupported claims about results

## Conversion checks

- one clear headline per page
- one clear subheadline per page
- visible price or planned price tier
- strong CTA above the fold
- clear what-is-included section
- clear buyer fit and not-fit guidance
- FAQ answers real objections
- related products and bundle logic feel intentional

## Structure checks

- homepage loads correctly
- products index loads correctly
- flagship product page loads correctly
- bundle page loads correctly
- about page loads correctly
- support page loads correctly

## Asset checks

- product card image exists
- flagship cover and preview assets exist
- listing assets are copied into `dist/listing-assets/`

## Operational checks

- `scripts/check_placeholders.ps1` passes
- `scripts/validate.ps1` passes
- flagship ZIP exists and is not empty
- `dist/catalog/product-catalog.json` is up to date
