# Kali Revival Server

A small Cloudflare Worker starter API for a private revival development project.

## Routes

- `GET /` — server status
- `GET /health` — health check
- `POST /api/login` — login for the one configured account
- `GET /api/me` — validate a bearer token
- `POST /api/register` and `POST /api/signup` — always disabled

## Required Cloudflare Worker secrets

In **Workers & Pages → your Worker → Settings → Variables and Secrets**, add:

- `KALI_USERNAME` — set to `kali`
- `KALI_PASSWORD` — set to your chosen demo password
- `AUTH_SECRET` — a long, randomly generated secret (at least 32 random characters)

Mark all three as secrets. Do not commit passwords or tokens to this repository.

## Deploy with Cloudflare

1. Open Workers & Pages in Cloudflare.
2. Create an application and choose **Connect to Git**.
3. Select this private GitHub repository.
4. Configure the Worker entry point as `worker.js` if asked.
5. Deploy, then add the three secrets above.

This is an initial custom login API, not a complete implementation of Roblox's 2020 backend or its client-specific API contracts. Test it with your own revival client only after confirming the endpoints and response formats it expects.
