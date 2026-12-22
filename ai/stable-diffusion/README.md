# stable-diffusion.cpp

Vulkan image and video generation using the upstream
[`ghcr.io/leejet/stable-diffusion.cpp:master-vulkan`](https://github.com/leejet/stable-diffusion.cpp)
image. The service runs `sd-server`, exposes the built-in Web UI and APIs on
port `1234`, and is routed by Traefik as `stable-diffusion`.

## GPU access

The Vulkan backend needs a Vulkan-capable graphics driver and access to the
host render device. The example override passes `/dev/dri` from the host. On
systems where the container user is not root, add the host's `video` or
`render` group to `group_add` and use the numeric render GID:

```yaml
    group_add:
      - "109"
```

The image uses the Vulkan backend for AMD, Intel, and NVIDIA GPUs exposed
through a Vulkan driver. Check the container logs after startup to confirm the
Vulkan device is detected.

## Models

The `stable_diffusion_models` volume is mounted at `/models` and scanned by
`sd-server`. The example override replaces it with a host bind mount at
`/home/user/stable-diffusion/models`. Put model files in category folders such
as `checkpoints/`, `diffusion_models/`, `text_encoders/`, `vae/`, and `loras/`.
See the upstream model guides for the files each model family requires.

With the named volume instead of the example bind mount, copy models into the
running service:

```bash
docker compose cp ./models/. stable-diffusion:/models/
```

Generated files are kept in the `stable_diffusion_output` volume at `/output`.
Use `docker compose logs stable-diffusion` to read server and model errors.

## Open WebUI integration

`sd-server` exposes `/sdapi/v1/` and `/v1/` APIs. To use it as an Open WebUI
image-generation backend, set `ENABLE_IMAGE_GENERATION=true`,
`IMAGE_GENERATION_ENGINE=automatic1111`, and
`AUTOMATIC1111_BASE_URL=http://stable-diffusion:1234` on the Open WebUI
service, then select a model in the Open WebUI settings.
