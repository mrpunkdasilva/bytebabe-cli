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
    <a href="#module-overview">Commands</a> •
    <a href="#contributing">Contributing</a> •
    <a href="#support">Support</a>
  </p>
</div>

## ⚡ Overview

ByteBabe is a modular CLI toolkit that brings cyberpunk aesthetics to your development workflow. It provides a unified interface for managing development environments, containers, Git operations, databases, and more - all with a unique cyberpunk twist.

Every command listed below is accepted by `bytebabe <module> ...`; `bb` is the short entrypoint installed alongside it. The complete dispatch surface is summarized in [Module Overview](#-module-overview).

## 🎯 Key Features

### 🐳 Docker Management (Poseidon Module)
- `containers` (`c`, `cont`): `ls/list` (`-a|--all`, `-r|--running`), `running/ps`, `start`, `stop`, `restart`, `rm/remove`, `logs`, `inspect`, `shell/exec`, `stats`, `create`, `help`; no argument opens the interactive menu.
- `images` (`image`, `i`, `img`): `--list/-l`, `--prune/-p`, `--help/-h`, interactive menu.
- `volumes` (`volume`, `v`, `vol`): `ls/list`, `create/add`, `inspect/show`, `rm/remove`, `prune/clean`, `menu`, `help`.
- `compose` (`co`): `up`, `down`, `restart`, `restart-hard`, `logs`, `build`, `ps`, `exec`, `status`, `shell`, `clean`, `prune`, `ip/ips`, `stats`, `validate`, `help`.
- `clean`, `stats`, `help`.

### 🗄️ Database Operations (Oracle Module)
- `db`: `setup`, `install [db]`, `start/up [db]`, `stop/down [db]`, `status [db]`, `log`.
- `datavision` (`dv`): `connect <name>`, `add`, `list`, `remove <name>`, `edit`, `import <file>`, `export [file]`, `help`.
- `connect` opens an interactive database session with table browsing, query, schema, stats, export/import, backup/restore and query history.
- GUI helpers via `devtools database`: `tableplus`, `dbeaver`, `compass`, `pgadmin`, `mysql`, `all`, `list`.

### 🔧 Git & GitHub Operations (Neo Module)
- `git status` is the only direct form; bare `git` opens the Git Nexus Pro menu: profile dashboard, smart staging, commit wizard, branch navigator, push controller, time machine, repository settings and quick keys `s`/`c`/`b`/`p`.
- `gh`/`github`: `clone`, `create`, `commit`, `push`, `pull`, `branch`, `branches`, `checkout`, `pr`, `prs`, `merge`, `status`, `create-template`, `setup-actions`, `protect-branch`, `release`, `issues`, `issue-create`, `pages`, `clone-all`, `help`.
- Semantic commits, branch navigation and push flows are handled by the interactive Git menu.

### 🛠️ Development Tools (Matrix Module)
- `devtools` (`dev`): `terminal` (`term`, `t`), `database` (`db`, `d`), `browser` (`bwsr`, `b`), `api` (`api-tools`, `a`), `docker` (`install-docker`), `help` (`h`).
- `terminal`: `zsh/z`, `ohmyzsh/omz/oh-my-zsh`, `spaceship/sp/space`, `atuin/altuin/at`, `plugins/p`, `all/a`, `help`.
- `database`: `tableplus`, `dbeaver`, `compass`, `pgadmin`, `mysql`, `all`, `list`.
- `browser`: `chrome`, `firefox`, `brave`, `edge`, `vivaldi`, `all`, `list`.
- `api`: `--test [tools...]`, `--docs [all]`, `--proxy [tools...]`, `--gui [tools...]`.
- Global aliases expand before dispatch: `dev`, `dt`, `term`, `atuin`.

### ⚙️ System Management (Prime Module)
- `prime` (`pm`): `install/in/i`, `upgrade/up`, `remove/rm/purge`, `scan`, `firewall/fw`, `quarantine/q`, `clean`, `backup`, `network/net`, `log`, `service/svc`, `list/ls`, `info`, `stats`, `sysinfo/sys`, `neo`, `help`.
- `scan`: `system`, `security`, `ports`, `malware`, `updates`, `network`, `firewall`, `services`.
- `firewall`: `status`, `enable`, `disable`, `list`, `install`, `add`, `remove`, `reset`, `setup`.
- `clean`: `basic`, `deep` (deep also removes unused Flatpak runtimes and cache).
- `backup`: `create <source> <destination>`, `restore <file> <target>`, `list [dir]`.
- `log`: `system`, `monitor`, `service <name> [lines]`, `clear`.
- `service`: `scan`, `activate`, `terminate`, `reboot`, `diagnose`.
- `quarantine`: `list`, `isolate <file> [--force]`, `restore <hash>`, `remove <hash>`, `analyze <hash>`.
- `sysinfo`: OS, CPU, RAM/disk usage bars, environment and network.

### 🌐 Backend Development
- `backend`: `setup [tech...]`, `install <tech...>`, `list`, `help`.
- Runtime/framework tokens: `node`, `php`, `python`, `java`, `go`, `rust`, `elixir`, `express`, `django`, `flask`, `spring`, `nestjs`, `laravel`, `phoenix`.
- `spring`: `new/create`, `config`, `generate/g`, `run`, `build`, `test`, `clean`, `template`, `dependency/dep`, `profile`, `generator/gen`, `docs`, `docker`, `security`, `monitor`, `deploy`, `help`.
- `spring generate`: `controller/ctrl`, `service/svc`, `repository/repo`, `entity`, `dto`, `crud`, `mapper/map`, `exception-handler/exception`, `security`, `all <name>`.
- `spring config`: `init`, `set-base`, `set-default`, `show`; `spring docker`: `setup`, `build`, `up`, `down`; `spring test`: `service`, `controller`, `run`.

### 🎨 Frontend Development
- `frontend`: `setup`, `new/create`, `add`, `generate/g`, `install/i`, `test/t`, `build/b`, `serve/s`, `help`.
- Frameworks: `react`, `vue`, `angular`, `next`, `svelte`; features: `tailwind`, `redux`, `router`, `i18n`.
- Generators: `component/c`, `service/s`, `store`, `hook`, `guard`.
- `install`: `deps`, `dev [packages...]`; `test`: `watch`, `coverage`; `build`/`serve`: `prod`.

### 🔌 API Development (Flux Module)
- `flux`: `get`, `post`, `put`, `delete`, `history`, `server [port]`, `help`.
- Request options: `-H/--header`, `--json`, `-i/--include`, `-v/--verbose`, `-d/--data`, `-q/--query`, `-o/--output`, `-f/--force`, `--loading`.
- URLs must start with `http://` or `https://`; `server` starts the bundled JSON server (default port 3000).

### 💻 IDE Management
- `ide`: direct `vscode`, `zed`, `sublime`, `toolbox`, `intellij`, `pycharm`, `clion`.
- Advanced: `install`, `run`, `status`, `list`, `help`; the interactive menu also offers `all`.

### ☁️ Azure DevOps (ADO Module)
- Top-level aliases: `azure`, `ado`, `az`, `azdo`, `azuredevops`, `azdevops`, `azuredev`, `azdev`, `azuredevop`, `azdevop`, `azuredevopshelp`, `azdevopshelp`.
- Setup: `install/i`, `login/auth`, `setup`; config: `config/cfg/c`, `projeto`, `repositorio`, `pr-local/pull-request`.
- Pull requests: `pr` (`create`, `list`, `read`, `edit`, `delete`, `merge`, `use`, `current`), `prs`, `merge`, `pr-manage`.
- Projects/repos: `projects/proj`, `project`, `repo`, `branches/br/refs`, `tags/tag`.
- Delivery: `pipelines/pipes/pipeline-list/pipe-list`, `pipe-repo/pipeline-repo`, `runs/pipeline-runs/pipe-runs/pipes-runs`, `run-repo/pipeline-run-repo`, `pipeline`, `boards`, `artifacts`.
- Admin: `devops`, `cli`, `help`; every group accepts `-h|--help`.

### 🚀 Server Management
- `servers`: `up/start [service]`, `down/stop [service]`, `status [service]`, `setup/init`.

### 🛠️ Aliases & Utilities
- `alias`: `list/ls`, `add/a`, `remove/rm`, `search/s`, `export/e`, `import/i`, `category/c`, `template/t` (`list`, `apply`, `show`, `help`), `backup/b` (`create`, `list`, `restore`, `help`), `analyze/an` (`--detailed`, `--export`, `help`).
- `init`: interactive environment bootstrap; `edit`/`byteedit <file>`: interactive config editor; `hello`: cyberpunk greeting.
- `help`/`h`/`-h`/`--help`: global or per-module help; `--version`/`-v`: CLI version, OS, shell and uptime.

### 🤖 AI Knowledge Pack (Agent Module)
- `agent`: `init`, `update`, `status`, `remove`, `help`; bare `agent` runs `init`.
- Installs a universal AI skill (`.bytebabe/SKILL.md`) describing the whole CLI in English.
- Lets AI coding assistants (Claude Code, opencode, etc.) know and use ByteBabe correctly.
- Regenerate / status / remove subcommands keep the pack in sync with the CLI; generated files live only inside `.bytebabe/`.

### 🔌 MCP Server
- Exposes every CLI module to AI assistants through the Model Context Protocol (stdio).
- Tools: `bytebabe_hello`, `bytebabe_init`, `bytebabe_alias`, `bytebabe_frontend`, `bytebabe_backend`, `bytebabe_spring`, `bytebabe_servers`, `bytebabe_db`, `bytebabe_datavision`, `bytebabe_edit`, `bytebabe_ide`, `bytebabe_devtools`, `bytebabe_docker`, `bytebabe_prime`, `bytebabe_gh`, `bytebabe_azure`, `bytebabe_sonar`, `bytebabe_agent`, `bytebabe_flux`, `bytebabe_whim`, `bytebabe_help`, `bytebabe_version`, `bytebabe_run`.
- `bytebabe mcp`: `status`, `help`; catalog available as the `bytebabe://modules` MCP resource.
- Allowlisted commands, `spawn` without shell, timeouts and capped output.

### 🗺️ Whimsical Tracking Map (Whim Module)
- `whim`: `status`, `use <url|id>`, `list [--section <texto>] [--all] [--refresh]`, `show <n|id> [--refresh]`, `prompt [--out <arquivo>] [--refresh]`, `help`.
- Reads a Whimsical board through the remote MCP server; a red `check-circle-08` next to an event marks a tracking gap.
- `prompt` writes one Markdown file (default `.bytebabe/whim/taqueamentos.md`, mode `600`) and copies it to the clipboard.
- Requires Node.js 18+, `jq` and Whimsical MCP auth (`WHIM_ACCESS_TOKEN`, `WHIM_AUTH_FILE` or the opencode auth file).

### 📊 Code Quality (Sonar Module)
- `sonar` (`sq`, `sonarqube`): `login`, `project/proj`, `pr/pull`, `overview/resumo/painel/ov`, `issues`, `show/issue`, `rule`, `rules`, `metrics`, `gate`, `hotspots`, `help`, `version`.
- `project`: `list`, `next`, `prev`, `current`, `search`, `add`, `remove`, `use`, `set`, `validate`.
- `pr`: `list`, `add`, `remove`, `search`, `use`.
- Options: `--somente-resumo`, `--no-color`, `-p/--projeto`; credentials saved with `600` in `~/.config/bytebabe/sonar.json` or via `SONAR_*` variables.

## 🚀 Installation

### Prerequisites
- 🐧 Linux/Unix or WSL (Windows Subsystem for Linux)
- 🐚 Bash 5+
- 📦 Git
- 🌐 curl or wget (required when installing from the release)
- 🔑 `sudo` (the installer copies files to `/opt` and creates a symlink in `/usr/local/bin`)
- 🐳 Docker (optional; can also be installed later with `bytebabe devtools docker`)
- 🟢 Node.js 18+ (optional; required only by the MCP server)

### Quick Install (release v1.8.0)
```bash
# Using curl
curl -fsSL https://raw.githubusercontent.com/mrpunkdasilva/bytebabe-cli/main/install.sh | bash

# Or using wget
wget -qO- https://raw.githubusercontent.com/mrpunkdasilva/bytebabe-cli/main/install.sh | bash
```

The script downloads `bytebabe-1.8.0.tar.gz` from the GitHub release and installs it.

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
# Top-level commands
bytebabe docker containers              # interactive menu
bytebabe docker containers ls -a        # aliases: containers list -a
bytebabe docker containers running      # alias: ps
bytebabe docker containers start <name>
bytebabe docker containers stop <name>
bytebabe docker containers restart <name>
bytebabe docker containers rm <name>    # alias: remove
bytebabe docker containers logs <name>
bytebabe docker containers inspect <name>
bytebabe docker containers shell <name> # alias: exec
bytebabe docker containers stats
bytebabe docker containers create
bytebabe docker containers help

# Short style (cyberpunk)
bytebabe docker c ls -a
bytebabe docker i --list
bytebabe docker i --prune
bytebabe docker volumes list
bytebabe docker volumes create
bytebabe docker volumes inspect
bytebabe docker volumes rm
bytebabe docker volumes prune
bytebabe docker compose up
bytebabe docker compose down
bytebabe docker compose restart
bytebabe docker compose restart-hard
bytebabe docker compose logs
bytebabe docker compose build
bytebabe docker compose ps
bytebabe docker compose exec
bytebabe docker compose status
bytebabe docker compose shell
bytebabe docker compose clean
bytebabe docker compose prune
bytebabe docker compose ip
bytebabe docker compose stats
bytebabe docker compose validate
bytebabe docker clean
bytebabe docker stats
bytebabe docker help
```

### 🗄️ Database Operations
```bash
# Database environment
bytebabe db setup
bytebabe db install postgres
bytebabe db start postgres             # alias: up
bytebabe db stop postgres              # alias: down
bytebabe db status
bytebabe db log

# Saved connections (aliases: dv)
bytebabe datavision connect my_database
bytebabe datavision add
bytebabe datavision list
bytebabe datavision remove my_database
bytebabe datavision import connections.json
bytebabe datavision export connections.json
bytebabe datavision help

# `connect` opens an interactive session: query, table view,
# schema, stats, export/import, backup/restore and history.
```

> `datavision edit` is dispatched in this release, but its editor helper is not wired up yet.

### 🔧 Git & GitHub Operations
```bash
# Direct git form
bytebabe git status

# Interactive Git Nexus Pro (bare command or any other argument)
bytebabe git
# Menu: 1 profile, 2 smart staging, 3 commit wizard, 4 branch navigator,
#       5 push controller, 6 time machine, 7 repository settings, 0 exit
# Quick keys: s status, c commit, b branches, p push

# GitHub operations (aliases: github)
bytebabe gh clone username/repo
bytebabe gh create my-new-repo
bytebabe gh commit
bytebabe gh push
bytebabe gh pull
bytebabe gh branch
bytebabe gh branches
bytebabe gh checkout
bytebabe gh pr "My feature" main
bytebabe gh prs
bytebabe gh merge
bytebabe gh status
bytebabe gh create-template
bytebabe gh setup-actions
bytebabe gh protect-branch
bytebabe gh release
bytebabe gh issues
bytebabe gh issue-create
bytebabe gh pages
bytebabe gh clone-all
bytebabe gh help
```

### 🛠️ Development Tools
```bash
# Top-level groups
bytebabe devtools terminal              # aliases: term, t
bytebabe devtools database              # aliases: db, d
bytebabe devtools browser               # aliases: bwsr, b
bytebabe devtools api                   # aliases: api-tools, a
bytebabe devtools docker                # alias: install-docker
bytebabe devtools help                  # alias: h

# Terminal tools
bytebabe devtools terminal zsh          # alias: z
bytebabe devtools terminal ohmyzsh      # aliases: omz, oh-my-zsh
bytebabe devtools terminal spaceship    # aliases: sp, space
bytebabe devtools terminal atuin        # aliases: altuin, at
bytebabe devtools terminal plugins      # alias: p
bytebabe devtools terminal all          # alias: a
bytebabe devtools terminal help

# Database GUIs
bytebabe devtools database tableplus
bytebabe devtools database dbeaver
bytebabe devtools database compass
bytebabe devtools database pgadmin
bytebabe devtools database mysql
bytebabe devtools database all
bytebabe devtools database list

# Browsers
bytebabe devtools browser chrome
bytebabe devtools browser firefox
bytebabe devtools browser brave
bytebabe devtools browser edge
bytebabe devtools browser vivaldi
bytebabe devtools browser all
bytebabe devtools browser list

# API tools
bytebabe devtools api --test
bytebabe devtools api --docs all
bytebabe devtools api --proxy
bytebabe devtools api --gui

# Global aliases
bytebabe dt at                          # devtools terminal atuin
bytebabe atuin                          # devtools terminal atuin
```

### ⚙️ System Management
```bash
# Package management (aliases: in/i, up, rm/purge)
bytebabe prime install package-name
bytebabe prime upgrade                 # --native|--flatpak|--snap|--all --dry-run -y
bytebabe prime remove package-name
bytebabe prime remove --purge package-name
bytebabe prime remove --complete package-name
bytebabe prime search docker            # busca nativo + flathub (alias: find)
bytebabe prime seek "TODO" src         # busca texto nos arquivos (alias: grep/g)
bytebabe prime seek -i erro . --glob '*.sh'  # busca com filtros
bytebabe prime outdated                 # atualizações pendentes
bytebabe prime why libssl3              # por que o pacote está instalado
bytebabe prime health                   # saúde do pkg manager (locks/órfãos/broken)
bytebabe prime snapshot export          # manifesto de pacotes (import/list/show)

# Auditing and firewall (aliases: fw)
bytebabe prime scan system
bytebabe prime scan security
bytebabe prime scan ports
bytebabe prime scan malware
bytebabe prime scan updates
bytebabe prime scan network
bytebabe prime scan firewall
bytebabe prime scan services
bytebabe prime firewall status
bytebabe prime firewall enable
bytebabe prime firewall disable
bytebabe prime firewall list
bytebabe prime firewall install
bytebabe prime firewall add
bytebabe prime firewall remove
bytebabe prime firewall reset
bytebabe prime firewall setup

# Quarantine (aliases: q)
bytebabe prime quarantine list
bytebabe prime quarantine isolate <file> [--force]
bytebabe prime quarantine restore <hash>
bytebabe prime quarantine remove <hash>
bytebabe prime quarantine analyze <hash>

# System utilities
bytebabe prime clean basic
bytebabe prime clean deep    # also cleans unused Flatpak runtimes and cache
bytebabe prime backup create <source> <destination>
bytebabe prime backup restore <backup_file> <target>
bytebabe prime backup list [dir]
bytebabe prime network
bytebabe prime log system
bytebabe prime log monitor
bytebabe prime log service <name> [lines]
bytebabe prime log clear
bytebabe prime service scan
bytebabe prime service activate <service>
bytebabe prime service terminate <service>
bytebabe prime service reboot <service>
bytebabe prime service diagnose <service>
bytebabe prime list --packages --all
bytebabe prime list --services
bytebabe prime info <package>
bytebabe prime info files <package>
bytebabe prime info deps <package>
bytebabe prime stats
bytebabe prime stats interactive

# System overview (OS, hardware, disk, environment, network)
bytebabe prime sysinfo
bytebabe prime sys
bb prime sys

# Extra
bytebabe prime neo
bytebabe prime help
```

### 🌐 Backend Development
```bash
# Backend environment and runtimes
bytebabe backend setup
bytebabe backend setup node python
bytebabe backend install node
bytebabe backend install python
bytebabe backend install java
bytebabe backend install spring
bytebabe backend install express
bytebabe backend list
bytebabe backend help

# Spring Boot (subcommands)
bytebabe spring new -n my-api -p com.example.api       # alias: create
bytebabe spring config init
bytebabe spring config set-base com.example
bytebabe spring config set-default service com.example.service
bytebabe spring config show
bytebabe spring g crud -n User -p com.example.api.user  # alias: generate
bytebabe spring g controller -n UserController -p com.example.api.controller
bytebabe spring g service -n UserService
bytebabe spring g repository -n UserRepository
bytebabe spring g entity -n User
bytebabe spring g dto -n UserDTO
bytebabe spring g mapper -n UserMapper
bytebabe spring g exception-handler
bytebabe spring g security
bytebabe spring g all User
bytebabe spring run
bytebabe spring build
bytebabe spring test
bytebabe spring test service
bytebabe spring test controller
bytebabe spring test run
bytebabe spring clean
bytebabe spring template list
bytebabe spring template add
bytebabe spring dependency list                          # alias: dep
bytebabe spring dependency add
bytebabe spring dependency remove
bytebabe spring profile list
bytebabe spring profile create
bytebabe spring profile set-active
bytebabe spring generator list                           # alias: gen
bytebabe spring generator add
bytebabe spring generator remove
bytebabe spring generator edit
bytebabe spring docs setup
bytebabe spring docker setup
bytebabe spring docker build
bytebabe spring docker up
bytebabe spring docker down
bytebabe spring security audit run
bytebabe spring security audit fix
bytebabe spring security audit report
bytebabe spring security scan deps
bytebabe spring security scan code
bytebabe spring security scan docker
bytebabe spring security setup oauth
bytebabe spring security setup jwt
bytebabe spring security setup keycloak
bytebabe spring monitor setup prometheus
bytebabe spring monitor setup grafana
bytebabe spring monitor setup elk
bytebabe spring monitor metrics enable
bytebabe spring monitor metrics custom
bytebabe spring monitor metrics export
bytebabe spring monitor logs setup
bytebabe spring monitor logs analyze
bytebabe spring monitor logs export
bytebabe spring monitor alerts setup
bytebabe spring monitor alerts add
bytebabe spring monitor alerts list
bytebabe spring deploy k8s setup
bytebabe spring deploy k8s apply
bytebabe spring deploy k8s rollback
bytebabe spring deploy cloud aws
bytebabe spring deploy cloud gcp
bytebabe spring deploy cloud azure
bytebabe spring help
```

### 🎨 Frontend Development
```bash
# Setup and project creation
bytebabe frontend setup
bytebabe frontend new react my-app      # alias: create
bytebabe frontend new vue my-app
bytebabe frontend new angular my-app
bytebabe frontend new next my-app
bytebabe frontend new svelte my-app

# Features and generators
bytebabe frontend add tailwind
bytebabe frontend add redux
bytebabe frontend add router
bytebabe frontend add i18n
bytebabe frontend g component UserProfile    # aliases: generate, g component/c
bytebabe frontend g service Auth
bytebabe frontend g store Auth
bytebabe frontend g hook useAuth
bytebabe frontend g guard AuthGuard

# Lifecycle
bytebabe frontend install                   # alias: i; defaults to deps
bytebabe frontend install deps
bytebabe frontend install dev <packages...>
bytebabe frontend test                      # alias: t
bytebabe frontend test watch
bytebabe frontend test coverage
bytebabe frontend build                     # alias: b
bytebabe frontend build prod
bytebabe frontend serve                     # alias: s
bytebabe frontend serve prod
bytebabe frontend help
```

### 🔌 API Development
```bash
# JSON server for tests
bytebabe flux server                        # default port 3000
bytebabe flux server 8080

# Requests (URLs must include http:// or https://)
bytebabe flux get https://api.github.com/zen
bytebabe flux get https://api.example.com/users -q 'limit=10' -o users.json
bytebabe flux post https://api.example.com/users -d '{"name":"John"}' --json
bytebabe flux put https://api.example.com/users/1 -d '{"name":"Jane"}'
bytebabe flux delete https://api.example.com/users/1 --force
bytebabe flux get https://api.example.com/users -H 'Authorization: Bearer <token>' -i -v
bytebabe flux get https://api.example.com/users --loading dots

# History and help
bytebabe flux history
bytebabe flux help
bytebabe flux get --help
```

### 💻 IDE Management
```bash
# Direct IDE commands
bytebabe ide vscode
bytebabe ide zed
bytebabe ide sublime
bytebabe ide toolbox
bytebabe ide intellij
bytebabe ide pycharm
bytebabe ide clion

# Advanced forms
bytebabe ide install vscode
bytebabe ide run code
bytebabe ide status zed
bytebabe ide list
bytebabe ide help

# Bare command opens the interactive menu (including `all`)
bytebabe ide
```

### ☁️ Azure DevOps
```bash
# One-shot setup (CLI + extension + login + org/project defaults)
bytebabe azure setup minha-org 'Meu Projeto'
# Org/project are saved to ~/.config/bytebabe/azure.json (0600, multi-org aware) as well as az devops configure

bytebabe az install
bytebabe az login
bytebabe az login minha-org
bytebabe az login --pat https://dev.azure.com/minha-org
bytebabe az setup --login minha-org 'Meu Projeto'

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
bytebabe az merge 20 merge
bytebabe az merge 20 squash

# Remote PR CRUD (create/read/edit/delete/merge/use/current)
bytebabe az pr create "Minha alteração" main
bytebabe az pr list
bytebabe az pr read 368139
bytebabe az pr edit 368139 --title "Novo título"
bytebabe az pr delete 368139
bytebabe az pr merge 368139
bytebabe az pr use 368139        # also: ativo, active
bytebabe az pr current           # also: atual
bytebabe azure pr "Minha alteração" main

# PR management: show, reviewer, vote, update
bytebabe az pr-manage show --id 20
bytebabe az pr-manage reviewer add --id 20 --reviewers pessoa@empresa.com
bytebabe az pr-manage set-vote --id 20 --vote approve
bytebabe az pr-manage update --id 20 --status abandoned

# List, search, filter, group and report PRs
bytebabe azure prs
bytebabe az prs "vivo"
bytebabe az prs --author "Gustavo"
bytebabe az prs --mine
bytebabe az prs --type fix
bytebabe az prs --status active
bytebabe az prs --group
bytebabe az prs --by-author
bytebabe az prs --by-target
bytebabe az prs --stats

# Projects and repositories
bytebabe azure projects minha-org       # alias: proj
bytebabe az project show --project 'Meu Projeto'
bytebabe az project create --name 'Meu Projeto'
bytebabe az repo list --project 'Meu Projeto' --output table
bytebabe az repo create --name meu-repo --project 'Meu Projeto'
bytebabe az repo ref list --repository meu-repo
bytebabe az repo policy list --repository-id <id> --output table
bytebabe az branches meu-repo            # aliases: br, refs
bytebabe az tags meu-repo                # alias: tag

# Pipelines and runs (aliases: pipes, pipeline-list, pipe-list, pipe-repo, runs, pipe-runs)
bytebabe az pipes
bytebabe az pipes jenkins
bytebabe az pipes --folder '\\Jenkins'
bytebabe az pipe-repo
bytebabe az pipe-repo outro-repo
bytebabe az pipes --repo
bytebabe az runs
bytebabe az runs --top 20 --result failed
bytebabe az runs "merge-validator"
bytebabe az run-repo
bytebabe az run-repo outro-repo --top 20

# Full passthrough groups
bytebabe azure pipeline list --output table
bytebabe azure pipeline run --name meu-pipeline --branch main
bytebabe azure pipeline runs show --id 42
bytebabe azure boards work-item create --type Task --title 'Minha tarefa'
bytebabe azure boards work-item show --id 123
bytebabe azure boards query --wiql 'SELECT [System.Id] FROM WorkItems'
bytebabe az artifacts universal publish --feed meu-feed --name meu-pacote --version 1.0.0 --path ./dist
bytebabe az artifacts universal download --feed meu-feed --name meu-pacote --version 1.0.0 --path ./pacote
bytebabe az devops team list --project 'Meu Projeto' --output table
bytebabe az devops user list --output table
bytebabe az cli account list --output table
bytebabe az cli group list --output table
bytebabe az cli vm list --output table
bytebabe az --help
```

> All 12 top-level aliases are accepted: `azure`, `ado`, `az`, `azdo`, `azuredevops`, `azdevops`, `azuredev`, `azdev`, `azuredevop`, `azdevop`, `azuredevopshelp`, `azdevopshelp`.

### 🚀 Server Management
```bash
# Start, stop, inspect and configure servers
bytebabe servers up                     # alias: start
bytebabe servers up nginx
bytebabe servers down                   # alias: stop
bytebabe servers down nginx
bytebabe servers status
bytebabe servers status nginx
bytebabe servers setup                  # alias: init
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

# Help
bytebabe agent help
```

### 🔌 MCP Server

A [Model Context Protocol](https://modelcontextprotocol.io/) server lets AI
assistants call the CLI directly over stdio. It exposes one tool per command and the
`bytebabe://modules` resource with the command catalog.

Install the server dependencies (Node.js 18+) and check the setup:

```bash
cd mcp && npm install && npm test
bytebabe mcp status
bytebabe mcp help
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

Available tools:

```text
bytebabe_hello       bytebabe_init        bytebabe_alias       bytebabe_frontend
bytebabe_backend     bytebabe_spring      bytebabe_servers     bytebabe_db
bytebabe_datavision  bytebabe_edit        bytebabe_ide         bytebabe_devtools
bytebabe_docker      bytebabe_prime       bytebabe_gh          bytebabe_azure
bytebabe_sonar       bytebabe_agent       bytebabe_flux        bytebabe_help
bytebabe_whim        bytebabe_version     bytebabe_run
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

### 🗺️ Whimsical Tracking Map

`whim` reads a Whimsical board through the remote MCP server and turns red
tracking checks into an actionable list. Authenticate once (for opencode,
`opencode mcp auth whimsical`) or export `WHIM_ACCESS_TOKEN`.

```bash
bytebabe whim status
bytebabe whim use "https://whimsical.com/mutant753/b2x-app-suporte-recarga-5-0-2-nivel-v2-MseQPFsBQHximsFCUcgXw8"
bytebabe whim list
bytebabe whim list --section Sucesso
bytebabe whim list --all
bytebabe whim show 1
bytebabe whim show <event-id>
bytebabe whim prompt
bytebabe whim prompt --out .bytebabe/whim/taqueamentos.md --refresh
```

A pending event is a `shape:*` event whose nearest red `check-circle-08` sits in
the same section. Events and checks outside any section (legends/samples) are
kept in separate lists and never counted as pending. `prompt` writes one
Markdown file with the summary, pending checklist and full event details, then
copies it to the clipboard when `wl-copy`, `xclip`, `xsel`, `pbcopy` or
`clip.exe` is available.

### 📊 Code Quality (SonarQube)
Credentials are required for every query: run `bytebabe sonar login` once
(interactive, token validated and saved with `600` in
`~/.config/bytebabe/sonar.json`). Running `bytebabe sonar` with no arguments
shows the styled module help, and `bytebabe sonar --version` prints the module version.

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
bytebabe sonar issues --no-color

# Day-to-day overview: gate, coverage, duplication,
# open issues (type/severity counts) and security hotspots
bytebabe sonar overview            # aliases: resumo, painel, ov

# Explicit project override (multi-project workflows)
bytebabe sonar gate -p proj_backend
bytebabe sonar issues 42 proj_frontend

# Project list: keys in projects[], active in activeProject (sonar.json);
# add only appends to the list, use/set/next/prev switch the active one
bytebabe sonar project                     # list (marks the active one) — alias: proj
bytebabe sonar project current
bytebabe sonar project add proj_front      # append to the list only
bytebabe sonar project next                # cycle to the next project
bytebabe sonar project prev                # cycle to the previous one
bytebabe sonar project search proj         # interactive pick from the list
bytebabe sonar project use proj_back
bytebabe sonar project set                 # use auto-detected key from cwd
bytebabe sonar project remove proj_front
bytebabe sonar project validate proj_front

# Pull requests, scoped to the active project (alias: pull)
bytebabe sonar pr                          # help
bytebabe sonar pr list
bytebabe sonar pr add 42                   # append to the list only
bytebabe sonar pr remove 42
bytebabe sonar pr use 42                   # switch (number joins the list)
bytebabe sonar pr search                   # interactive pick from the list
bytebabe sonar gate                        # analyzes the active PR

# Details of one issue / rule metadata / rule search
bytebabe sonar show <issue-key>            # alias: issue
bytebabe sonar rule <rule-key>
bytebabe sonar rules security

# Metrics, quality gate and security hotspots
bytebabe sonar metrics
bytebabe sonar gate
bytebabe sonar hotspots

# Module help and version
bytebabe sonar
bytebabe sonar help
bytebabe sonar --help
bytebabe sonar version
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
bytebabe byteedit file.txt

# Greeting message
bytebabe hello

# Aliases (note: `e` means export, not edit)
bytebabe alias list                       # alias: ls
bytebabe alias add gp 'git push'          # alias: a
bytebabe alias remove gp                  # alias: rm
bytebabe alias search git                 # alias: s
bytebabe alias export my_aliases.json     # alias: e
bytebabe alias import my_aliases.json     # alias: i
bytebabe alias category dev               # alias: c
bytebabe alias template list              # alias: t ls
bytebabe alias template apply git
bytebabe alias template show git
bytebabe alias backup create              # alias: b create
bytebabe alias backup list
bytebabe alias backup restore aliases.bak
bytebabe alias analyze
bytebabe alias analyze --detailed
bytebabe alias analyze --export relatorio.txt
bytebabe alias help

# Saved database connections (alias: dv)
bytebabe dv list
```

### ❓ Help & Version
```bash
# General help (also accepts h, -h and --help)
bytebabe help
bytebabe h
bytebabe -h
bytebabe --help

# Detailed help for a command
bytebabe devtools --help
bytebabe frontend --help
bytebabe azure --help
bytebabe sonar --help

# CLI version (also accepts -v)
bytebabe --version
bytebabe -v
```

## 📦 Module Overview

| Module | Aliases | Commands |
|--------|---------|----------|
| `hello` | — | no arguments |
| `init` | — | no arguments (interactive bootstrap) |
| `edit` | `byteedit` | `<file>` |
| `alias` | — | `help`, `list\|ls`, `add\|a`, `remove\|rm`, `search\|s`, `export\|e`, `import\|i`, `category\|c`, `template\|t` (`help`, `list\|ls`, `apply`, `show`), `backup\|b` (`help`, `create`, `list\|ls`, `restore`), `analyze\|an` (`help`, `--detailed`, `--export`) |
| `frontend` | — | `help`, `setup`, `new\|create`, `add`, `generate\|g` (`component\|c`, `service\|s`, `store`, `hook`, `guard`), `install\|i`, `test\|t`, `build\|b`, `serve\|s` |
| `backend` | — | `help`, `setup`, `install`, `list` |
| `spring` | — | `help`, `new\|create`, `config`, `generate\|g`, `run`, `build`, `test`, `clean`, `template`, `dependency\|dep`, `profile`, `generator\|gen`, `docs`, `docker`, `security`, `monitor`, `deploy` |
| `ide` | — | `help`, `vscode`, `zed`, `sublime`, `toolbox`, `intellij`, `pycharm`, `clion`, `install`, `run`, `status`, `list` |
| `devtools` | `dev` | `help\|h`, `terminal\|term\|t`, `database\|db\|d`, `browser\|bwsr\|b`, `api\|api-tools\|a`, `docker\|install-docker` |
| `git` | — | `status`; bare command opens the interactive menu (profile, staging, commit wizard, branches, push, history, settings) |
| `gh` | `github` | `help`, `clone`, `create`, `commit`, `push`, `pull`, `branch`, `branches`, `checkout`, `pr`, `prs`, `merge`, `status`, `create-template`, `setup-actions`, `protect-branch`, `release`, `issues`, `issue-create`, `pages`, `clone-all` |
| `azure` | `ado`, `az`, `azdo`, `azuredevops`, `azdevops`, `azuredev`, `azdev`, `azuredevop`, `azdevop`, `azuredevopshelp`, `azdevopshelp` | `help`, `install\|i`, `setup`, `login\|auth`, `pr`, `prs\|pr-list\|search-pr\|pr-search\|find-pr`, `merge`, `pr-manage`, `projects\|proj`, `project`, `repo`, `branches\|br\|refs`, `tags\|tag`, `pipelines\|pipes\|pipeline-list\|pipe-list`, `pipe-repo\|pipeline-repo`, `runs\|pipeline-runs\|pipe-runs\|pipes-runs`, `run-repo\|pipeline-run-repo`, `pipeline`, `boards`, `artifacts`, `devops`, `cli`, `config\|cfg\|c`, `projeto`, `repositorio`, `pr-local\|pull-request` |
| `sonar` | `sq`, `sonarqube` | `help`, `version`, `login`, `project\|proj`, `pr\|pull`, `overview\|resumo\|painel\|ov`, `issues`, `show\|issue`, `rule`, `rules`, `metrics`, `gate`, `hotspots` |
| `servers` | — | `up\|start`, `down\|stop`, `status`, `setup\|init` |
| `docker` | — | `help`, `containers\|c\|cont`, `images\|image\|i\|img`, `volumes\|volume\|v\|vol`, `compose\|co`, `clean`, `stats` |
| `db` | — | `setup`, `install`, `start\|up`, `stop\|down`, `status`, `log` |
| `datavision` | `dv` | `help`, `connect`, `add`, `list`, `remove`, `edit`, `import`, `export` |
| `flux` | — | `help`, `get`, `post`, `put`, `delete`, `history`, `server` |
| `prime` | `pm` | `help`, `install\|in\|i`, `upgrade\|up`, `remove\|rm\|purge`, `scan`, `firewall\|fw`, `quarantine\|q`, `clean`, `backup`, `network\|net`, `log`, `service\|svc`, `list\|ls`, `info`, `stats`, `sysinfo\|sys`, `neo` |
| `agent` | — | `help`, `init`, `update`, `status`, `remove` |
| `mcp` | — | `help`, `status`; MCP tools `bytebabe_<module>` and `bytebabe_run` |
| `whim` | — | `help`, `status`, `use <url\|id>`, `list [--section <texto>\|--all\|--refresh]`, `show <n\|id> [--refresh]`, `prompt [--out <arquivo>\|--refresh]` |
| `help` | `h`, `-h`, `--help` | global command help |
| `--version` | `-v` | version, OS, shell and uptime |

Global shell aliases expand before dispatch: `dev` → `devtools`, `dt`/`term` → `devtools terminal`, `atuin` → `devtools terminal atuin`, `database`/`utils` are shipped but have no top-level dispatch. Module aliases listed above are accepted in place of the canonical name (e.g. `bytebabe pm sysinfo`, `bytebabe az prs`).

## 🛠️ Configuration

ByteBabe can be customized through:
- `~/.config/bytebabe/config.json` - General settings
- `~/.config/bytebabe/themes/` - Custom themes
- `~/.config/bytebabe/plugins/` - User plugins
- `~/.config/bytebabe/azure.json` - Azure DevOps defaults (0600)
- `~/.config/bytebabe/sonar.json` - SonarQube credentials and project/PR lists (0600)
- `$HOME/.bytebabe/aliases.json` - User aliases (shipped defaults live in `lib/core/aliases.json`)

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
