# Development Tools

Install terminal tools, database GUIs, browsers and API utilities.

## Groups

| Command | Aliases | Installs |
|---|---|---|
| `bytebabe devtools terminal` | `term`, `t` | Zsh, Oh My Zsh, Spaceship, Atuin, plugins |
| `bytebabe devtools database` | `db`, `d` | TablePlus, DBeaver, Compass, pgAdmin, MySQL Workbench |
| `bytebabe devtools browser` | `bwsr`, `b` | Chrome, Firefox, Brave, Edge, Vivaldi |
| `bytebabe devtools api` | `api-tools`, `a` | curl, httpie, jq, yq, grpcurl, websocat |
| `bytebabe devtools docker` | `install-docker` | Docker (confirmation + sudo) |
| `bytebabe devtools help` | `h` | Module help |

Run `bytebabe devtools` with no arguments to open the interactive menu.

## Terminal tools

```bash
bytebabe devtools terminal zsh          # alias: z
bytebabe devtools terminal ohmyzsh      # aliases: omz, oh-my-zsh
bytebabe devtools terminal spaceship    # aliases: sp, space
bytebabe devtools terminal atuin        # aliases: altuin, at
bytebabe devtools terminal plugins      # alias: p
bytebabe devtools terminal all          # alias: a
bytebabe devtools terminal help
```

## Database GUIs

```bash
bytebabe devtools database tableplus
bytebabe devtools database dbeaver
bytebabe devtools database compass
bytebabe devtools database pgadmin
bytebabe devtools database mysql
bytebabe devtools database all
bytebabe devtools database list
```

## Browsers and API tools

```bash
bytebabe devtools browser chrome|firefox|brave|edge|vivaldi|all|list
bytebabe devtools api --test
bytebabe devtools api --docs all
bytebabe devtools api --proxy
bytebabe devtools api --gui
```

## Global aliases

```bash
bytebabe dt at
bytebabe atuin
```
