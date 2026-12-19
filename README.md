# wavelylabs.com

Static company website for WavelyLabs.

## Check and preview

Run `./tests/site-content.sh` from the repository root. The site has no build step.

Prepare a clean directory for local preview or deployment. Only the pages and their public assets belong in the upload.

```bash
site=$(mktemp -d)
mkdir "$site/assets"
cp index.html about.html privacy.html terms.html styles.css "$site/"
cp assets/{wavelylabs-logo.webp,keldura.svg,threadfold.svg,glass.webp,copper.webp,inter.woff2,Inter-OFL.txt} "$site/assets/"
```

To preview the extensionless page links locally, run `npx wrangler pages dev "$site" --port 8080` and open [localhost](http://localhost:8080/).

## Issue tracking

This repo uses Beads. See [docs/beads.md](docs/beads.md).

## Deploy to Cloudflare Pages

Run the following from the same shell with the prepared directory and the verified revision of main.

```bash
npx wrangler pages deploy "$site" --project-name wavelylabs --branch main
```
