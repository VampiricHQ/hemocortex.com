<img src="hemocortex.com.svg" width="64" height="64" alt="">

# Hemocortex.com

A static introduction to [Hemocortex](https://github.com/maplepreneur/hemocortex), a relational database written in Blood. The public site lives at [hemocortex.com](https://hemocortex.com/). Edit the files in `public/`. No application backend, database or frontend build is required.

## Brand kit

Open [the download page](public/brand/index.html) to preview or save the [logo, mark and app icon](public/brand/logo/) and [The Archive wallpapers](public/brand/wallpaper/). The [Blood renderer](tools/archive/README.md) builds the desktop, phone and web versions.

A pink blood drop surrounds three lilac database layers on Night. The animated mark pulses as the layers light up in sequence. Leave a quarter of the drop's width clear on each side. Use the full logo at 150 px or wider, the standalone mark from 32 px and [the small cut](public/favicon.svg) for browser tabs. The logo uses outlined Dank Mono Bold. Site text uses the local font with a monospace fallback. No font files are distributed.

The [Vampiric guide](https://github.com/maplepreneur/vampiric.dev/tree/f8b0d7e741d312e3db3c7ab4105ade9e029f67e1/brand) supplies the palette and visual conventions. Keep the [Vampiric Icons notices](public/icons/NOTICES.txt) with the interface icons, including the inline Tabler GitHub drawing.

Both pages start with still artwork. [The motion script](public/motion.js) loads the lightweight video and animated SVGs unless the browser requests reduced motion or data saving. The play and pause button controls the whole page. The animated SVGs also respect reduced motion when embedded elsewhere.

Serve `public/` over HTTP to test the download links. When opening pages directly from disk, browsers may open the files in a tab instead. To package the artwork, previews and wallpaper sources for offline use, run the following from the repository root.

```sh
mkdir -p dist
zip -FSr dist/hemocortex-brand.zip public tools/archive README.md hemocortex.com.svg
```

## Preview and deploy

The site uses Cloudflare Workers static assets. Serve `public/` locally or open `public/index.html`. The deployment below was prepared with the Cloudflare CLI 1.1.0. From this repository root, prepare an assets-only build and check both hostnames.

```sh
cf deploy public --dry-run
cp deployment/worker.config.json .cloudflare/output/v1/workers/default/worker.config.json
cf deploy --prebuilt --dry-run
cf workers triggers deploy --prebuilt --dry-run
```

Confirm the dry run names `hemocortex-site` with custom domains `hemocortex.com` and `www.hemocortex.com`. Then publish that exact build from the account that owns the zone.

```sh
cf deploy --prebuilt
curl --fail --head https://hemocortex.com/
curl --fail --head https://www.hemocortex.com/
```

Git pushes and deployments are separate. No credentials or account identifiers belong in this checkout.
