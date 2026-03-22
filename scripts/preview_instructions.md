# Preview Instructions

## Rebuild the storefront and packages

```powershell
cd F:\Master Prompt
powershell -ExecutionPolicy Bypass -File .\scripts\build_zip.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\validate.ps1
```

## Preview the storefront locally

Open `dist/site-ready/index.html` in a browser after running the build.

Optional local server if Python is already available:

```powershell
cd F:\Master Prompt\dist\site-ready
python -m http.server 8080
```

Then open `http://localhost:8080/`.

## Key storefront pages

- `dist/site-ready/index.html`
- `dist/site-ready/products/index.html`
- `dist/site-ready/products/developer-portfolio-launch-kit/index.html`
- `dist/site-ready/bundles/index.html`
- `dist/site-ready/about/index.html`
- `dist/site-ready/support/index.html`

## Generated deliverables

- product ZIPs in `dist/product-zips/`
- listing assets in `dist/listing-assets/`
- product catalog manifest in `dist/catalog/product-catalog.json`
