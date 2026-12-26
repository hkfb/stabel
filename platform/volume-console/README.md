# volume-console

`volume-console` is an unprofiled service, so it starts with the default stack.
It runs as root from `stabel/devbox:latest` with `network_mode: none`, no routing
labels, and every named stack volume mounted read-write under `/volumes/<name>`.
Use it to edit Home Assistant or Frigate files on the host bind mounts, inspect
service configs, or open a shell with the devbox editors and database tools.

Build `devbox` before the first default `docker compose up`:

```shell
docker compose --profile dev build devbox
```

## Usage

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
