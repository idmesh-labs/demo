# demo documentation

A small, real multi-authority mesh with fake users for development and
end-to-end tests.

- [API and ports](api.md) - what the demo exposes and how it is seeded
- [Repository README](https://github.com/idmesh-labs/demo/blob/main/README.md) -
  topology, run, scenarios
- [`docker-compose.yml`](https://github.com/idmesh-labs/demo/blob/main/docker-compose.yml) -
  three authorities, console, Mailpit, SMS sink
- [`seed/users.json`](https://github.com/idmesh-labs/demo/blob/main/seed/users.json) -
  fake users
- [`seed/seed.ps1`](https://github.com/idmesh-labs/demo/blob/main/seed/seed.ps1) -
  creates users and clients through the admin API

## Run

```sh
docker compose up --build
powershell -ExecutionPolicy Bypass -File seed/seed.ps1
```

Console: <http://localhost:8081> · authorities: 8082-8084 · WS: 8092-8094 ·
Mailpit: 8025 · SMS sink: 8090. Reset with `docker compose down -v`.

## What is validated

The three authorities and the console were started from the built Docker images
and seeded successfully; the console showed the created users and clients. The
mail and SMS services need base images from a registry, so they were not started
in the offline environment.

## Family

Components: [authority](https://idmesh-labs.github.io/authority/) ·
[console](https://idmesh-labs.github.io/console/) ·
Docs: [idmesh](https://idmesh-labs.github.io/idmesh/).
