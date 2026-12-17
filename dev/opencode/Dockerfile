# syntax=docker/dockerfile:1
# The devbox context is supplied by the local dev/devbox Compose service.
# hadolint ignore=DL3006
FROM devbox

USER root

# hadolint ignore=DL3008
RUN apt-get update \
 && apt-get install -y --no-install-recommends xclip \
 && rm -rf /var/lib/apt/lists/* \
 && mkdir -p /home/opencode \
 && chown node:node /home/opencode

ENV HOME=/home/opencode \
    CONTAINERS_STORAGE_CONF=/home/node/.config/containers/storage.conf
USER node

ARG OPENCODE_VERSION=1
# hadolint ignore=DL3016
RUN npm install -g "opencode-ai@${OPENCODE_VERSION}"

WORKDIR /home/opencode
ENTRYPOINT ["opencode"]
