# OpenCode

[OpenCode](https://github.com/sst/opencode) TUI and server images, built on the
local `dev/devbox` service. Compose passes the devbox service as a named build
context; no profile or prebuilt base image is required.

Requires Docker Compose 2.34 or newer with BuildKit for `service:` build
contexts. Run commands from the repository root:

```bash
docker compose build opencode-server
docker compose up -d opencode-server
docker compose run --rm opencode-tui
```

The OpenCode version defaults to npm package major version `1`; override the
`OPENCODE_VERSION` build argument when a specific version is needed:

```bash
docker compose build --build-arg OPENCODE_VERSION=1.0.0 opencode-tui
```

Run local ACP (Agent Client Protocol) or a shell:

```bash
docker compose exec -T opencode-server opencode acp
docker compose run --rm --entrypoint /bin/bash opencode-tui
```
