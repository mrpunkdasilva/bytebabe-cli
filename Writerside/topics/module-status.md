# Module Status

All modules below are dispatched from `bin/bytebabe` in v1.8.0.

| Module | Command | Aliases | Notes |
|---|---|---|---|
| Environment | `init` | — | Prepares the local environment |
| Greeting | `hello` | — | Prints the ByteBabe banner |
| Aliases | `alias` | — | User-defined command shortcuts |
| Editor | `edit`, `byteedit` | — | Opens the simple text editor |
| Backend | `backend` | — | Runtimes: node, python, java, spring, express |
| Spring Boot | `spring` | — | Projects, generators, tests, Docker, deploy |
| Frontend | `frontend` | — | React, Vue, Angular, Next, Svelte |
| Git | `git` | — | Direct form plus interactive Git Nexus Pro |
| GitHub | `gh` | `github` | PRs, repos, releases, Actions |
| Azure DevOps | `azure` | 11 more (see below) | Local config plus passthrough groups |
| Docker | `docker` | — | Containers, images, volumes, compose |
| Database | `db` | — | Setup, install, start/stop, status, log |
| DataVision | `datavision` | `dv` | Saved connections; interactive browser |
| Servers | `servers` | — | Apache/Nginx lifecycle and setup |
| System | `prime` | `pm` | Install, scan, firewall, backup, stats |
| Flux | `flux` | — | HTTP client and JSON test server |
| Sonar | `sonar` | `sq`, `sonarqube` | Quality gate, issues, metrics, hotspots |
| IDE | `ide` | — | VS Code, Zed, Sublime, JetBrains |
| Dev tools | `devtools` | `dt`, `dev`, `devtools` | Terminal, database GUIs, browsers, API |
| Agent | `agent` | — | AI knowledge pack in the current project |
| MCP | `mcp` | — | Model Context Protocol stdio server |
| Whim | `whim` | — | Whimsical tracking map via remote MCP |
| Help | `help` | `h`, `-h`, `--help` | General and per-module help |
| Version | `--version` | `-v` | CLI version |

Azure top-level aliases: `azure`, `ado`, `az`, `azdo`, `azuredevops`,
`azdevops`, `azuredev`, `azdev`, `azuredevop`, `azdevop`,
`azuredevopshelp`, `azdevopshelp`.

> `database` and `utils` are shipped as legacy aliases but have no top-level
> dispatch. Use `db` and `prime` instead.

Known limitation: `datavision edit` is dispatched, but its editor helper is
not wired up yet.
