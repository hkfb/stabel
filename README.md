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
# edit .env and compose.override.yaml for your host

# build the shared devbox image used by volume-console
docker compose --profile dev build devbox
docker compose up -d
```

Start optional services with profiles, for example:

```shell
docker compose --profile qdrant --profile searxng up -d
docker compose --profile whisper-gpu up -d
```

## Default stack and profiles

The default stack includes Traefik, Forgejo, Homepage, PostgreSQL, Redis, Arcane,
and volume-console.

Domain profiles:

| Profile | Services |
| --- | --- |
| `home` | Home Assistant, ESPHome, Frigate, Zigbee2MQTT, Wyoming Whisper/OpenWakeWord |
| `ai` | Ollama, Open WebUI, stable-diffusion.cpp, agentbox, HAM, Open Terminal, SearXNG |
| `automation` | n8n, Evolution API |
| `data` | Qdrant, Kafka, MongoDB |
| `dev` | devbox |

The old service-specific profiles still work as aliases where the service is in
a bundle: `searxng`, `qdrant`, `kafka`, `mongodb`, and `evolution`.

Homepage discovers Open WebUI using Docker labels; configure DNS for its Traefik
hostname and update the example override's link for your domain. Open WebUI uses
secure authentication cookies and therefore requires HTTPS for login. Configure
TLS at your ingress before exposing it. Homepage has access to the Docker socket;
a read-only socket mount does not restrict Docker API privileges, so only run
trusted Homepage images and users.

## Development images

The devbox image is `stabel/devbox:latest`, built from `dev/devbox`. Build it
before agentbox, which includes OpenCode, and before the first default
`docker compose up`, because `volume-console` uses it.

The agentbox image, HAM, and Open Terminal services live under `ai/agentbox`.

See `dev/devbox/README.md`, `ai/agentbox/README.md`,
`platform/arcane/README.md`, and `platform/volume-console/README.md` for usage
details.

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
