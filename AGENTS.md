# Agent Instructions

## Project Structure

`stabel` is a single Compose stack. The root `compose.yaml` only contains
`name:` and `include:` directives; it contains no service definitions.

```text
stabel/
├── compose.yaml              # Root stack: name + includes
├── compose.common.yaml       # Shared `stabel` network
├── platform/                 # Ingress and platform services
├── data/                     # Databases and queues
├── home/                     # Home automation and media services
├── automation/               # Workflow and messaging services
├── ai/                       # Local AI and agent services
├── dev/                      # Development environments
├── example/                  # Environment and override templates
└── docs/upstream/            # Imported upstream documentation
```

Each service lives in `<domain>/<service>/compose.yaml`. A multi-service
component may live in one directory when its services are tightly coupled.

## Adding a Service

1. Create `<domain>/<service>/compose.yaml` with the service definition.
2. Use `restart: unless-stopped` (or `${restart:-unless-stopped}` where the
   existing stack uses configurable restart policies).
3. Add Traefik labels using bare service names.
4. Add the file to the root `compose.yaml` `include:` list.
5. Add optional services to the default stack unless they conflict with a
   default service; use named profiles for alternatives and opt-in extras.
6. Add environment-specific devices, host mounts, and domains to
   `example/compose.override.yaml` and variables to `example/env.example`.

## Base Configs vs. Overrides

Base service configs should be generic:

- Image/build definitions and versions
- Restart policies
- Named volumes; no host-specific bind mounts
- Traefik labels with bare hostnames

The example override contains environment-specific settings such as static IPs,
devices, bind mounts, localhost port bindings, and real domains. Users copy it
to the repository root as `compose.override.yaml` and customize it.

## Network and Volumes

- `compose.common.yaml` defines the shared bridge network named `stabel`.
- The root Compose project name is `stabel`, so default volume names are
  `stabel_*`.
- Do not add explicit `name:` overrides to named volumes.
- Services start with empty volumes; old `homelab_compose` and `llm-lab` volumes
  are not referenced.

## Development Images and Profiles

- The devbox image is `stabel/devbox:latest`, built from `dev/devbox`.
- OpenCode builds use the local `service:devbox` build context. This requires
  Docker Compose 2.34 or newer with BuildKit; do not restore remote Git pins or
  a `devbox-base` service.
- The agentbox image is `stabel/agentbox:latest`, built from `ai/agentbox`
  with `stabel/devbox:latest` as a `docker-image://` build context; build
  `devbox` first. Its `ham` service uses the `stabel/agentbox-ham:latest` image
  target and shares the `agentbox_home` volume for harness configuration.
- Default stack: `traefik`, `forgejo`, `homepage`, `postgres`, `redis`,
  `homeassistant`, `wyoming-whisper`, `wyoming-openwakeword`, `esphome`,
  `frigate`, `zigbee2mqtt`, `n8n`, `ollama`, `openwebui`, `agentbox`, `ham`,
  `devbox`, `opencode-server`, `opencode-tui`.
- Optional profiles: `qdrant`, `kafka`, `mongodb`, `evolution`, `whisper`,
  `whisper-gpu`, `crawl4ai-amd64`, `crawl4ai-arm64`, `searxng`, and
  `n8n-uv`.
- `proxy` and `agent-devbox` are not part of this repository.

## Git Conventions

- Branches: lowercase, short, descriptive (for example `traefik`,
  `zigbee2mqtt`).
- Commits: short, sentence-case, single-line summaries with no body.

## Validation

No Docker or Podman daemon is required for static checks. From the repository
root:

```shell
~/.cache/lintbin/docker-compose-new -f compose.yaml config --quiet
~/.cache/lintbin/docker-compose-new -f compose.yaml --profile '*' config --quiet
~/.cache/lintbin/hadolint dev/devbox/Dockerfile dev/opencode/Dockerfile ai/agentbox/Dockerfile
~/.cache/lintbin/shellcheck -s bash dev/devbox/env.sh dev/devbox/devbox.sh
~/.cache/lintbin/shellcheck ai/agentbox/scripts/smoke.sh
~/.cache/lintbin/shellcheck -s bash ai/agentbox/env.sh ai/agentbox/agentbox.sh ai/agentbox/opencode.sh ai/agentbox/ham.sh
git diff --check
```

Real image builds and runtime startup require a Docker-compatible daemon.
