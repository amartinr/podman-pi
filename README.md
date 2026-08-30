# podman-pi

[pi](https://github.com/earendil-works/pi-coding-agent) coding agent container configuration.

## Requirements

- Podman 4+
- podman-compose

## Usage

```bash
cp .env.example .env
podman build -t amartinr/pi -f Containerfile .
podman-compose up -d
podman attach pi
```

## Configuration

| File | Purpose |
|---|---|
| `.env` | UID/GID used for `keep-id` (see below) |
| `Containerfile` | Image definition |
| `podman-compose.yml` | Container runtime configuration |
| `agent/settings.json` | Agent settings |
| `agent/models.json` | Model providers (secrets via environment variables) |
| `agent/AGENTS.md` | Agent instructions |
| `agent/skills/` | Agent skills |

### Volumes

| Source | Target | Type |
|---|---|---|
| `agent` | `/home/pi/.pi/agent` | named volume |
| `~/.pi/agent/settings.json` | `/home/pi/.pi/agent/settings.json` | bind mount |
| `~/.pi/agent/models.json` | `/home/pi/.pi/agent/models.json` | bind mount |
| `~/.pi/agent/AGENTS.md` | `/home/pi/.pi/agent/AGENTS.md` | bind mount |
| `~/.pi/agent/skills` | `/home/pi/.pi/agent/skills` | bind mount |
| `~/.pi/agent/extensions` | `/home/pi/.pi/agent/extensions` | bind mount |
| `${XDG_RUNTIME_DIR}/ssh-agent.socket` | `/run/user/${UID}/ssh-agent.socket` | bind mount (ro) |

### UID/GID

The `pi` user inside the image receives UID/GID 1001 (`useradd` after the base image's `node` user, UID 1000). `keep-id:uid=${UID},gid=${GID}` maps it to the host user. Values are derived from the `Containerfile`; update `.env` if the image changes.

## Security

- API keys and hosts are referenced via environment variables (`${GATEWAY_API_KEY}`, `$GATEWAY_BASE_URL`, `$HOSTNAME`).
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
