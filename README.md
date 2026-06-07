# devcontainers

Local Docker images for VS Code Dev Containers.

## Images

| Image | Local tag | Contents |
|---|---|---|
| Base | `devcontainers/base` | Debian slim, non-root user, common tools |
| Go | `devcontainers/go` | Base + Go runtime + gopls |
| Python | `devcontainers/python` | Base + Python 3 + uv |

## Building

Requires Docker and `make`.

```bash
make all      # build all images in dependency order
make base     # base image only
make go       # go image (base built first)
make python   # python image (base built first)
make clean    # remove all local images
```

## Using a devcontainer

Each language directory contains a `.devcontainer/devcontainer.json` ready to copy into a consuming repo:

```bash
cp -r go/.devcontainer /path/to/your-project/
```

Open the project in VS Code and select **Reopen in Container**. The image must be built locally first (`make go` or `make all`).

## Modifying devcontainer settings

The `devcontainer.json` files are generated — do not edit them directly. Edit the source templates instead:

| File | Purpose |
|---|---|
| `templates/base.json` | Shared mounts, extensions, and postCreateCommand |
| `templates/go.json` | Go image name and Go-specific extensions |
| `templates/python.json` | Python image name and Python-specific extensions |

After editing, regenerate and commit:

```bash
make devcontainers
git add go/.devcontainer/devcontainer.json python/.devcontainer/devcontainer.json
```

## Adding a new language

1. Create `<lang>/Dockerfile` extending `devcontainers/base`
2. Add a `make <lang>` target in `Makefile`
3. Create `templates/<lang>.json` with `name`, `image`, and any language extensions
4. Run `make devcontainers` to generate `<lang>/.devcontainer/devcontainer.json`
