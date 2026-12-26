# agentbox

Multi-harness agent image built on the local `stabel/devbox:latest` image.
Includes OpenCode, Claude Code, Hermes Agent, the AGRO CLI, HyperFrames, Open
Terminal, and local Kokoro TTS through `agent-voice`, with FFmpeg for media
processing. HAM (Harness Asset Manager) and Open Terminal run as separate
Traefik-routed services and share the agent home volume.

Build `devbox` first, because `agentbox` uses `stabel/devbox:latest` as a
named `docker-image://` build context:

```bash
docker compose --profile dev build devbox
docker compose --profile ai build agentbox ham
docker compose --profile ai up -d agentbox ham open-terminal
```

Run an agent CLI or shell inside the container:

```bash
docker compose exec agentbox opencode
docker compose exec agentbox claude
docker compose exec agentbox hermes --tui
docker compose exec agentbox bash
```

## Local launchers

Source `ai/agentbox/env.sh` in Bash or Zsh to make the launcher functions
available. From a project directory, for example:

```bash
source /path/to/stabel/ai/agentbox/env.sh
opencode
opencode-run --version
ham --help
agentbox
agentbox git status
agentbox-run git status
```

`agentbox` and `opencode` execute in `/home/agentbox/workspace` in the running `agentbox`
service. Start it first and bind-mount your project directory at that path
in `compose.override.yaml` (see the example). These commands do not select a
workspace from the current host directory or `AGENTBOX_WORKSPACE`. Changing a
service's mounts requires recreating that service.

`agentbox-run` and `opencode-run` instead start a temporary privileged container,
mount that directory at `/home/agentbox/workspace`, and start Docker-in-Docker before running
the command. Starting Docker may fail if the host disallows privileged
containers. Privileged containers have extensive host access; use these commands
only with trusted workloads. `ham` continues to run a one-off HAM container.
All share the `agentbox_home` volume.

The executable scripts provide the same commands without sourcing `env.sh`:

```bash
AGENTBOX_WORKSPACE=/path/to/project /path/to/stabel/ai/agentbox/opencode.sh
/path/to/stabel/ai/agentbox/ham.sh --help
/path/to/stabel/ai/agentbox/agentbox.sh
/path/to/stabel/ai/agentbox/agentbox.sh git status
bash /path/to/stabel/ai/agentbox/opencode-run.sh
bash /path/to/stabel/ai/agentbox/agentbox-run.sh git status
```

Build arguments and defaults:

| Argument | Default | Notes |
| --- | --- | --- |
| `OPENCODE_VERSION` | `2` | npm major version |
| `CLAUDE_CODE_VERSION` | `2` | npm major version |
| `AGRO_VERSION` | `0` | npm major version; AGRO is pre-1.0 |
| `HYPERFRAMES_VERSION` | `0` | npm major version; HyperFrames is pre-1.0 |
| `AGENT_VOICE_VERSION` | `0.10.0` | PyPI version; installs Kokoro TTS with the int8 model |
| `OPEN_TERMINAL_VERSION` | `0.19.4` | PyPI version; installed with `uv tool install` |
| `HERMES_VERSION` | `1.0.6` | Hermes release tag; installed non-interactively without bundled browser/computer-use |
| `HAM_VERSION` | `0.7.3` | HAM release version; installer requires full `X.Y.Z` |

Override a version when building:

```bash
docker compose build --build-arg AGRO_VERSION=0.52 agentbox
```

## Services and shared state

The services run as `node`, use `HOME=/home/agentbox`, and mount the named
`agentbox_home` volume at `/home/agentbox`:

- `agentbox` idles with `sleep infinity` and contains the agent CLIs.
- `ham` runs `ham serve` on port `8000`; the example override routes it through
  Traefik as `ham.example.com`.
- `open-terminal` runs the Open Terminal API on port `8000`; the example
  override routes it through Traefik as `open-terminal.example.com`.

`open-terminal` also shares the workspace mounted at
`/home/agentbox/workspace` and the read-only service config directories under
`/home/agentbox/stack-config`. It does not mount the Docker socket by default.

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

## Open Terminal

Open Terminal exposes a command and file API from the agentbox image. Set
`OPEN_TERMINAL_API_KEY` in `.env` and start the `ai` profile:

```bash
openssl rand -hex 32
docker compose --profile ai build agentbox
docker compose --profile ai up -d agentbox ham open-terminal
```

Open Terminal starts in `/home/agentbox/workspace`, uses `/home/agentbox` as
its file-browser root, enables the virtual XFCE desktop, and runs Chromium with
its sandbox enabled. It is routed as `http://open-terminal` or
`https://open-terminal.example.com` with the example override.

The API key grants command and file access. Use TLS before exposing the route.
Do not add the Docker socket unless terminal users should control the host
Docker daemon. Because Open Terminal shares `agentbox_home` with the example's
privileged agentbox service, it can read and modify the same workspace and
harness credentials even without its own Docker access.

## Service config access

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

## Media and TTS

`ffmpeg` and `ffprobe` are installed for video, audio, and image processing.

Blender and a pinned [img2threejs](https://github.com/img2threejs/img2threejs)
source checkout are available in the agentbox image. See
`/opt/img2threejs/SKILL.md` for its workflow and prerequisites; the checkout is
not an installed skill. Do not send reference images or renders to external
services without authorization.

Kokoro TTS is provided by the `agent-voice` CLI. The int8 Kokoro-82M model and
voices are baked into `/opt/agent-voice-models` and selected with
`AGENT_VOICE_MODEL_DIR`. Recordings and configuration default to the writable
home volume under `/home/agentbox/.local/share/agent-voice`:

```bash
docker compose exec agentbox agent-voice speak "Build finished." -f mp3 -o /home/agentbox/workspace/build-finished.mp3
docker compose exec agentbox agent-voice doctor
```

HyperFrames renders HTML compositions with the Node 24, Chromium, and FFmpeg
already present in the image. `HYPERFRAMES_BROWSER_PATH` points at
`/usr/bin/chromium`; no separate headless shell is baked. Update checks and
telemetry are disabled with `HYPERFRAMES_NO_UPDATE_CHECK` and
`HYPERFRAMES_NO_TELEMETRY`. Use `docker compose exec agentbox hyperframes
--help` for available commands.

## Intel/AMD 3D acceleration

The image includes Mesa OpenGL and EGL drivers. To use the host GPU, enable the
optional `devices` and `group_add` entries in the agentbox section of your root
`compose.override.yaml` (see `example/compose.override.yaml`). Select the host's
render node, which may not be `renderD128`, and replace the example group with
its numeric GID:

```bash
ls -l /dev/dri/renderD*
stat -c '%g' /dev/dri/renderD128
docker compose build agentbox
docker compose up -d agentbox
docker compose exec -e EGL_PLATFORM=surfaceless agentbox eglinfo -B
```

The host needs a working Intel or AMD graphics driver. Check the EGL renderer
in the output: `llvmpipe` indicates software rendering, not GPU acceleration.
Device access enables GPU rendering but individual applications may need their
own GPU settings. For example, headless Chromium can be launched with these
arguments to use Mesa's Vulkan backend:

```text
--enable-gpu --use-angle=vulkan --enable-features=Vulkan --ignore-gpu-blocklist
```

Pass the arguments through your application's Chromium launch options. Verify
the actual WebGL renderer for your GPU and workload; these flags bypass
Chromium's GPU blocklist. The device mapping is optional and does not affect
hosts without a GPU.

## Authentication

Do not bake credentials into the image. Pass provider credentials through the
environment or mount existing config into the persistent home volume, for
example `ANTHROPIC_API_KEY` or `CLAUDE_CODE_OAUTH_TOKEN` for Claude Code.

## AGRO and Docker

AGRO needs access to a Docker daemon to create sandboxes. The example override
enables Docker-in-Docker for `agentbox` with `start-dind` and privileged mode,
matching `devbox`. The `*-run` commands always start their own Docker-in-Docker
daemon. Mounting the host `/var/run/docker.sock` is an alternative for the
service,
but grants the container control of the host Docker daemon.

Verify the installed agent CLIs and media tools:

```bash
docker compose run --rm agentbox smoke
```
