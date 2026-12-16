# OpenCode

[OpenCode](https://github.com/sst/opencode) TUI and server images, built on the
devbox image from `hkfb/homelab_compose`. Compose builds the devbox from a
pinned Git revision via the build-only `devbox-base` service and passes it to
the OpenCode builds as a named context; no profile or local base image is
required. Requires Docker Compose 2.40.3 or newer with BuildKit; Compose 2.32.4
incorrectly resolves the `service:` build context as a filesystem path. Network
access to GitHub is needed while building. Image builds were not run locally.

## Build and run

Run these commands from the `llm-lab` root. Target the OpenCode services
explicitly; Compose builds `devbox-base` automatically as a build dependency:

```bash
docker compose build opencode-tui opencode-server
docker compose up -d opencode-server
docker compose run --rm opencode-tui
```

A plain `docker compose up` with no service arguments also includes
`devbox-base`, which exits immediately (`command: ["true"]`) and is otherwise
unused at runtime.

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

Any external Compose include pinned to an older `llm-lab` revision must be
updated separately to use this build.
