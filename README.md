# Hermes Suite on Unraid

Hermes Suite on Unraid packages two services into one container:

- **`hermes-agent` gateway daemon** on port **8642**
- **`hermes-workspace` web frontend** on port **3000**

The container runs both processes under `supervisord` and is designed for Unraid Community Applications (CA) template deployment.

## Included files

- `Dockerfile` - Multi-stage build for Hermes Workspace + Hermes Agent runtime
- `supervisord.conf` - Process supervision for both services
- `templates/hermes-suite.xml` - Unraid CA v2 template
- `ca_profile.xml` - Unraid CA maintainer profile
- `.github/workflows/docker-publish.yml` - GHCR publish workflow

## Runtime configuration

### Ports

- `3000/tcp` - Hermes Workspace UI
- `8642/tcp` - Hermes Agent gateway
- `9119/tcp` - Optional metrics/telemetry exposure

### Volumes

- `/opt/data` - Persistent Hermes data directory

### Environment variables

- `HERMES_PASSWORD` (**required**) - Password used by Hermes components
- `HERMES_HOME` - Set internally to `/opt/data`

## Local build/test

Build image:

```bash
docker build -t hermes-suite:local .
```

Run locally:

```bash
docker run --rm -it \
  -p 3000:3000 \
  -p 8642:8642 \
  -p 9119:9119 \
  -e HERMES_PASSWORD='change-me' \
  -v $(pwd)/data:/opt/data \
  hermes-suite:local
```

Open Hermes Workspace at `http://localhost:3000`.

## Unraid deployment

1. In Unraid, add a new template from URL:
   `https://raw.githubusercontent.com/rutri/hermes-unraid-suite/main/templates/hermes-suite.xml`
2. Set `HERMES_PASSWORD`.
3. Deploy and open WebUI from the container page.

## CA submission

Submit this repository template to Unraid Community Applications at:

- https://ca.unraid.net/submit

Ensure the template URL is publicly reachable on your default branch.
