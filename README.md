# stabel

Reusable container images and Compose stacks for self-hosted services, AI/LLM
workloads, and development environments.

`stabel` combines the former `homelab_compose` and `llm-lab` repositories into
one Compose stack. Services are grouped by purpose:

```text
platform/    Traefik, Forgejo, Homepage, Arcane, volume console
data/        PostgreSQL, Redis, Qdrant, Kafka, MongoDB
home/        Home Assistant, Wyoming voice services, ESPHome, Frigate, Zigbee2MQTT
automation/  n8n, Evolution API
ai/          Ollama, Open WebUI, stable-diffusion.cpp, Whisper, Crawl4AI, SearXNG, agentbox
dev/         devbox
```

The root `compose.yaml` only includes service files; each service keeps its own
`compose.yaml` under its domain directory.

## Quick start

```shell
cp example/env.example .env
cp example/compose.override.yaml .

# Replace the example secrets in .env before starting
openssl rand -base64 32   # ARCANE_ENCRYPTION_KEY
openssl rand -hex 32      # OPEN_TERMINAL_API_KEY

# Edit .env and compose.override.yaml for your host. volume-console and the
# agent images use stabel/devbox:latest.
docker compose --profile dev build devbox
docker compose up -d
```

The default stack is small: Traefik, Forgejo, Homepage, PostgreSQL, Redis,
Arcane, and volume-console. Start the services you need with domain profiles:

```shell
docker compose --profile home up -d
docker compose --profile ai up -d
docker compose --profile automation --profile data up -d
docker compose --profile home --profile ai up -d

# Former default application set
docker compose --profile home --profile ai --profile automation --profile dev up -d
```

## Default stack and profiles

Unprofiled services always start:

`traefik`, `forgejo`, `homepage`, `postgres`, `redis`, `arcane`, and
`volume-console`.

Domain bundles:

| Profile | Services |
| --- | --- |
| `home` | Home Assistant, ESPHome, Frigate, Zigbee2MQTT, Wyoming Whisper/OpenWakeWord |
| `ai` | Ollama, Open WebUI, stable-diffusion.cpp, agentbox, HAM, Open Terminal, SearXNG |
| `automation` | n8n, Evolution API |
| `data` | Qdrant, Kafka, MongoDB |
| `dev` | devbox |

Hardware and alternative variants remain separate:

- `whisper` starts CPU Whisper; `whisper-gpu` starts NVIDIA Whisper.
- `crawl4ai-amd64` and `crawl4ai-arm64` select one Crawl4AI architecture.
- `n8n-uv` starts the local n8n-uv image instead of the normal n8n image.

The old service-specific profiles still work as aliases where the service is in
a bundle: `searxng`, `qdrant`, `kafka`, `mongodb`, and `evolution`.

Do not combine alternative profiles such as `n8n-uv` with `automation`, or
`whisper` with `whisper-gpu`: both variants would start. Avoid
`--profile '*' up -d` for the same reason. It is fine for static validation with
`--profile '*' config`.

Homepage discovers Open WebUI using Docker labels; configure DNS for its Traefik
hostname and update the example override's link for your domain. Open WebUI uses
secure authentication cookies and therefore requires HTTPS for login. Configure
TLS at your ingress before exposing it. Homepage has access to the Docker socket;
a read-only socket mount does not restrict Docker API privileges, so only run
trusted Homepage images and users.

## Stack inspector: Arcane

Arcane runs in the core stack and provides Docker container, stack, and named
volume inspection. It mounts the Docker socket, which grants control of the host
Docker daemon. Protect its route and credentials accordingly.

Set `ARCANE_ENCRYPTION_KEY` to a random value of at least 32 characters, set
`ARCANE_APP_URL` to the URL clients use, and set `ARCANE_TRUSTED_PROXIES` to the
Traefik address or network. The example environment uses the override's
`172.25.0.2` Traefik address.

Arcane generates the initial `arcane` admin password on first start:

```shell
docker compose exec arcane cat /app/data/initial-admin-password
```

Arcane's volume workspace can browse and edit named volumes. It cannot browse
host bind mounts such as the example override's Home Assistant and Frigate
directories; use the volume console for those. Stop the relevant service before
editing a live database volume.

## Agent config access

`agentbox` and `open-terminal` mount selected service data read-only:

| Service | Agent path |
| --- | --- |
| Home Assistant | `/home/agentbox/stack-config/homeassistant` |
| Frigate config | `/home/agentbox/stack-config/frigate` |
| ESPHome | `/home/agentbox/stack-config/esphome` |
| Zigbee2MQTT | `/home/agentbox/stack-config/zigbee2mqtt` |

The example override replaces the Home Assistant and Frigate mounts with the
same host directories used by those services, so agents see the live files.
ESPHome and Zigbee2MQTT use their named volumes. No standalone database, media,
model, Arcane, or other service-state volumes are mounted in agents by default.

These directories can contain secrets, including Home Assistant
`secrets.yaml`, Frigate camera credentials, and Zigbee2MQTT network keys. The
Home Assistant, Frigate, and Zigbee2MQTT volumes also contain their embedded
state databases. Read-only mounts are a guardrail, not a hard security boundary,
especially when the example agentbox configuration is privileged or has Docker
access. Do not mount credentials into agents you do not trust.

The example override includes a commented opt-in for granting agents
read-write access to one config directory.

## Human volume console

`volume-console` is an unprofiled service, so it starts with the default stack.
It runs as root from `stabel/devbox:latest` with `network_mode: none`, no routing
labels, and every named stack volume mounted read-write under `/volumes/<name>`.
Use it to edit Home Assistant or Frigate files on the host bind mounts, inspect
service configs, or open a shell with the devbox editors and database tools.

```shell
docker compose up -d volume-console
docker compose exec volume-console bash

# Or use a one-off container
docker compose run --rm volume-console bash
```

The example override replaces the Home Assistant and Frigate console mounts with
the host directories used by those services. Other volumes remain named
volumes.

Stop a service before editing its live database; editing a running database can
corrupt it. If you do not need the console, stop it with
`docker compose stop volume-console`. Because it is unprofiled, it starts again
on the next `docker compose up`.

## Open Terminal

`open-terminal` runs in the `ai` profile from the `stabel/agentbox:latest` image.
It shares `agentbox_home`, `HOME`, `HERMES_HOME`, the workspace, and the
read-only config mounts with agentbox. It does not mount the Docker socket by
default.

Set `OPEN_TERMINAL_API_KEY`; the API key grants command and file access. Open
Terminal is available at `http://open-terminal` through Traefik, or
`https://open-terminal.example.com` with the example override. Use TLS before
exposing it outside a trusted network. The service disables the virtual desktop
and runs Chromium with its sandbox disabled for container compatibility.

```shell
docker compose --profile ai build agentbox
docker compose --profile ai up -d agentbox ham open-terminal
```

## Development images

The devbox image is `stabel/devbox:latest`, built from `dev/devbox`. Build it
before agentbox, which includes OpenCode.

The agentbox image, HAM, and Open Terminal services live under `ai/agentbox`.

See `dev/devbox/README.md` and `ai/agentbox/README.md` for usage details.

The `proxy` service and `agent-devbox` are intentionally not included. Traefik
is the ingress service.

## Licensing

`stabel` combines work from `homelab_compose` (MIT, Copyright (c) Håvard
Bjerke) and `llm-lab` (GPL-2.0-or-later, Copyright (C) Jesús Palencia and
Ernesto Crespo). The combined repository is distributed under
GPL-2.0-or-later. The original MIT notice is preserved in `LICENSES/MIT.txt`;
the GPL license and upstream attribution are in `LICENSE`, `COPYING`, and
`AUTHORS`. Imported upstream documentation is under `docs/upstream/`.

## Development

See `AGENTS.md` for repository conventions and static validation commands.
