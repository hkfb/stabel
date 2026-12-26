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
5. Keep shared infrastructure unprofiled. Add application services to a domain
   bundle profile (`home`, `ai`, `automation`, `data`, or `dev`), and use a
   dedicated profile for hardware-specific or mutually exclusive variants.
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
- `platform/volume-console/compose.yaml` is unprofiled and mounts every named
  stack volume read-write under `/volumes/<name>`. Add or remove mounts there
  whenever the stack's named volumes change.
- `agentbox` and `open-terminal` receive read-only config mounts only. Do not
  mount standalone database, media, model, Arcane, or general service-state
  volumes into agents by default. Secrets in config directories remain visible
  to agents.

## Development Images and Profiles

- The devbox image is `stabel/devbox:latest`, built from `dev/devbox` under the
  `dev` profile. `volume-console` also uses this image, so build it before a
  fresh default `docker compose up`.
- The agentbox image is `stabel/agentbox:latest`, built from `ai/agentbox`
  under the `ai` profile with `stabel/devbox:latest` as a `docker-image://`
  build context; build `devbox` first. Its `ham` service uses the
  `stabel/agentbox-ham:latest` image target, and `open-terminal` runs from the
  same agentbox image. All three share the `agentbox_home` volume for harness
  and workspace state.
- Default stack: `traefik`, `forgejo`, `homepage`, `postgres`, `redis`,
  `arcane`, and `volume-console`.
- Domain profiles: `home` (Home Assistant, ESPHome, Frigate, Zigbee2MQTT,
  Wyoming voice), `ai` (Ollama, Open WebUI, stable-diffusion.cpp, agentbox, HAM,
  Open Terminal, SearXNG), `automation` (n8n, Evolution API), `data` (Qdrant,
  Kafka, MongoDB), and `dev` (devbox).
- Variant profiles: `whisper` (CPU), `whisper-gpu` (NVIDIA),
  `crawl4ai-amd64`, `crawl4ai-arm64`, and `n8n-uv`. These are alternatives and
  should not be combined with the corresponding bundle or each other.
- Compatibility aliases: `searxng`, `qdrant`, `kafka`, `mongodb`, and
  `evolution`.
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
~/.cache/lintbin/docker-compose-new -f compose.yaml -f example/compose.override.yaml config --quiet
~/.cache/lintbin/hadolint dev/devbox/Dockerfile ai/agentbox/Dockerfile
~/.cache/lintbin/shellcheck -s bash dev/devbox/env.sh dev/devbox/devbox.sh
~/.cache/lintbin/shellcheck ai/agentbox/scripts/smoke.sh
~/.cache/lintbin/shellcheck -s bash ai/agentbox/env.sh ai/agentbox/agentbox.sh ai/agentbox/opencode.sh ai/agentbox/agentbox-run.sh ai/agentbox/opencode-run.sh ai/agentbox/ham.sh ai/agentbox/tests/launchers.sh
bash ai/agentbox/tests/launchers.sh
git diff --check
```

Real image builds and runtime startup require a Docker-compatible daemon.
