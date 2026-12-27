# Development guide

How to set up, run and test KSocial locally.

## Prerequisites

| Tool | Version | Used for |
| --- | --- | --- |
| Node.js | 22+ | web apps, tooling |
| Blood | 0.0.22 (`~/.blood/bin`) | API |
| Docker | any recent | optional PostgreSQL for the schema |

Install Blood from <https://github.com/anomalyco/blood> and add it to your path:

```bash
export PATH="$HOME/.blood/bin:$PATH"
```

## Install

```bash
npm install
```

This also installs the Husky hooks (`prepare` script).

## Run

Start the API (listens on `127.0.0.1:8080`):

```bash
npm run api:build
GOOGLE_CLIENT_ID=your-client-id ./api/build/ksocial
```

Start the web app (port 5173) or the console (port 5174). Vite proxies `/v1` and `/healthz` to the API, so the session cookie is same-origin:

```bash
npm run dev:app
npm run dev:console
```

Set `API_URL` to point the proxy somewhere else. Use `localhost` or `127.0.0.1` in the browser: the session cookie is `Secure` and `__Host-` prefixed, which browsers only accept on HTTPS or loopback.

## Configuration

Names only; copy `api/.env.example` and never commit real values.

| Variable | Purpose |
| --- | --- |
| `API_PUBLIC_URL` | Public base URL, used to build OIDC redirect URIs (default `http://localhost:8080`) |
| `REGISTRATION_OPEN` | Allow email registration |
| `GOOGLE_CLIENT_ID`, `KAUTH_CLIENT_ID` | Enable a provider on the sign-in page |
| `CLOUDFLARE_ACCOUNT_ID`, `CLOUDFLARE_EMAIL_API_TOKEN`, `MAIL_FROM` | Transactional email through Cloudflare Email Sending |

The API currently reads configuration from the environment; it does not yet load `.env` files itself.

## Database

The identity schema is in `api/migrations`. To try it on a local PostgreSQL:

```bash
docker compose up -d postgres
```

The compose file applies the migrations on first start. The API does not connect to PostgreSQL yet; it uses an in-memory store, so data is lost on restart.

## Test and verify

```bash
npm run api:check     # blood check
npm run api:test      # blood test
npm run lint
npm run typecheck
npm test              # vitest for client, app, console
npm run build
npm run verify        # everything above, as run by the pre-push hook
```

If Blood is not installed, `SKIP_API=1 npm run verify` skips the API half. Bypass the hook only in emergencies with `git push --no-verify`.

## Customizing the UI

Shared UI lives in `packages/design` and follows the ktask-design glass language. Change tokens in `src/styles/tokens.css`, the accent in `glass.css` (`--cta`) and the wallpaper colors in `src/components/wallpaper.tsx`; both apps pick it up.

## Known limitations

- Blood is pre-alpha; pin the toolchain version and expect breaking changes.
- The OIDC callback returns `501` until token exchange and JWKS verification are built.
- Email verification and password reset links are not issued yet.
