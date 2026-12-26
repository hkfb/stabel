# syntax=docker/dockerfile:1
# hadolint ignore=DL3006
FROM devbox AS base

USER root

RUN install -d -o node -g node \
      /home/agentbox \
      /home/agentbox/.claude \
      /home/agentbox/.config \
      /home/agentbox/.config/opencode \
      /home/agentbox/.hermes \
      /home/agentbox/.agro \
      /home/agentbox/.local \
      /home/agentbox/.local/share \
      /home/agentbox/workspace

USER node

FROM base AS agentbox

ENV HOME=/home/agentbox \
    HERMES_HOME=/home/agentbox/.hermes \
    HERMES_RUNTIME_DIR=/opt/hermes-runtime \
    CONTAINERS_STORAGE_CONF=/home/node/.config/containers/storage.conf \
    DISABLE_AUTOUPDATER=1 \
    AGENT_VOICE_MODEL_DIR=/opt/agent-voice-models \
    HYPERFRAMES_BROWSER_PATH=/usr/bin/chromium \
    HYPERFRAMES_NO_UPDATE_CHECK=1 \
    HYPERFRAMES_NO_TELEMETRY=1

USER root

# hadolint ignore=DL3008
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      blender dbus-x11 ffmpeg libatomic1 libegl-mesa0 libgl1-mesa-dri mesa-utils mesa-vulkan-drivers \
      pulseaudio pulseaudio-utils scrot tigervnc-standalone-server x11-xserver-utils xclip xdotool \
      xfce4 xfce4-terminal \
 && rm -rf /var/lib/apt/lists/* \
 && install -d -o node -g node /opt/agentbox /opt/hermes-runtime /opt/agent-voice-models

# Fetch only the pinned source; do not run its installer or checkout filters.
RUN git init /opt/img2threejs \
 && git -C /opt/img2threejs remote add origin https://github.com/img2threejs/img2threejs.git \
 && git -C /opt/img2threejs fetch --depth 1 origin 6717911d843785cbd9c7f5dadc2f1730c4fc4830 \
 && git -C /opt/img2threejs -c core.hooksPath=/dev/null \
      -c filter.lfs.smudge= -c filter.lfs.process= -c filter.lfs.required=false \
      checkout --detach 6717911d843785cbd9c7f5dadc2f1730c4fc4830 \
 && git config --system --add safe.directory /opt/img2threejs

USER node

ARG OPENCODE_VERSION=2
ARG CLAUDE_CODE_VERSION=2
ARG AGRO_VERSION=0
ARG HYPERFRAMES_VERSION=0
# hadolint ignore=DL3016
RUN npm install -g \
      "@opencode/cli@${OPENCODE_VERSION}" \
      "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" \
      "@mifune/agro@${AGRO_VERSION}" \
      "hyperframes@${HYPERFRAMES_VERSION}"

ARG HERMES_VERSION=1.0.6
RUN curl -fsSL https://hermes-agent.nousresearch.com/install.sh -o /tmp/hermes-install.sh \
 && env HOME=/home/node \
      HERMES_HOME=/home/agentbox/.hermes \
      HERMES_RUNTIME_DIR=/opt/hermes-runtime \
      bash /tmp/hermes-install.sh \
        --non-interactive \
        --skip-browser \
        --skip-computer-use \
        --no-gateway-service \
        --branch "v${HERMES_VERSION}" \
        --dir /opt/agentbox/hermes \
        --hermes-home /home/agentbox/.hermes \
 && rm -f /tmp/hermes-install.sh

ARG AGENT_VOICE_VERSION=0.10.0
RUN UV_TOOL_DIR=/opt/uv/tools \
      UV_TOOL_BIN_DIR=/home/node/.local/bin \
      UV_CACHE_DIR=/tmp/uv-cache \
      uv tool install --python python3 "agent-voice==${AGENT_VOICE_VERSION}" \
 && agent-voice setup --model-id kokoro --variant int8 \
 && rm -rf /tmp/uv-cache

ARG OPEN_TERMINAL_VERSION=0.19.4
RUN UV_TOOL_DIR=/opt/uv/tools \
      UV_TOOL_BIN_DIR=/home/node/.local/bin \
      UV_CACHE_DIR=/tmp/uv-cache \
      uv tool install --python python3 "open-terminal==${OPEN_TERMINAL_VERSION}" \
 && rm -rf /tmp/uv-cache

COPY --chmod=0755 scripts/smoke.sh /usr/local/bin/smoke

WORKDIR /home/agentbox/workspace
CMD ["sleep", "infinity"]

FROM base AS ham

ENV HOME=/home/agentbox \
    HERMES_HOME=/home/agentbox/.hermes \
    CONTAINERS_STORAGE_CONF=/home/node/.config/containers/storage.conf

USER root

ARG HAM_VERSION=0.7.3
RUN curl -fsSL https://raw.githubusercontent.com/execsumo/harness-asset-manager/main/scripts/install.sh \
      -o /tmp/ham-install.sh \
 && bash /tmp/ham-install.sh \
      --version "${HAM_VERSION}" \
      --install-dir /opt/harness-asset-manager \
      --bin-dir /usr/local/bin \
 && rm -f /tmp/ham-install.sh

USER node

WORKDIR /home/agentbox
CMD ["ham", "serve", "--no-open-browser", "--host", "0.0.0.0", "--port", "8000"]
