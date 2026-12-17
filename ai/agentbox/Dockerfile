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
      /home/agentbox/.local/share

USER node

FROM base AS agentbox

ENV HOME=/home/agentbox \
    HERMES_HOME=/home/agentbox/.hermes \
    HERMES_RUNTIME_DIR=/opt/hermes-runtime \
    CONTAINERS_STORAGE_CONF=/home/node/.config/containers/storage.conf \
    DISABLE_AUTOUPDATER=1

USER root

# hadolint ignore=DL3008
RUN apt-get update \
 && apt-get install -y --no-install-recommends libatomic1 xclip \
 && rm -rf /var/lib/apt/lists/* \
 && install -d -o node -g node /opt/hermes /opt/hermes-runtime

USER node

ARG OPENCODE_VERSION=1
ARG CLAUDE_CODE_VERSION=2
ARG AGRO_VERSION=0
# hadolint ignore=DL3016
RUN npm install -g \
      "opencode-ai@${OPENCODE_VERSION}" \
      "@anthropic-ai/claude-code@${CLAUDE_CODE_VERSION}" \
      "@mifune/agro@${AGRO_VERSION}"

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
        --dir /opt/hermes \
        --hermes-home /home/agentbox/.hermes \
 && rm -f /tmp/hermes-install.sh

COPY --chmod=0755 scripts/smoke.sh /usr/local/bin/smoke

WORKDIR /workspace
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
