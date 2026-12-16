# Command Reference

Every command below is dispatched by `bin/bytebabe`. `bb` is a short alias for
`bytebabe`, created by the installer.

## Top-level commands

```text
alias  hello  init  git  frontend  backend  spring  servers  db
datavision|dv  edit|byteedit  ide  devtools  docker  prime|pm  gh|github
azure|ado|az|azdo|azuredevops|azdevops|azuredev|azdev|azuredevop|azdevop|azuredevopshelp|azdevopshelp
sonar|sq|sonarqube  agent  mcp  flux  whim
--version|-v  help|h|--help|-h
```

Global aliases: `frontend`, `backend`, `docker`, `git`, `database`, `utils`,
`devtools`, `dev`, `dt`, `term`, `atuin`.
`database` and `utils` are shipped but have no top-level dispatch.

## Docker

```bash
bytebabe docker containers [ls -a|running|start|stop|restart|rm|logs|inspect|shell|stats|create|help]
bytebabe docker c ls -a
bytebabe docker i --list
bytebabe docker i --prune
bytebabe docker volumes [list|create|inspect|rm|prune]
bytebabe docker compose [up|down|restart|restart-hard|logs|build|ps|exec|status|shell|clean|prune|ip|stats|validate]
bytebabe docker clean
bytebabe docker stats
bytebabe docker help
```

## Database and DataVision

```bash
bytebabe db setup
bytebabe db install postgres
bytebabe db start postgres       # alias: up
bytebabe db stop postgres        # alias: down
bytebabe db status
bytebabe db log

bytebabe datavision connect my_database
bytebabe datavision add
bytebabe datavision list
bytebabe datavision edit
bytebabe datavision remove my_database
bytebabe datavision import connections.json
bytebabe datavision export connections.json
bytebabe datavision show
bytebabe datavision search
bytebabe datavision help
```

`datavision edit` is dispatched, but its editor helper is not wired up yet.

## Git and GitHub

```bash
bytebabe git status
bytebabe git                     # interactive Git Nexus Pro
bytebabe gh clone|create|commit|push|pull|branch|branches|checkout
bytebabe gh pr|prs|merge|status|create-template|setup-actions|protect-branch
bytebabe gh release|issues|issue-create|pages|clone-all|help
```

## Development tools

```bash
bytebabe devtools terminal [zsh|ohmyzsh|spaceship|atuin|plugins|all|help]
bytebabe devtools database [tableplus|dbeaver|compass|pgadmin|mysql|all|list]
bytebabe devtools browser [chrome|firefox|brave|edge|vivaldi|all|list]
bytebabe devtools api [--test|--docs|--proxy|--gui]
bytebabe devtools docker
bytebabe devtools help
bytebabe dt at
bytebabe atuin
```

## Prime (system management)

```bash
bytebabe prime install <package>
bytebabe prime upgrade
bytebabe prime remove [--purge|--complete] <package>
bytebabe prime scan [system|security|ports|malware|updates|network|firewall|services]
bytebabe prime firewall [status|enable|disable|list|install|add|remove|reset|setup]
bytebabe prime quarantine [list|isolate|restore|remove|analyze]
bytebabe prime clean [basic|deep]
bytebabe prime backup [create|restore|list]
bytebabe prime network
bytebabe prime log [system|monitor|service|clear]
bytebabe prime service [scan|activate|terminate|reboot|diagnose]
bytebabe prime list [--packages --all|--services]
bytebabe prime info [files|deps] <package>
bytebabe prime stats [interactive]
bytebabe prime sysinfo
bytebabe prime neo
bytebabe prime help
```

## Backend and Spring Boot

```bash
bytebabe backend [setup|install|list|help]
bytebabe spring new|template|dependency|profile|config|generate|run|build|test
bytebabe spring docs|docker|clean|security|monitor|deploy|help
```

## Frontend

```bash
bytebabe frontend setup
bytebabe frontend new react|vue|angular|next|svelte <name>
bytebabe frontend add tailwind|redux|router|i18n
bytebabe frontend g component|service|store|hook|guard <name>
bytebabe frontend install|test|build|serve|help
```

## Flux (API client)

```bash
bytebabe flux server [port]
bytebabe flux get|post|put|delete <url> [flags]
bytebabe flux history
bytebabe flux help
```

## IDEs

```bash
bytebabe ide [vscode|zed|sublime|toolbox|intellij|pycharm|clion]
bytebabe ide install <ide>
bytebabe ide run <ide>
bytebabe ide status <ide>
bytebabe ide list
bytebabe ide                     # interactive menu
```

## Azure DevOps

```bash
bytebabe azure setup <org> <project>
bytebabe az install|login|setup|cli|devops|artifacts|boards
bytebabe az config [projeto|repositorio|pr] [listar|adicionar|usar|remover]
bytebabe az pr [create|list|read|edit|delete|merge|use|current]
bytebabe az pr-manage [show|reviewer|set-vote|update]
bytebabe az prs [filtros]
bytebabe az project|repo|branches|tags
bytebabe az pipes|pipe-repo|runs|run-repo
bytebabe azure pipeline|projects|prs
bytebabe azure --help
```

## Servers

```bash
bytebabe servers up [apache|nginx]
bytebabe servers down [apache|nginx]
bytebabe servers status [apache|nginx]
bytebabe servers setup
```

## SonarQube

```bash
bytebabe sonar login
bytebabe sonar issues|overview|metrics|gate|hotspots
bytebabe sonar show <issue-key>
bytebabe sonar rule <rule-key>
bytebabe sonar rules security
bytebabe sonar project [current|add|next|prev|search|use|set|remove|validate]
bytebabe sonar pr [list|add|remove|use|search]
bytebabe sonar help|version
```

## Agent and MCP

```bash
bytebabe agent init|update|status|remove|help
bytebabe mcp status
bytebabe mcp help
```

## Whim (Whimsical tracking map)

```bash
bytebabe whim status
bytebabe whim use <url|id>
bytebabe whim list [--section <texto>] [--all] [--refresh]
bytebabe whim show <n|id> [--refresh]
bytebabe whim prompt [--out <arquivo>] [--refresh]
bytebabe whim help
```

## Aliases and help

```bash
bytebabe alias [list|add|remove|search|export|import|category|template|backup|analyze|help]
bytebabe hello
bytebabe edit <file>
bytebabe byteedit <file>
bytebabe init
bytebabe help
bytebabe --version
```

Detailed examples live in the repository
[README](https://github.com/mrpunkdasilva/bytebabe-cli#readme).
