<img src="hemocortex.com.svg" width="64" height="64" alt="">

# Hemocortex.com

[Hemocortex.com](https://hemocortex.com/) is a statically generated [Vampiric Web](https://github.com/VampiricHQ/web) application. Blood renders the landing page, documentation, comparison tables, progress history, blog and brand kit. Hemocortex supplies published posts and their related images at build time. The Cloudflare Worker serves the public files without a running database.

## Build the checked-in edition

Use Blood 0.0.24 and [Vamp CLI](https://vampiric.dev/cli/#install) on Linux x64. To match the deployment, use the [v0.0.8 archive](https://github.com/VampiricHQ/cli/releases/tag/v0.0.8). From the repository root run

```sh
cd site
blood pkg fetch --frozen
blood check --frozen
blood lint
blood test
blood test --engine native
vamp build --release
```

The default build inserts the [checked-in posts](site/app/pages/blog.blood) into a disposable embedded database, orders them with SQL, and removes the database. [The exporter](site/main.blood) turns the result into one page per published slug, including entries in the blog index, homepage and sitemap. A failed build retains the last successful output. Serve `site/dist/` as the HTTP root to preview it.

## Write a post in Studio

This site uses `content/blog.hcx` for local editing. Pass that path explicitly to Studio and the build command. New Vamp projects default to `storage/databases/development.hcx`. In `site/` run the first three commands **once** for a new authoring database. The seed refuses an existing file. Skip them to reopen an existing edition.

```sh
mkdir -p content tmp
blood build hemosite.editor.main -o tmp/seed
tmp/seed content/blog.hcx
vamp db studio --database content/blog.hcx
```

1. Open **Assets** in Studio. Upload a PNG, JPEG or WebP of at most 512 KiB. Studio stores the bytes in `studio_assets` alongside the posts.
2. Insert a row in `posts`. Use a lowercase URL slug such as `winter-notes`, an ISO day such as `2026-12-30`, a category, title, summary and plain-text body. Each nonempty line becomes an escaped paragraph. Optional sources use HTTPS. Lower positions sort first within one day.
3. Set `cover_id` to the uploaded image using the reference picker and write its description in `cover_alt`. Leave the reference null to omit the cover. Set `published` to `1` when ready. Review and save the changes.
4. To generate while editing, copy the **native** address from **Connect** and substitute its port below. Alternatively, stop Studio with Ctrl+C before reading the closed file.

```sh
vamp build --release --database hc://127.0.0.1:4949
# Or, after closing Studio
vamp build --release --database content/blog.hcx
```

Use one explicit source for a Studio edition. Omitting `--database` rebuilds the checked-in edition, even when a local database exists. Keep `content/blog.hcx` and `content/blog.hcx.head/` together. Back them up with the owner closed. They are ignored by Git. Move approved editorial changes into the checked-in edition separately if a clean checkout must reproduce them.

### Add an ordered gallery

Newly seeded databases include `post_images`. Earlier editions still build with covers alone. To enable galleries in an older edition, stop Studio and back up both the journal and its companion directory. From `site/`, run the following once.

```sh
mkdir -p tmp
blood build --frozen hemosite.editor.main -o tmp/seed
tmp/seed --add-post-images content/blog.hcx
vamp db studio --database content/blog.hcx
```

The migration adds the link table in a transaction. Repeating it preserves existing posts, assets and links. Builds never run the migration.

1. Save the post and upload each image in **Assets**.
2. Insert a row in `post_images` for each attachment. Let the database assign `id`. Pick a saved post in `post_slug` and an uploaded image in `asset_id`. Describe it in `alt` and set an integer `position`.
3. Review and save the rows. Rebuild with the same `--database` source as above and check the article in `dist/blog/`.

The cover appears before the text. Additional images follow the text in ascending `position`, then `id` order. An image appears once per article, with the cover taking precedence over any repeated link. Several articles can reuse one asset with different descriptions. Removing a link or deleting a post keeps the original asset. Delete it in **Assets** after removing all references.

[The exporter](site/images.blood) reads published posts and their linked images under one read-only snapshot. It validates one image at a time against its type and SHA-256 digest and writes each once under `dist/media/`. Upload names never determine output paths. Draft links and unused uploads stay private.

An MCP client can run `vamp db studio --mcp --database hc://127.0.0.1:4949` against the open server. For a closed database use its absolute file path. The [Studio guide](https://github.com/VampiricHQ/hemocortex/tree/main/studio) covers the local tools. Keep Studio and the unauthenticated native database on a trusted loopback interface. Never publish either listener.

## Update the evidence

[The benchmark view](site/app/pages/benchmarks.blood) renders the two checked-in CSVs. They are exact copies of the [final two profiles at 5f4d0c5](https://github.com/VampiricHQ/hemocortex/tree/5f4d0c5584ec73ae72dbf42a746f4ca279e0fad1/bench/commits/sync). Refresh `confirm/summary.csv` and `small/summary.csv` together, keep the pilot separate and review the methodology, regression notes and [expected measurements](site/test/publication_tests.blood). The parser uses pooled observations from pair zero.

The [framework subset](site/framework/vamp_web/) includes routing, response, locale, metadata, assets, static site and static media modules from [Vampiric Web 0.0.8 at 97c4bcb](https://github.com/VampiricHQ/web/tree/97c4bcbab65f47b64fc49d7e38f083c2c1d92396/framework/web). The [license](site/framework/vamp_web/LICENSE), [module digests](site/vamp-web.lock.json) and Blood package lock travel with the site.

## Brand kit

Open [the download page](https://hemocortex.com/brand/) to preview or save the [logo, mark and app icon](public/brand/logo/) and [wallpapers](public/brand/wallpaper/). The homepage features Sanctum, a server hall lit by a rose window. The [Vampiric Omarchy theme](https://github.com/VampiricHQ/omarchy/tree/main/motion) supplies Sanctum and The Vault. The [Blood renderer](tools/archive/README.md) builds The Archive.

The Keep mark places a pink Blood drop in a Gothic arch beneath the cyan North Star. In the four-second Beacon animation the drop falls, the two tower windows light in turn and the star spins. The app icon places Keep on a Night tile.

Browser and touch icons use the transparent Keep mark. To refresh them from the repository root with librsvg and ImageMagick, run

```sh
cp public/brand/logo/mark.svg public/favicon.svg
for size in 16 32 48 180 512; do
  rsvg-convert -w "$size" -h "$size" public/favicon.svg -o "public/brand/logo/icon-$size.png"
done
magick public/brand/logo/icon-{48,32,16}.png public/favicon.ico
```

Leave a quarter of the castle's width clear on each side. Use the full logo at 150 px or wider, the standalone mark from 32 px and the [favicon](public/favicon.svg) for browser tabs. The logo uses outlined Dank Mono Bold. Metadata uses the local font with a monospace fallback. No font files are distributed.

The [Vampiric guide](https://github.com/VampiricHQ/vampiric.dev/tree/main/brand) supplies the palette and visual conventions. Keep the [Vampiric Icons notices](public/icons/NOTICES.txt) with the interface icons, including the Tabler GitHub drawing.

The homepage and brand kit start with still artwork. [The motion script](public/motion.js) loads the lightweight video and animated SVGs unless the browser requests reduced motion or data saving. The play and pause button controls the whole page. The animated SVGs also respect reduced motion when embedded elsewhere.

Serve `site/dist/` over HTTP to test the download links. When opening pages directly from disk, browsers may open the files in a tab instead. To package the artwork, previews and wallpaper sources for offline use, run the following from the repository root.

```sh
mkdir -p dist
zip -FSr dist/hemocortex-brand.zip public/brand public/icons public/favicon.svg public/favicon.ico tools/archive README.md hemocortex.com.svg
```

## Preview and deploy

The site uses Cloudflare Workers static assets. Serve `site/dist/` locally after a verified build. The deployment below was prepared with the Cloudflare CLI 1.1.0. From this repository root, prepare an assets-only build and check both hostnames.

```sh
cf deploy site/dist --dry-run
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

Every push to `main`, including a merged pull request, runs [Deploy website](.github/workflows/deploy.yml). GitHub Actions builds [hemocortex.com](https://hemocortex.com/), checks the deployment with a dry run, uploads a version to `hemocortex-site` and switches traffic to it. It checks both the root and `www` addresses. Cloudflare manages the domain assignments separately.

To redeploy, run **Deploy website** on `main` in GitHub Actions. The workflow uses the repository variable `CLOUDFLARE_ACCOUNT_ID` and secret `CLOUDFLARE_API_TOKEN`. To roll back, restore the previous version in Cloudflare and revert the change on `main`.

## Update the framework

From `site/`, use `vamp web update --dry-run` to review the [pinned Web modules](site/vamp-web.lock.json), then `vamp web update` and the checks above. Use `--offline` with the local CLI bundle. An update never publishes the site.

## Build timing

On 30 December 2026 a new copy of this project with an empty output directory, a populated Blood compiler cache and four published records produced 10 pages and 50 files in 7.105 seconds. The next five runs took 0.763, 0.575, 0.615, 0.553 and 0.523 seconds. The median repeat run took 0.575 seconds. These are single-machine wall times for `BLOOD_JOBS=3 vamp build --release --database content/blog.hcx` on Linux, with comparison of the resulting trees outside the timer. All six outputs were byte-identical. This measures a small site and excludes Studio authoring and Cloudflare publication. There was no matched Gatsby run.
