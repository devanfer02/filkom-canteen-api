# filkom-canteen

FILKOM canteen system for the integrated system technology class.

| Folder | What it is | Was |
|---|---|---|
| `api/` | Go + Gin web service, PostgreSQL, Redis | `filkom-canteen-api` |
| `auth/` | PHP auth service that issues the JWTs the api checks | `filkom-canteen-auth` |

Both services read the same database. `filkom-canteen-auth` is archived. Its full commit history lives here under `auth/`.

## Run locally

Needs Go, [air](https://github.com/air-verse/air), [migrate](https://github.com/golang-migrate/migrate), PHP 8 with `pdo_pgsql`, Composer and Docker.

```sh
make setup     # install deps, write the api and auth env files
make db-up     # postgres + redis
make migrate   # first run only: apply the api migrations
make dev       # api (:5700) + auth (:5701), Ctrl-C stops all
```

The dev database loads `api/internal/infra/database/pgsql/init/000000_defines.sql` on first start. The migrations need its `generate_ulid()` function and enum types.

If a local Postgres or Redis already holds 5432 or 6379, pass other ports to every command: `make setup dev DB_PORT=55432 REDIS_PORT=56379`. `make help` lists every target and port variable.

## Deploy

Pushes to `master` deploy only the service whose folder changed (`deploy-api.yml`, `deploy-auth.yml`). The VPS needs one clone of this repo at `~/wkwk/filkom-canteen`.
