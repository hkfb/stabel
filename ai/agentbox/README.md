# agentbox

Multi-harness agent image built on the local `stabel/devbox:latest` image.
Includes OpenCode, Claude Code, Hermes Agent, and the AGRO CLI. HAM (Harness
Asset Manager) runs as a separate Traefik-routed service from its own image
target and shares the agent home volume.

Build `devbox` first, because `agentbox` uses `stabel/devbox:latest` as a
named `docker-image://` build context:

```bash
docker compose build devbox
docker compose build agentbox ham
docker compose up -d agentbox ham
```

Run an agent CLI or shell inside the container:

```bash
docker compose exec agentbox opencode
docker compose exec agentbox claude
docker compose exec agentbox hermes --tui
docker compose exec agentbox bash
```

Build arguments and defaults:

| Argument | Default | Notes |
| --- | --- | --- |
| `OPENCODE_VERSION` | `1` | npm major version |
| `CLAUDE_CODE_VERSION` | `2` | npm major version |
| `AGRO_VERSION` | `0` | npm major version; AGRO is pre-1.0 |
| `HERMES_VERSION` | `1.0.6` | Hermes release tag; installed non-interactively without bundled browser/computer-use |
| `HAM_VERSION` | `0.7.3` | HAM release version; installer requires full `X.Y.Z` |

Override a version when building:

```bash
docker compose build --build-arg AGRO_VERSION=0.52 agentbox
```

## Services and shared state

Both services run as `node`, use `HOME=/home/agentbox`, and mount the named
`agentbox_home` volume at `/home/agentbox`:

- `agentbox` idles with `sleep infinity` and contains the agent CLIs.
- `ham` runs `ham serve` on port `8000`; the example override routes it through
  Traefik as `ham.example.com`.

HAM manages files and symlinks in the shared home volume (`~/.claude`,
`~/.config/opencode`, `~/.hermes`, and its canonical store). The harnesses read
those native paths directly, so the `ham` binary does not need to be present in
the `agentbox` image. Both services must keep the same user, `HOME`,
`HERMES_HOME`, and volume mount path, and project checkouts must be mounted at
the same path in both containers when registered as HAM projects.

Hermes keeps mutable data in `/home/agentbox/.hermes` and uses the read-only
runtime toolchain installed under `/opt/hermes-runtime`. Its browser and
computer-use tooling are skipped because devbox already provides Chromium and
Playwright.

## Authentication

Do not bake credentials into the image. Pass provider credentials through the
environment or mount existing config into the persistent home volume, for
example `ANTHROPIC_API_KEY` or `CLAUDE_CODE_OAUTH_TOKEN` for Claude Code.

## AGRO and Docker

AGRO needs access to a Docker daemon to create sandboxes. The example override
enables Docker-in-Docker for `agentbox` with `start-dind` and privileged mode,
matching `devbox`. Mounting the host `/var/run/docker.sock` is an alternative,
but grants the container control of the host Docker daemon.

Verify the installed agent CLIs:

```bash
docker compose run --rm agentbox smoke
```
