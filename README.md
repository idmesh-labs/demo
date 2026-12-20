# idmesh-demo

A small, real multi-authority mesh with fake users, used for development and
end-to-end tests.

## Topology

```
auth-corp     idm:s1.demo    http://localhost:8082   admin token demo-admin-corp
auth-partner  idm:s2.demo    http://localhost:8083   admin token demo-admin-partner
auth-lab      idm:s3.demo    http://localhost:8084   admin token demo-admin-lab
console                      http://localhost:8081   (points at auth-corp)
mailpit                      http://localhost:8025   (SMTP on 1025)
sms-sink                     http://localhost:8090
```

Services address each other by service name and port on one Docker network,
mirroring an internal IP-only network.

## Run

```sh
docker compose up --build
# in another shell, after the authorities are healthy:
powershell -ExecutionPolicy Bypass -File seed/seed.ps1
```

Then open the console at http://localhost:8081 and the login page of an
authority, for example:

```
http://localhost:8082/oauth/authorize?client_id=demo-shop&redirect_uri=http%3A%2F%2Flocalhost%3A9000%2Fcallback&response_type=code&state=x&code_challenge=abc&code_challenge_method=S256
```

Reset everything:

```sh
docker compose down -v
```

## Fake users

See [seed/users.json](seed/users.json). Every password and OTP secret there is
deliberately fake (`demo-only-not-a-secret` when the JSON has none).

| User | Home | Methods |
| --- | --- | --- |
| `admin@idm:s1.demo` | auth-corp | password + TOTP |
| `alice@idm:s1.demo` | auth-corp | password + email OTP |
| `bob@idm:s1.demo` | auth-corp | passkey (planned) |
| `alice@idm:s2.demo` | auth-partner | magic link (planned) |
| `carol@idm:s3.demo` | auth-lab | password, offline scenario |

MFA and magic links are not seedable yet: those authorities features land with
the notifier and MFA-enrollment APIs.

## What works

- Three independent authorities with their own user stores and signing keys.
- Seeding users and clients through the admin API.
- Console administration against an authority.
- Password and magic-link login, consent, authorization code + PKCE, token
  refresh and revocation.
- Peer registration, peer-token issuance, federation pull and push over
  WebSocket and HTTP, and account links.
- Notifier plugins (console, SMTP, SMS gateway, webhook) and an HTTP auth
  plugin.

Docker image builds require registry access (blocked in some environments).
Once the stack is up, the flows below work.

## Scenarios

1. **SSO flow.** Start at the authorize URL above, sign in with
   `alice@idm:s1.demo`, approve consent, exchange the code for a token.
2. **Admin.** Manage users, clients and peers in the console.
3. **Peer sync.** Add `idm:s2.demo` as a peer, issue a peer token on each side,
   and let the sync worker pull and push events.
4. **Revocation.** Revoke a refresh token in one authority and confirm it is
   rejected.
5. **Independent homes.** The same username exists in three authorities with
   different FQIDs; link them through the account-link federation API.
6. **Offline.** Stop `auth-lab`; it keeps serving its own users from its
   database (cross-authority staleness policy is still being completed).

## Notes

- Demo mode (`IDMESH_DEMO=true`) enables seeded behaviour and must never be
  used in production.
- Fake keys and certificates are generated per volume at startup and are not
  secrets.
- Docker images build V from a pinned release, so the first build is slow.
