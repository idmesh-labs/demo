# idmesh-demo

A small, real multi-authority mesh with fake users, used for development and
end-to-end tests.

**Status: Phase 1 skeleton.** Compose starts three authorities, the console,
Mailpit and an SMS sink. The authority HTTP API does not exist yet, so no login
can complete until Phase 4.

## Topology

```
auth-corp     idm:s1.demo    http://localhost:8082
auth-partner  idm:s2.demo    http://localhost:8083
auth-lab      idm:s3.demo    http://localhost:8084
console                      http://localhost:8081
mailpit                      http://localhost:8025  (SMTP on 1025)
sms-sink                     http://localhost:8090
```

Services address each other by service name and port on one Docker network,
mirroring an internal IP-only network.

## Run

```sh
docker compose up --build
docker compose down -v      # reset all data
```

## Fake users

See [seed/users.json](seed/users.json). Passwords and OTP secrets there are
deliberately fake.

| User | Home | Methods |
| --- | --- | --- |
| `admin@corp.demo` | auth-corp | password + TOTP |
| `alice@corp.demo` | auth-corp | password + email OTP, linked to `alice@s2.demo` |
| `bob@corp.demo` | auth-corp | passkey, MFA required |
| `alice@partner.demo` | auth-partner | magic link |
| `carol@lab.demo` | auth-lab | password, offline scenario |

## Scenarios

1. SSO between systems through a home authority.
2. Account link between two authorities (both signatures).
3. Revocation pushed to peers.
4. Offline authority: local login keeps working, remote acceptance degrades by
   `max_staleness`.
5. Pull recovery after a dropped WebSocket push.
6. IP-only addressing (planned profile).
7. Relay between NATed nodes (later phase).

## Notes

- Demo mode (`IDMESH_DEMO=true`) prints one-time codes to the logs and must
  never be used in production.
- Fake keys and certificates are generated at startup and are not secrets.
