# 42-devbox

A Docker development environment for 42 Singapore projects. Includes Ubuntu, GCC/G++, Clang, Make, CMake, GDB, Valgrind, and Norminette. The optional Codex image adds Node.js and OpenAI Codex CLI. The optional Claude image adds Anthropic's Claude Code CLI.

Keep this repository alongside your projects:

```text
workspace/
├── 42-devbox/
│   ├── .env
│   ├── Dockerfile
│   ├── docker-compose.yml
│   ├── install-norminette.sh
│   └── README.md
├── 42-tutor/          # Optional
├── libft/
├── minishell/
├── philosophers/
└── ...
```

Compose mounts the parent directory at `/workspace`, exposing this repository and its sibling projects. The container shell starts in `/workspace`.

Containers run as root. On Linux with rootful Docker, files created in `/workspace` by commands such as `make` or the Tutor installer may be owned by root on the host.

Run Docker and Compose commands on the host from `workspace/42-devbox` with Docker running.

## Configure

Copy the example configuration if you need local overrides. This preserves an existing `.env`:

```sh
cp -n .env.example .env
```

Compose reads `.env` automatically. Exported shell variables take precedence; omitted or empty settings use the defaults below. No `.env` file is required to run with these defaults.

```dotenv
# Host directory mounted at /workspace; relative to this repository.
WORKSPACE_DIR=..

# Optional 42 Tutor checkout path, relative to WORKSPACE_DIR.
# Tutor skills are linked into Codex and Claude Code at container startup.
# Student policy must be installed separately into each project.
TUTOR_DIR=42-tutor

# Host directory for persistent Codex and Claude state; relative to this repository.
DEVBOX_DATA_DIR=./.devbox-data

# Local Docker image names and tags.
DEV_IMAGE=42-devbox:dev
CODEX_IMAGE=42-devbox:codex
CLAUDE_IMAGE=42-devbox:claude

# Target Docker platform.
DOCKER_PLATFORM=linux/amd64

# Ubuntu base image version.
UBUNTU_VERSION=22.04

# Compiler major versions; GCC_VERSION also selects G++.
GCC_VERSION=12
CLANG_VERSION=12

# Norminette package version.
NORMINETTE_VERSION=3.3.60

# Codex image: Node.js major version and Codex CLI version.
NODE_MAJOR=22
CODEX_VERSION=0.174.0

# Claude Code release channel or exact version.
CLAUDE_VERSION=stable
```

Set `WORKSPACE_DIR` to an absolute path to mount a different workspace. Compiler versions must be available in the selected Ubuntu release. After updating versions, rebuild with the relevant command below.

Set `DEVBOX_DATA_DIR` to move agent state. Use an absolute path or a path starting with `./` or `../` relative to this repository. If you override it, use that path in the `mkdir` commands below and keep the directory outside Git.

To reuse existing state, copy the `codex/` and `claude/` folders to the new location before starting the containers.

## Run the development container

Build the image and open a shell:

```sh
docker compose run --rm --build 42-dev
```

Build a project from the mounted workspace. Replace `libft` with your project directory.

```sh
cd /workspace/libft
make
```

## Run with Codex

Create the state directory, then build the Codex image and open a shell:

```sh
mkdir -p -m 700 .devbox-data
docker compose run --rm --build 42-codex
```

Run `codex` inside the container. Configuration and credentials persist in `${DEVBOX_DATA_DIR}/codex/`, mounted at `/root/.codex` in the container.

Targeting `42-codex` explicitly enables its `codex` profile.

## Run with Claude Code

Create the state directory, then build the Claude image and open a shell:

```sh
mkdir -p -m 700 .devbox-data
docker compose run --rm --build 42-claude
```

Inside the container, change to your project directory and run `claude`. Follow the sign-in prompts on first use.

Your login, settings, and sessions persist in `${DEVBOX_DATA_DIR}/claude/`, mounted at `/claude-home` in the container.

Targeting `42-claude` explicitly enables its `claude` profile. A plain `docker compose up` starts only `42-dev`.

The image uses Anthropic's native installer and defaults to the stable release channel. Set `CLAUDE_VERSION` to pin a release. To refresh the stable release, run:

```sh
docker compose build --no-cache 42-claude
```

Updates are managed through image builds.

## Use 42 Tutor

42-devbox integrates with [42 Tutor](https://github.com/RussellFSJ/42-tutor), an optional learning toolkit for Codex and Claude Code.

42 Tutor provides guided hints, debugging workflows, peer evaluation practice, and other learning skills while keeping students responsible for their own assessed implementations.

### Set up

With the default workspace, clone the Tutor repository alongside 42-devbox:

```sh
git clone https://github.com/RussellFSJ/42-tutor.git ../42-tutor
```

The expected workspace layout is:

```text
workspace/
├── 42-devbox/
├── 42-tutor/
├── libft/
├── minishell/
└── ...
```

For a different checkout location within the mounted workspace, set `TUTOR_DIR` in `.env` to a path relative to `WORKSPACE_DIR`.

The checkout is located at `${WORKSPACE_DIR}/${TUTOR_DIR}` on the host and `/workspace/${TUTOR_DIR}` inside the containers.

### Automatic skill discovery

At startup, the Codex and Claude Code containers look for the Tutor checkout's `.agents/skills` directory.

Each valid `42-*` skill is linked individually into the corresponding agent skill directory:

- **Codex:** `$HOME/.agents/skills/`
- **Claude Code:** `$HOME/.claude/skills/`

For example, Codex will have:

```text
/root/.agents/skills/
├── 42-code-review -> /workspace/42-tutor/.agents/skills/42-code-review
├── 42-concept-explorer -> /workspace/42-tutor/.agents/skills/42-concept-explorer
├── 42-guided-debugging -> /workspace/42-tutor/.agents/skills/42-guided-debugging
├── 42-knowledge-check -> /workspace/42-tutor/.agents/skills/42-knowledge-check
├── 42-peer-evaluation -> /workspace/42-tutor/.agents/skills/42-peer-evaluation
├── 42-socratic-tutor -> /workspace/42-tutor/.agents/skills/42-socratic-tutor
├── 42-subject-analyzer -> /workspace/42-tutor/.agents/skills/42-subject-analyzer
└── 42-test-design -> /workspace/42-tutor/.agents/skills/42-test-design
```

The links point to the live Tutor checkout. Changes to skills are available without rebuilding the Docker images.

Startup preserves existing entries. If a skill with the same name already exists, the existing entry is preserved and a conflict is reported rather than overwritten.

If the Tutor checkout or skills directory is missing, 42-devbox continues to work normally without Tutor skills.

Start a fresh agent session if a running session does not recognise a newly added or modified skill.

### Install student policy

Tutor skills and student policy have different installation scopes:

- **Skills:** Made available globally within the agent container.
- **Student policy:** Installed into individual project repositories.

To install the student policy, run the Tutor installer from the mounted workspace:

```sh
cd /workspace/42-tutor

# Install for Codex
sh install.sh --policy-only ../libft

# Install for Claude Code
sh install.sh --claude --policy-only ../libft
```

Replace `libft` with the project you want to work on.

The `--policy-only` option installs the student policy into the project. The agent container links the skills from the live Tutor checkout at startup. The installer preserves existing project instructions and reports conflicts for manual review.

Installing the policy into the project also allows it to retain its tutoring instructions when used outside 42-devbox.

For agents running outside 42-devbox, the full project install also copies the skills into the project. See the [42 Tutor installation guide](https://github.com/RussellFSJ/42-tutor#install-in-a-project).

### Start tutoring

Enter the project directory and launch your preferred agent:

```sh
cd /workspace/libft

# Codex
codex

# Or Claude Code
claude
```

In Codex, use `/skills` or `$` to discover and invoke Tutor skills.

In Claude Code, use the slash menu to discover available Tutor skills.

You can also describe what you need and let the agent select an appropriate skill.

### Develop 42 Tutor

To develop Tutor skills, open a separate agent session in the Tutor repository:

```sh
cd /workspace/42-tutor

# Codex
codex

# Or Claude Code
claude
```

The Tutor skills are linked directly from the live checkout. Changes are available without rebuilding the Docker images.

The Tutor repository's own `AGENTS.md` governs development, while student projects use their installed student policy.

This keeps the responsibilities separate:

- **42 Tutor** owns learning policies, skills, and installation logic.
- **42-devbox** provides the runtime environment and automatic skill discovery.
- **Individual student projects** own their project-specific instructions and constraints.

## Exit

Run `exit` to stop and remove the temporary container. Workspace files and `${DEVBOX_DATA_DIR}/` persist.

Git and Docker builds both ignore the default `.devbox-data/` directory.

If you used an earlier version with named volumes, your existing state is still in those volumes. Copy it into the corresponding agent state folder to reuse it.

## Pull from Docker Hub

Pull the Linux AMD64 image for the service you want:

```sh
docker pull --platform linux/amd64 russellfsj/42-devbox:latest
docker pull --platform linux/amd64 russellfsj/42-devbox:codex-latest
docker pull --platform linux/amd64 russellfsj/42-devbox:claude-latest
```

To run an image you just pulled, set the corresponding image variable.

Tutor skill linking requires an image that includes the shared startup script. If using an older image without this integration, rebuild the image.

For example, to open the development shell:

```sh
DEV_IMAGE=russellfsj/42-devbox:latest docker compose run --rm 42-dev
```

To open a shell with Codex:

```sh
mkdir -p -m 700 .devbox-data
CODEX_IMAGE=russellfsj/42-devbox:codex-latest docker compose run --rm 42-codex
```

To open a shell with Claude Code:

```sh
mkdir -p -m 700 .devbox-data
CLAUDE_IMAGE=russellfsj/42-devbox:claude-latest docker compose run --rm 42-claude
```
