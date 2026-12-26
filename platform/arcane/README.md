# Arcane

Arcane runs in the default stack and provides Docker container, stack, and named
volume inspection. It mounts the Docker socket, which grants control of the host
Docker daemon. Protect its route and credentials accordingly.

## Setup

Arcane generates the initial `arcane` admin password on first start:

```shell
docker compose exec arcane cat /app/data/initial-admin-password
```

## Volume workspace

Arcane's volume workspace can browse and edit named volumes. It cannot browse
host bind mounts such as the example override's Home Assistant and Frigate
directories; use the volume console for those. Stop the relevant service before
editing a live database volume.
