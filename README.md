# Hemocortex.com

A static introduction to [Hemocortex](https://github.com/maplepreneur/hemocortex), a relational database written in Blood. The public site lives at [hemocortex.com](https://hemocortex.com/). Edit the files in `public/`. There is no browser script, application backend or database server on the site.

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
