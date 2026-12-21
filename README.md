# 42-devbox

A Docker development environment for 42 Singapore projects, with GCC/G++, Clang, Make, CMake, GDB, Valgrind, and Norminette. Optional images add OpenAI Codex CLI or Claude Code.

## Quick start

Keep this repository alongside your projects:

```text
workspace/
├── 42-devbox/
├── 42-tutor/          # Optional
├── libft/
├── minishell/
├── philosophers/
└── ...
```

With Docker running, run all Docker and Compose commands on the host from `workspace/42-devbox`. No configuration file is required for the defaults.

Build the development image and open a shell:

```sh
docker compose run --rm --build 42-dev
```

Compose mounts the parent directory at `/workspace`, and the shell starts there. Inside the container, build your project:

```sh
cd /workspace/libft
make
```

Replace `libft` with your project directory. Run `exit` to stop and remove the temporary container; workspace files persist.

Containers run as root. On Linux with rootful Docker, files created in `/workspace` by commands such as `make` or the Tutor installer may be owned by root on the host.

## Use Codex or Claude Code

Both agent images include the development tools. On the host, create the directory for persistent agent state before starting either service:

```sh
mkdir -p -m 700 .devbox-data
```

If you override `DEVBOX_DATA_DIR`, use that path instead. See [Configuration](#configuration) for path options.

### Codex

Build the Codex image and open a shell:

```sh
docker compose run --rm --build 42-codex
```

Inside the container, enter your project and launch Codex:

```sh
cd /workspace/libft
codex
```

### Claude Code

Build the Claude image and open a shell:

```sh
docker compose run --rm --build 42-claude
```

Inside the container, enter your project and launch Claude Code. Follow the sign-in prompts on first use.

```sh
cd /workspace/libft
claude
```

Targeting either agent service explicitly enables its profile. A plain `docker compose up` starts only `42-dev`.

### Persistent state

Agent state survives container removal:

| Agent | Host directory | Container directory |
| --- | --- | --- |
| Codex | `${DEVBOX_DATA_DIR}/codex/` | `/root/.codex` |
| Claude Code | `${DEVBOX_DATA_DIR}/claude/` | `/claude-home` |

Git and Docker builds both ignore the default `.devbox-data/` directory. If you move it, copy the `codex/` and `claude/` folders to the new location before starting the containers, and keep that location outside Git.

If you used an earlier version with named volumes, copy the state from those volumes into the corresponding agent state folder to reuse it.

## Use 42 Tutor

[42 Tutor](https://github.com/RussellFSJ/42-tutor) is an optional learning toolkit for Codex and Claude Code. It provides guided hints, debugging workflows, peer evaluation practice, and other skills while keeping students responsible for their own assessed implementations.

### Set up

On the host, clone Tutor alongside 42-devbox:

```sh
git clone https://github.com/RussellFSJ/42-tutor.git ../42-tutor
```

For a different location within the mounted workspace, set `TUTOR_DIR` in `.env` to a path relative to `WORKSPACE_DIR`. The checkout is at `${WORKSPACE_DIR}/${TUTOR_DIR}` on the host and `/workspace/${TUTOR_DIR}` inside the containers.

### Automatic skill discovery

At startup, each agent container links valid `42-*` skills from the Tutor checkout's `tutor-skills` directory into its own skill directory:

| Agent | Skill directory |
| --- | --- |
| Codex | `$HOME/.agents/skills/` |
| Claude Code | `$HOME/.claude/skills/` |

For example, Codex gets a link like this:

```text
/root/.agents/skills/42-code-review
  → /workspace/42-tutor/tutor-skills/42-code-review
```

Links point to the live checkout, so skill changes require no image rebuild. Start a fresh agent session if a running session does not recognise a new or modified skill.

Startup preserves existing entries and reports name conflicts without overwriting them. If the Tutor checkout or skills directory is missing, the container continues normally without Tutor skills.

### Install student policy

Skills are available globally within the agent container. Student policy must be installed separately into each project repository.

Inside an agent container, run the Tutor installer for your preferred agent:

```sh
cd /workspace/42-tutor

# Codex
./install.sh --policy-only ../libft

# Claude Code
./install.sh --claude --policy-only ../libft
```

Replace `libft` with your project. The installer preserves existing project instructions and reports conflicts for manual review. The installed policy also stays with the project when used outside 42-devbox.

For agents running outside 42-devbox, the full project install also copies skills into the project. See the [42 Tutor installation guide](https://github.com/RussellFSJ/42-tutor#install-in-a-project).

### Using the tutor

Launch your agent from the student project directory, as shown in [Use Codex or Claude Code](#use-codex-or-claude-code).

- **Codex:** Use `/skills` or `$` to discover and invoke Tutor skills.
- **Claude Code:** Use the slash menu to discover Tutor skills.

You can also describe what you need and let the agent select an appropriate skill.

## Configuration

Copy the example configuration if you need local overrides. This preserves an existing `.env`:

```sh
cp -n .env.example .env
```

Compose reads `.env` automatically. Exported shell variables take precedence; omitted or empty settings use these defaults:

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
CODEX_VERSION=0.179.0

# Claude Code release channel or exact version.
CLAUDE_VERSION=stable
```

Set `WORKSPACE_DIR` to an absolute path to mount a different workspace. For `DEVBOX_DATA_DIR`, use an absolute path or a path starting with `./` or `../` relative to this repository.

Compiler versions must be available in the selected Ubuntu release. After changing versions, rebuild with the relevant `docker compose run --rm --build` command above.

Compose reads `.env` automatically from the repository root. Exported shell variables take precedence. If your shell exports an older `CODEX_VERSION`, omit it for the rebuild so Compose uses the value in `.env`.

```sh
env -u CODEX_VERSION docker compose run --rm --build 42-codex
```

Claude Code uses Anthropic's native installer and defaults to the stable release channel. Set `CLAUDE_VERSION` to pin a release. Updates are managed through image builds; to refresh the stable release, run:

```sh
docker compose build --no-cache 42-claude
```

## Use prebuilt images

Pull the Linux AMD64 image for the service you want:

```sh
docker pull --platform linux/amd64 russellfsj/42-devbox:latest
docker pull --platform linux/amd64 russellfsj/42-devbox:codex-latest
docker pull --platform linux/amd64 russellfsj/42-devbox:claude-latest
```

Run the corresponding command below to open a shell. For agent services, first create the state directory described in [Use Codex or Claude Code](#use-codex-or-claude-code).

```sh
# Development tools
DEV_IMAGE=russellfsj/42-devbox:latest docker compose run --rm 42-dev

# Codex
CODEX_IMAGE=russellfsj/42-devbox:codex-latest docker compose run --rm 42-codex

# Claude Code
CLAUDE_IMAGE=russellfsj/42-devbox:claude-latest docker compose run --rm 42-claude
```

Tutor skill linking requires an image with the shared startup script. Rebuild locally if an older image lacks this integration.

## Maintainer checks

Run these commands from the repository root with Bash and Docker Compose.
Install ShellCheck for linting (required in CI). Enable the hook once per clone
if you don't already use a custom Git hooks directory.

```sh
git config --local core.hooksPath .githooks
scripts/validate.sh
scripts/smoke-test.sh
```

The pre-commit hook checks staged whitespace, blocks local environment files
and agent data, and runs validation against the staged snapshot. Validation
checks shell scripts, Compose profiles and documented version defaults without
loading your local `.env`. It does not build images.

The smoke test builds all services or just the ones you name, e.g.
`scripts/smoke-test.sh 42-codex`. It respects Compose build overrides and runs
disposable containers without mounting your workspace or agent state.
Pull requests run validation and smoke tests. On main, eligible pushes and
manual runs publish the tested images to Docker Hub after all checks pass.

Use `$devbox-validate` for verification and `$devbox-doctor` to diagnose
startup, mount, version or Tutor skill issues.
