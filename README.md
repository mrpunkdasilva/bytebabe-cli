<div align="center">
  <img height="300" src="https://github.com/user-attachments/assets/924b4161-f63a-4ec3-bebb-00d74eff7b73" />
  <br/>
  <img height="50" src=".github/ByteBabe.svg" />

  <h1>ByteBabe CLI</h1>
  <p>A cyberpunk-themed developer toolkit for supercharged workflows 🚀</p>

  <p>
    <a href="#installation">Installation</a> •
    <a href="#key-features">Features</a> •
    <a href="#usage">Usage</a> •
    <a href="#contributing">Contributing</a> •
    <a href="#support">Support</a>
  </p>
</div>

## ⚡ Overview

ByteBabe is a modular CLI toolkit that brings cyberpunk aesthetics to your development workflow. It provides a unified interface for managing development environments, containers, Git operations, databases, and more - all with a unique cyberpunk twist.

## 🎯 Key Features

### 🐳 Docker Management (Poseidon Module)
- Container/image/volume management
- Compose stack handling
- Visual container stats
- Resource monitoring
- Supports both verbose and short command styles

### 🗄️ Database Operations (Oracle Module)
- Support for MySQL, PostgreSQL, MongoDB, Redis
- Backup/restore operations
- Migration tools
- GUI tool integration (TablePlus, DBeaver, etc.)

### 🔧 Git & GitHub Operations (Neo Module)
- Interactive Git interface
- Repository management
- Branch operations
- Semantic commit handling
- GitHub CLI integration
- Pull requests and issues management

### 🛠️ Development Tools (Matrix Module)
- Terminal tools (Zsh, Oh My Zsh, Spaceship, Atuin)
- Database management GUIs
- API testing tools
- Browser tools
- IDE configuration and management
- Quick aliases: `dev`, `dt`, `term`, `atuin`

### ⚙️ System Management (Prime Module)
- Package management (install, upgrade, remove)
- Security tools (firewall, scan, quarantine)
- System utilities (clean, backup, network); deep clean also removes unused Flatpak runtimes and cache
- Service control and monitoring
- System overview with `prime sysinfo`: OS, CPU, RAM/disk usage bars, environment and network

### 🌐 Backend Development
- Multi-language runtime support (Node.js, Python, Java, Go, Rust, PHP)
- Framework installation (Spring Boot, Express, Django, Flask, NestJS, Laravel)
- Universal package manager detection
- Development environment setup

### 🎨 Frontend Development
- Framework support (React, Vue, Angular, Next.js)
- Package manager installation (npm, yarn, pnpm, bun)
- Project scaffolding and generation
- Development server management

### 🔌 API Development (Flux Module)
- REST API client with HTTP verbs (GET, POST, PUT, DELETE)
- JSON server integration
- Request history and management
- Interactive API testing

### 💻 IDE Management
- Multiple IDE support (VS Code, Zed, Sublime, JetBrains)
- Installation and configuration
- Status monitoring
- Quick launch capabilities

### ☁️ Azure DevOps (ADO Module)
- Pull request creation from the current branch (`pr`)
- PR search, filters, grouping and stats dashboard (`prs`)
- Merge workflows with squash support (`merge`)
- Projects, repos, branches and tags listing
- Full passthrough groups (pipelines, boards, artifacts, devops)
- One-shot setup: installs CLI + extension, logs in and saves org/project

### 🚀 Server Management
- Docker-based server orchestration
- Multi-service management
- Status monitoring
- Automated setup and configuration

### 🤖 AI Knowledge Pack (Agent Module)
- Installs a universal AI skill (`.bytebabe/SKILL.md`) describing the whole CLI in English
- Lets AI coding assistants (Claude Code, opencode, etc.) know and use ByteBabe correctly
- Regenerate / status / remove subcommands keep the pack in sync with the CLI
- Generated files live only inside `.bytebabe/`

### 🔌 MCP Server
- Exposes every CLI module to AI assistants through the Model Context Protocol (stdio)
- One `bytebabe_<module>` tool per command plus `bytebabe_run` for aliases
- Allowlisted commands, `spawn` without shell, timeouts and capped output
- Catalog available as the `bytebabe://modules` MCP resource

### 📊 Code Quality (Sonar Module)
- Quality dashboard: gate status, coverage, duplication and open issues
- Issue list with rule explanations translated to the terminal
- Quality gate conditions and security hotspots
- Metrics (coverage, duplication, complexity, new code) per project or PR
- Rule search and details; PR-oriented queries saved via `login`

## 🚀 Installation

### Prerequisites
- 🐧 Linux/Unix or WSL (Windows Subsystem for Linux)
- 🐚 Bash 5+
- 📦 Git
- 🌐 curl or wget (required when installing from the release)
- 🔑 `sudo` (the installer copies files to `/opt` and creates a symlink in `/usr/local/bin`)
- 🐳 Docker (optional; can also be installed later with `bytebabe devtools docker`)
- 🟢 Node.js 18+ (optional; required only by the MCP server)

### Quick Install (release v1.6.0)
```bash
# Using curl
curl -fsSL https://raw.githubusercontent.com/mrpunkdasilva/bytebabe-cli/main/install.sh | bash

# Or using wget
wget -qO- https://raw.githubusercontent.com/mrpunkdasilva/bytebabe-cli/main/install.sh | bash
```

The script downloads `bytebabe-1.6.0.tar.gz` from the GitHub release and installs it.

### Manual Installation (recommended for development)
```bash
# Clone the repository
git clone https://github.com/mrpunkdasilva/bytebabe-cli.git
cd bytebabe-cli

# Run the installer (asks for sudo password)
./install.sh

# Refresh the shell command cache and check the version
hash -r
bytebabe --version
```

When `install.sh` runs inside the clone, it installs the local code instead of downloading the release.

### What the installer does
1. Copies the CLI files to `/opt/bytebabe`, replacing any previous installation.
2. Removes `archive/` from the installed copy.
3. Makes `bin/bytebabe` executable.
4. Creates the global symlinks `/usr/local/bin/bytebabe` and `/usr/local/bin/bb` pointing to `/opt/bytebabe/bin/bytebabe`.

### Updating an existing installation
The global `bytebabe` command runs the copy in `/opt/bytebabe`, not the clone. After pulling new changes, run `./install.sh` again inside the clone; otherwise the global command keeps the old code.

To check which copy your shell runs:
```bash
command -v bytebabe
readlink -f "$(command -v bytebabe)"
```

To run the clone directly without reinstalling:
```bash
bash /path/to/bytebabe-cli/bin/bytebabe devtools
```

## 💻 Usage

> `bb` is a short alias for `bytebabe`, created by the installer (e.g. `bb prime sys`).

### 🐳 Docker Operations
```bash
# Verbose style
bytebabe docker containers list --all
bytebabe docker images --list

# Short style (cyberpunk)
bytebabe docker c ls -a
bytebabe docker i --prune
```

### 🗄️ Database Operations
```bash
# Setup database environment
bytebabe db setup

# Start specific database
bytebabe db start postgres

# Check database status
bytebabe db status
```

### 🔧 Git & GitHub Operations
```bash
# Interactive git menu
bytebabe git

# GitHub repository operations
bytebabe gh clone username/repo
bytebabe gh create my-new-repo
bytebabe gh pr "My feature" main
```

### 🛠️ Development Tools
```bash
# Install terminal tools (including Atuin)
bytebabe devtools terminal all
bytebabe devtools terminal atuin

# Install database tools
bytebabe devtools database dbeaver

# Install API tools
bytebabe devtools api --test

# Install Docker
bytebabe devtools docker

# Short aliases
bytebabe devtools t all      # terminal
bytebabe devtools d dbeaver  # database
bytebabe devtools b chrome   # browser
bytebabe devtools a --test   # api
bytebabe dt at               # devtools terminal atuin
bytebabe atuin               # install Atuin
```

### ⚙️ System Management
```bash
# Package management
bytebabe prime install package-name
bytebabe prime upgrade
bytebabe prime remove package-name

# Security tools
bytebabe prime firewall status
bytebabe prime scan system

# System utilities
bytebabe prime clean basic
bytebabe prime clean deep    # also cleans unused Flatpak runtimes and cache
bytebabe prime backup create

# System overview (OS, hardware, disk, environment, network)
bytebabe prime sysinfo
bb prime sys
```

### 🌐 Backend Development
```bash
# Install runtime
bytebabe backend install node
bytebabe backend install python
bytebabe backend install java

# Install framework
bytebabe backend install spring
bytebabe backend install express
```

### 🎨 Frontend Development
```bash
# Setup frontend environment
bytebabe frontend setup

# Create new project
bytebabe frontend new react my-app
bytebabe frontend new vue my-app

# Add features and generate code
bytebabe frontend add tailwind
bytebabe frontend g component Button
```

### 🔌 API Development
```bash
# Start JSON server
bytebabe flux server

# Make API requests
bytebabe flux get users
bytebabe flux post users '{"name": "John"}'
bytebabe flux put users/1 '{"name": "Jane"}'
bytebabe flux delete users/1
```

### 💻 IDE Management
```bash
# Install IDE
bytebabe ide vscode
bytebabe ide zed

# Run IDE
bytebabe ide run code
bytebabe ide status zed
```

### ☁️ Azure DevOps
```bash
# One-shot setup (CLI + extension + login + org/project defaults)
bytebabe azure setup minha-org 'Meu Projeto'
# Org/project are saved to ~/.config/bytebabe/azure.json (0600, multi-org aware) as well as az devops configure

# Local CRUD — readable form (no az calls)
bytebabe az config projeto listar
bytebabe az config projeto adicionar 'Outro Projeto'
bytebabe az config projeto usar 'APPV - APP VIVO'
bytebabe az config projeto remover 'Outro Projeto'
bytebabe az config repositorio listar
bytebabe az config repositorio adicionar meu-repo
bytebabe az config repositorio usar meu-repo
bytebabe az config repositorio remover meu-repo
bytebabe az config pr listar
bytebabe az config pr adicionar 368139
bytebabe az config pr usar 368139
bytebabe az config pr remover 368139
bytebabe az config --org outra-org projeto listar
bytebabe az config --repo outro-repo pr listar

# Shortcut aliases: az projeto | az repositorio | az pr-local
bytebabe az projeto atual
bytebabe az repositorio usar meu-repo
bytebabe az pr-local usar 368139

# merge uses the active PR from azure.json when no id is given
bytebabe az merge

# commands pick up those active values automatically (explicit args still win)
bytebabe az branches
bytebabe az tags
bytebabe az prs

# Remote PR CRUD (create/read/edit/delete) with local active PR
bytebabe az pr create "Minha alteração" main
bytebabe az pr list
bytebabe az pr read 368139
bytebabe az pr edit 368139 --title "Novo título"
bytebabe az pr delete 368139
bytebabe az pr use 368139        # set active locally (alias of az cfg pr u)
bytebabe az pr current           # alias of az cfg pr c

# Legacy shorthand still creates a PR
bytebabe azure pr "Minha alteração" main

# List, search and group pull requests
bytebabe azure prs
bytebabe azure prs --mine
bytebabe azure prs --type fix
bytebabe azure prs --stats

# Merge a PR (merge or squash)
bytebabe azure merge 20 squash

# Pipelines viewer (aliases: pipes, runs)
bytebabe az pipes                  # projeto ativo
bytebabe az pipe-repo              # repositório ativo
bytebabe az pipe-repo outro-repo   # outro repositório
bytebabe az pipes --top 20 jenkins
bytebabe az pipes --folder '\\Jenkins'
bytebabe az runs --top 20
bytebabe az run-repo --top 20      # runs do repositório ativo
bytebabe az run-repo outro-repo    # runs de outro repositório
bytebabe az runs --result failed
bytebabe az runs "merge-validator"

# Projects, branches and tags
bytebabe azure projects minha-org
bytebabe azure branches meu-repo
bytebabe azure tags meu-repo

# Full passthrough groups
bytebabe azure pipeline list --output table
bytebabe azure boards work-item show --id 123

# Short alias
bytebabe az prs
```

### 🚀 Server Management
```bash
# Start servers
bytebabe servers up

# Check status
bytebabe servers status

# Stop servers
bytebabe servers down
```

### 🤖 AI Knowledge Pack
```bash
# Install the pack in the current project (.bytebabe/SKILL.md + README.md)
bytebabe agent init

# Regenerate after evolving the CLI
bytebabe agent update

# Check whether the pack exists
bytebabe agent status

# Remove the pack (asks for confirmation)
bytebabe agent remove
```

### 🔌 MCP Server

A [Model Context Protocol](https://modelcontextprotocol.io/) server lets AI
assistants call the CLI directly over stdio. It exposes one `bytebabe_<module>`
tool per command (plus `bytebabe_run` for canonical names and aliases) and the
`bytebabe://modules` resource with the command catalog.

Install the server dependencies (Node.js 18+) and check the setup:

```bash
cd mcp && npm install && npm test
bytebabe mcp status
```

Point your MCP client at the stdio entrypoint. For opencode (v2):

```jsonc title="opencode.json"
{
  "$schema": "opencode.ai/config.json",
  "mcp": {
    "servers": {
      "bytebabe": {
        "type": "local",
        "command": ["node", "/path/to/bytebabe/mcp/src/index.js"],
        "cwd": "."
      }
    }
  }
}
```

For Claude Desktop:

```json
{
  "mcpServers": {
    "bytebabe": {
      "command": "node",
      "args": ["/path/to/bytebabe/mcp/src/index.js"]
    }
  }
}
```

Every tool accepts `args` (string array), plus optional `cwd`, `stdin` and
`timeoutMs` (1000–120000 ms). Example call:

```json
{
  "name": "bytebabe_flux",
  "arguments": {
    "args": ["get", "https://api.github.com/zen"],
    "timeoutMs": 20000
  }
}
```

Commands are allowlisted and spawned without a shell; `stdin` is closed by
default so interactive confirmations cancel safely. Output is capped at 512 KiB
with ANSI codes stripped, and destructive commands still require the usual
confirmation inside the CLI. See [`mcp/README.md`](mcp/README.md) for the full
tool list and client options.

### 📊 Code Quality (SonarQube)
Credentials are required for every query: run `bytebabe sonar login` once
(interactive, token validated and saved with `600` in
`~/.config/bytebabe/sonar.json`). Running `bytebabe sonar` with no arguments
shows the styled module help — including this reminder — and
`bytebabe sonar --version` prints the module version.

Multi-project friendly: inside a repository, the project key is auto-detected
from `sonar-project.properties` / `.sonarcloud.properties` (walking up parent
directories), overriding the global default. Override per command with
`-p/--projeto <key>` or positional args.

```bash
# Interactive setup: validates token and saves ~/.config/bytebabe/sonar.json
bytebabe sonar login

# Quality dashboard + open issues (with rule explanations)
bytebabe sonar issues
bytebabe sonar issues 42           # scope to a pull request
bytebabe sonar issues --somente-resumo

# Day-to-day overview: gate, coverage, duplication,
# open issues (type/severity counts) and security hotspots
bytebabe sonar overview            # aliases: resumo, painel, ov

# Explicit project override (multi-project workflows)
bytebabe sonar gate -p proj_backend
bytebabe sonar issues 42 proj_frontend

# Project list: keys in projects[], active in activeProject (sonar.json);
# add only appends to the list, use/set/next/prev switch the active one
bytebabe sonar project                     # list (marks the active one)
bytebabe sonar project add proj_front      # append to the list only
bytebabe sonar project next                # cycle to the next project
bytebabe sonar project prev                # cycle to the previous one
bytebabe sonar project search proj         # interactive pick from the list
bytebabe sonar project set                 # use auto-detected key from cwd
bytebabe sonar proj use proj_back
bytebabe sonar project validate proj_front

# Pull requests, scoped to the active project
bytebabe sonar pr                          # help
bytebabe sonar pr add 42                   # append to the list only
bytebabe sonar pr use 42                   # switch (number joins the list)
bytebabe sonar pr search                   # interactive pick from the list
bytebabe sonar gate                        # analyzes the active PR

# Details of one issue / rule metadata / rule search
bytebabe sonar show <issue-key>
bytebabe sonar rule <rule-key>
bytebabe sonar rules security

# Metrics, quality gate and security hotspots
bytebabe sonar metrics
bytebabe sonar gate
bytebabe sonar hotspots

# Module help and version
bytebabe sonar
bytebabe sonar --version

# Short alias
bytebabe sq issues
```

### 🛠️ Utilities
```bash
# Initialize environment
bytebabe init

# Simple text editor
bytebabe edit file.txt

# Greeting message
bytebabe hello
```

### ❓ Help & Version
```bash
# General help (also accepts -h and --help)
bytebabe help

# Detailed help for a command
bytebabe devtools --help
bytebabe frontend --help

# CLI version
bytebabe --version
```

## 📦 Module Overview

| Module | Description | Commands |
|--------|-------------|----------|
| `docker` | Container management | `containers`, `images`, `volumes`, `compose` |
| `db` | Database operations | `setup`, `start`, `stop`, `status` |
| `git` | Git operations | `status`, `stage`, `commit`, `push` |
| `gh` | GitHub operations | `clone`, `create`, `pr`, `issues` |
| `devtools` | Development tools | `terminal`, `database`, `api`, `browser`, `docker` |
| `prime` | System management | `install`, `upgrade`, `firewall`, `scan`, `clean`, `sysinfo` |
| `backend` | Backend development | `install`, `setup`, `generate` |
| `frontend` | Frontend development | `setup`, `new`, `add`, `generate`, `install`, `test`, `build`, `serve` |
| `flux` | API development | `get`, `post`, `put`, `delete`, `server` |
| `ide` | IDE management | `vscode`, `zed`, `sublime`, `run` |
| `servers` | Server management | `up`, `down`, `status`, `setup` |
| `azure` | Azure DevOps operations | `setup`, `pr`, `prs`, `merge`, `projects`, `branches`, `tags` |
| `agent` | AI knowledge pack | `init`, `update`, `status`, `remove` |
| `mcp` | MCP server for AI clients | `status`, `help`; tools `bytebabe_<modulo>` and `bytebabe_run` |
| `sonar` | SonarQube quality queries | `login`, `issues`, `show`, `rule`, `rules`, `metrics`, `gate`, `hotspots` |
| `init` | Environment setup | Complete development environment |
| `edit` | Text editor | Simple file editing |
| `hello` | Greeting | Cyberpunk welcome message |

## 🛠️ Configuration

ByteBabe can be customized through:
- `~/.config/bytebabe/config.json` - General settings
- `~/.config/bytebabe/themes/` - Custom themes
- `~/.config/bytebabe/plugins/` - User plugins

## 🤝 Contributing

### Development Setup
```bash
# Clone and setup
git clone https://github.com/mrpunkdasilva/bytebabe-cli.git
cd bytebabe-cli

# Make your changes
# Follow Conventional Commits for commit messages
git commit -m "feat: add new feature"
git commit -m "fix: resolve bug in module"
```

### Commit Guidelines
We follow [Conventional Commits](https://www.conventionalcommits.org/):
- `feat:` - New features
- `fix:` - Bug fixes
- `docs:` - Documentation changes
- `refactor:` - Code refactoring
- `style:` - Code style changes
- `perf:` - Performance improvements

## 📝 License

Distributed under the MIT License. See `LICENSE` for more information.

## 💬 Support

- 📐 [Product & Module Specs](spec/README.md)
- 🔌 [MCP Server Guide](mcp/README.md)
- 🐛 [Issues](https://github.com/mrpunkdasilva/bytebabe-cli/issues)
- 💡 [Discussions](https://github.com/mrpunkdasilva/bytebabe-cli/discussions)

## 🌟 Acknowledgments

- Built with cyberpunk aesthetics in mind
- Powered by the open source community
- Inspired by modern developer workflows
- Quality-driven development

---

<div align="center">
  <sub>Built with ❤️ by Mr Punk da Silva</sub>
</div>