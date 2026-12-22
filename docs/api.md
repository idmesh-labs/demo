# API and ports

The demo runs the real components; this page lists what is reachable and how it
is seeded.

## Services

| Service | Host port | Internal | Purpose |
| --- | --- | --- | --- |
| console | 8081 | 8081 | Admin UI (points at auth-corp) |
| auth-corp | 8082 | 8080 | Authority `idm:s1.demo` |
| auth-partner | 8083 | 8080 | Authority `idm:s2.demo` |
| auth-lab | 8084 | 8080 | Authority `idm:s3.demo` |
| auth-corp WS | 8092 | 8081 | Federation stream |
| auth-partner WS | 8093 | 8081 | Federation stream |
| auth-lab WS | 8094 | 8081 | Federation stream |
| mailpit | 8025 / 1025 | - | Web UI / SMTP sink |
| sms-sink | 8090 | 8090 | Fake SMS gateway |

## Admin tokens

| Authority | `X-Admin-Token` |
| --- | --- |
| auth-corp | `demo-admin-corp` |
| auth-partner | `demo-admin-partner` |
| auth-lab | `demo-admin-lab` |

## Seed

`seed/seed.ps1` reads `seed/users.json` and, for each authority:

1. `POST /admin/v1/users` for every user of that home
   (`username`, `password`, `display_name`, `email`);
2. `POST /admin/v1/clients` for `demo-shop`
   (`redirect_uris: ["http://localhost:9000/callback"]`,
   `scopes: ["openid","profile","email"]`) and prints the one-time secret.

Fake users (password `demo-only-not-a-secret` unless the JSON says otherwise):

| FQID | Home |
| --- | --- |
| `admin@idm:s1.demo` | auth-corp |
| `alice@idm:s1.demo` | auth-corp |
| `bob@idm:s1.demo` | auth-corp |
| `alice@idm:s2.demo` | auth-partner |
| `carol@idm:s3.demo` | auth-lab |

## Try the login flow

```
http://localhost:8082/oauth/authorize?client_id=demo-shop
  &redirect_uri=http%3A%2F%2Flocalhost%3A9000%2Fcallback
  &response_type=code&state=x
  &code_challenge=<S256>&code_challenge_method=S256
```

Sign in, approve consent, then exchange the code at
`http://localhost:8082/oauth/token` with the PKCE verifier.

## Authority API

Every authority exposes the full [authority API](https://idmesh-labs.github.io/authority/api.html):
discovery, OAuth2, userinfo, admin, federation and the WebSocket stream.
