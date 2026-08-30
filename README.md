# podman-pi

[Pi Coding Agent](https://github.com/earendil-works/pi-coding-agent) container configuration.

## Requirements

- Podman 4+ (rootless)
- podman-compose

## Usage

### First launch

1. Create the agent config on the host (`~/.pi/agent/`): `settings.json`, `models.json`, `AGENTS.md`, `skills/`, `extensions/`. These are bind-mounted into the container.
2. Start an SSH agent on the host and load your keys (mounted into the container read-only).

### Build

```bash
podman build -t amartinr/pi -f Containerfile .
```

The image name must match `image:` in `podman-compose.yml`.

### Run

```bash
cp .env.example .env
podman-compose run --rm -v $WORKDIR:/work pi
```

`--rm` removes the container after exit. `$WORKDIR` is the host directory mounted into the container's `/work` (the agent working directory). Exit with `exit` or `Ctrl+D`.

## Configuration

| File | Purpose |
|---|---|
| `.env` | UID/GID used for `keep-id` (see below) |
| `Containerfile` | Image definition |
| `podman-compose.yml` | Container runtime configuration |
| `agent/settings.json` | Agent settings. The `packages` field lists extensions used by the author; replace with your own |
| `agent/models.json` | Model providers (secrets via environment variables) |
| `agent/AGENTS.md` | Agent instructions |
| `agent/skills/` | Agent skills |

### Volumes

| Source | Target | Type |
|---|---|---|
| `pi_agent` | `/home/pi/.pi/agent` | named volume |
| `~/.pi/agent/settings.json` | `/home/pi/.pi/agent/settings.json` | bind mount |
| `~/.pi/agent/models.json` | `/home/pi/.pi/agent/models.json` | bind mount |
| `~/.pi/agent/AGENTS.md` | `/home/pi/.pi/agent/AGENTS.md` | bind mount |
| `~/.pi/agent/skills` | `/home/pi/.pi/agent/skills` | bind mount |
| `~/.pi/agent/extensions` | `/home/pi/.pi/agent/extensions` | bind mount |
| `${XDG_RUNTIME_DIR}/ssh-agent.socket` | `/run/user/${UID}/ssh-agent.socket` | bind mount (ro) |

### UID/GID

The `pi` user inside the image receives UID/GID 1001 (`useradd` after the base image's `node` user, UID 1000). `keep-id:uid=${UID},gid=${GID}` maps it to the host user. Values are derived from the `Containerfile`; update `.env` if the image changes.

Requires a rootless Podman environment (`keep-id` and the `$XDG_RUNTIME_DIR` SSH socket are rootless features).

## Persistence

The container is ephemeral (`--rm`); state persists only through mounted paths:

| Path | Persists in | Content |
|---|---|---|
| `/home/pi/.pi/agent` | named volume `pi_agent` (the compose volume `agent` resolves to `pi_agent` with the project prefix) | npm packages, sessions, auth, models store |
| `~/.pi/agent/*` (bind mounts) | host | settings, models, AGENTS.md, skills, extensions |
| `/work` | host via `$WORKDIR` | agent working directory |

## Security

- API key via environment variable (`${GATEWAY_API_KEY}`); `baseUrl` uses a `<gateway_base_url>` placeholder. Host header via `$HOSTNAME`.
- `.env`, `agent/auth.json`, `agent/models-store.json`, `agent/npm/`, `agent/sessions/`, `agent/extensions/` are gitignored.
- SSH agent socket is mounted read-only.

## Project Structure

```
.
├── Containerfile
├── podman-compose.yml
├── .env.example
├── .gitignore
└── agent/
    ├── settings.json
    ├── models.json
    ├── AGENTS.md
    └── skills/
```
