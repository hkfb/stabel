# stabel

Reusable container images and Compose stacks for self-hosted services, AI/LLM
workloads, and development environments.

`stabel` combines the former `homelab_compose` and `llm-lab` repositories into
one Compose stack. Services are grouped by purpose:

```text
platform/    Traefik, Forgejo, Homepage
data/        PostgreSQL, Redis, Qdrant, Kafka, MongoDB
home/        Home Assistant, Wyoming voice services, ESPHome, Frigate, Zigbee2MQTT
automation/  n8n, Evolution API
ai/          Ollama, Open WebUI, Whisper, Crawl4AI, SearXNG, agentbox
dev/         devbox and OpenCode
```

The root `compose.yaml` only includes service files; each service keeps its own
`compose.yaml` under its domain directory.

## Quick start

```shell
cp example/env.example .env
cp example/compose.override.yaml .
# edit .env and compose.override.yaml for your host
docker compose up -d
```

Start optional services with profiles, for example:

```shell
docker compose --profile qdrant --profile searxng up -d
docker compose --profile whisper-gpu up -d
docker compose run --rm opencode-tui
```

## Default stack and profiles

The default stack includes Traefik, Forgejo, Homepage, PostgreSQL, Redis, Home
Assistant, Wyoming Whisper/OpenWakeWord, ESPHome, Frigate, Zigbee2MQTT, n8n,
Ollama, Open WebUI, agentbox, HAM, devbox, OpenCode Server, and OpenCode TUI.

Optional profiles: `qdrant`, `kafka`, `mongodb`, `evolution`, `whisper`,
`whisper-gpu`, `crawl4ai-amd64`, `crawl4ai-arm64`, `searxng`, and `n8n-uv`.

## Development images

The devbox image is `stabel/devbox:latest`, built from `dev/devbox`. OpenCode
builds use the local devbox Compose service as a named build context, replacing
the former remote Git-pinned base. This requires Docker Compose 2.34 or newer
with BuildKit.

The agentbox image and HAM service live under `ai/agentbox`.

See `dev/devbox/README.md`, `dev/opencode/README.md`, and
`ai/agentbox/README.md` for usage details.

## Volumes and migration

This stack starts with a fresh set of default Compose volumes named `stabel_*`.
It does not reference the former `homelab_compose` or `llm-lab` volumes. Old
volumes are left untouched as a backup; copy any data you need into the new
stack deliberately.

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
