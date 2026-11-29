# aegra

Multi-arch (`linux/amd64`, `linux/arm64`) container image for [Aegra](https://github.com/aegra/aegra), the self-hosted LangGraph Platform alternative. Upstream publishes no official image, so this repo builds one from the PyPI release.

Image: `ghcr.io/nodadyoushutup/aegra`

| Tag | Meaning |
| --- | --- |
| `<aegra version>-<sha7>` | Immutable build of one commit of this repo. Deploy by digest. |
| `<aegra version>` | Latest build for that upstream version. |
| `latest` | Latest build on `main`. Avoid in production. |

## How it stays current

- `pyproject.toml` pins `aegra-cli==X.Y.Z` (it pins the matching `aegra-api`). `uv.lock` pins the rest.
- Renovate opens a PR when upstream releases. The PR builds both architectures and smoke-tests the image without pushing.
- Merging to `main` builds natively on amd64 and arm64 runners, pushes per-arch tags, then stitches the multi-arch manifest.

## Runtime

Requires Postgres (pgvector) and Redis. Env names verified against the image:

```
POSTGRES_HOST  POSTGRES_USER  POSTGRES_PASSWORD  POSTGRES_DB
REDIS_URL=redis://:PASSWORD@host:6379/0  REDIS_BROKER_ENABLED=true
AUTH_TYPE=noop
```

Port `2026`, health at `/health`. `aegra.json` ships with no graphs; mount your own over `/app/aegra.json` (and your graph code) or build on top of this image.
