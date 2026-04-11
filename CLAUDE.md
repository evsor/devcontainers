# CLAUDE.md

## Repository Purpose

This repo provides Docker images for VS Code Dev Containers. Each subdirectory (`base/`, `go/`, `python/`) is a self-contained unit: a `Dockerfile` that builds the image and (for language containers) a `.devcontainer/devcontainer.json` that configures the VS Code experience.

Images are published to Docker Hub as `evsoroka/devcontainers:<tag>` and are **copied into consuming repositories** — the `devcontainer.json` files are standalone and carry no runtime dependency on this repo.

## Structure

```
base/
  Dockerfile                    # Shared foundation: debian-slim, non-root user, common tools
go/
  Dockerfile                    # FROM base, adds Go runtime + gopls
  .devcontainer/
    devcontainer.json           # Self-contained; references published image by tag
python/
  Dockerfile                    # FROM base, adds Python + uv
  .devcontainer/
    devcontainer.json           # Self-contained; references published image by tag
.github/workflows/
  _build-push.yml               # Reusable workflow (called by language workflows)
  base.yml                      # Publishes base image on base-* tags
  go.yml                        # Publishes go image on go-* tags
  python.yml                    # Publishes python image on python-* tags
```

## Build & Release

Images are built and pushed **only via GitHub Actions** — never manually.

To release a new version:
1. Make changes in the relevant subdirectory
2. Push a git tag — the tag becomes the Docker image tag
3. The workflow triggers when the tag matches the language prefix **and** files changed under that path

**Tag naming convention:**

| Image | Tag pattern | Example |
|---|---|---|
| Base | `base-<semver>` | `base-1.0.0` |
| Go | `go-<semver>` | `go-2.0.0` |
| Python | `python-<semver>` | `python-1.0.0` |

Each image is versioned independently. Images are published to `$DOCKERHUB_USERNAME/$REGISTRY:<tag>`.

**Required GitHub secrets/vars:**
- `vars.DOCKERHUB_USERNAME` — Docker Hub username
- `secrets.DOCKERHUB_TOKEN` — Docker Hub access token
- `vars.REGISTRY` — registry name (`devcontainers`)

## Base Image

**`evsoroka/devcontainers:base-<version>`**

Build args: `DEBIAN_VERSION` (default: `bookworm`), `USERNAME` (default: `user`, UID/GID 1000)

Installed: `git`, `make`, `sudo`, `ca-certificates`, `openssh-client`, `bash-completion`, `jq`

Non-root user `user` has passwordless sudo. All language images extend this.

## Go Container

**`evsoroka/devcontainers:go-<version>`**

Build args: `BASE_IMAGE` (pinned base tag), `GO_VERSION` (default: `1.23.4`), `DEBIAN_VERSION`

Go is copied from the official `golang` image into the base. Adds `gopls` via apt.

`GOPATH=/go`, `/usr/local/go/bin` on PATH.

## Python Container

**`evsoroka/devcontainers:python-<version>`**

Build arg: `BASE_IMAGE` (pinned base tag)

Installs `python3`, `python3-venv`, `python-is-python3` via apt (Debian bookworm ships Python 3.11). Adds `uv` (copied from `ghcr.io/astral-sh/uv`) for package and project management. Use `uv python install <version>` inside the container for other Python versions.

## Conventions

- **Shared base** — common setup lives in `base/Dockerfile`; language Dockerfiles do `USER root` for installs, then `USER user`
- **Pinned versions** — `BASE_IMAGE`, language runtime versions, and Debian release are explicit build args in each Dockerfile
- **Self-contained devcontainer.json** — each file is complete and portable; no shared templates or generation step
- **No local push** — all image publishing goes through CI
- **One subdirectory per language** — adding a new container = new directory + Dockerfile + `.devcontainer/devcontainer.json` + CI workflow calling `_build-push.yml`
- **Base image is an implementation detail** — consuming repos only ever reference language image tags, never the base
