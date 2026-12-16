╔══════════════════════════════════════════════╗
║             BYTEBABE CHANGELOG               ║
╚══════════════════════════════════════════════╝

All notable changes to ByteBabe CLI will be documented in this cyberpunk-styled changelog.

## Latest Changes

## [Unreleased]

### Added
- Módulo `bytebabe whim`: lê um board de taqueamento do Whimsical via MCP remoto e lista eventos com check vermelho (`check-circle-08`), com `status`, `use <url|id>`, `list [--section] [--all] [--refresh]`, `show <n|id>`, `prompt [--out]` e `help`
- `mcp/src/whim-client.js`: cliente MCP com paginação por cursor, parsers CSV/annotations, associação de check ao evento mais próximo na mesma seção e renderer Markdown; separa eventos/checks fora de seções (`outsideEvents`/`outsideChecks`) para não contar legendas como pendentes
- `bytebabe whim prompt` gera um Markdown único com resumo, pendentes e detalhes completos, grava com permissão `600` e copia para o clipboard quando disponível
- Config/cache do `whim` em `~/.config/bytebabe/whim.json` e `~/.cache/bytebabe/whim/`, com escrita atômica e permissão `600`; auth via `WHIM_ACCESS_TOKEN`, `WHIM_AUTH_FILE` ou auth do opencode
- Ferramenta `bytebabe_whim` no catálogo MCP
- Spec `spec/modules/whim.md`, cenário BDD, change SDD, tópico Writerside, README e testes com fixture (`mcp/test/whim.test.js`)

### Fixed
- `whim status` não pagina mais o board inteiro: usa `maxPages: 1` e responde sem rede quando o board ainda não está configurado
- A associação de checks não produz mais `NaN`: eventos passaram a carregar `width`/`height` para o cálculo de centro

## [1.8.0] - 2026-11-28

### Added
- `bytebabe azure setup/login <org>` também salva organização e projeto em `~/.config/bytebabe/azure.json` (JSON 600, escrita atômica; respeita o schema multi-organização com `activeOrganization`/`organizations[]`), mantendo os defaults do `az devops configure`
- `bytebabe azure config`: CRUD local legível de projetos (`projeto`), repositórios (`repositorio`) e PRs (`pr`) no `azure.json` — `listar`/`adicionar`/`remover`/`usar`/`atual` (alias antigos `p`/`r`/`l`/`a`/`d`/`u`/`c` mantidos), `--org <organização>` e `--repo <repositório>` para o escopo dos PRs; opera apenas no arquivo local, sem chamar o `az`
- Atalhos legíveis para o config local: `az projeto`, `az repositorio` e `az pr-local`
- `bytebabe azure pr` agora é CRUD completo: `create`, `list`, `read/show`, `edit/update`, `delete`, `merge`, `use` e `current`; a forma curta `bytebabe az pr "título" [base]` continua criando
- `pr create` salva o novo ID como ativo no `azure.json`; `pr delete` o remove; `pr read/edit/delete` usam o PR ativo quando nenhum ID é informado
- `bytebabe azure pipelines` (aliases `pipes`, `pipeline-list`, `pipe-list`) lista pipelines do projeto ativo em tabela compacta, com `--top`, `--name`, `--folder`, filtro livre, `--org`/`--project` e paginação via `less`
- `bytebabe az pipe-repo` / `az run-repo` (ou `--repo` sem valor) filtra pipelines/execuções pelo repositório ativo do `azure.json`; `--repo outro-repo` aceita outro repositório
- `bytebabe azure runs` (aliases `pipeline-runs`, `pipe-runs`, `pipes-runs`) lista execuções recentes com `--top`, `--status`, `--result`, `--branch` e filtro por pipeline
- `branches`, `tags`, `projects`, `prs` e `pr` agora usam organization/project/repository ativos do `azure.json` quando não informados; argumentos explícitos continuam tendo prioridade
- Servidor MCP do ByteBabe em `mcp/` (Node.js + `@modelcontextprotocol/sdk`, transporte stdio): uma ferramenta `bytebabe_<modulo>` para cada módulo da CLI, `bytebabe_run` para nomes canônicos/aliases e o recurso `bytebabe://modules` com o catálogo de comandos
- Execução segura dos módulos com `spawn` sem shell, allowlist de comandos, `stdin` fechado por padrão, timeout configurável (1–120s), limite de 512 KiB e remoção de ANSI
- Comando `bytebabe mcp` com `status` (Node.js, entrypoint e dependências) e `help`, refletido no help global
- Spec `spec/modules/mcp.md`, documentação em `mcp/README.md`, cenário BDD e testes de integração com client MCP real (`npm test` em `mcp/`)
- README com inventário completo de comandos, aliases, módulos e configuração do servidor MCP

### Fixed
- `branches`/`tags` voltaram a renderizar refs quando o `az` retorna uma lista diretamente (o parser só aceitava `{value: [...]}` e descartava os dados em silêncio)
- `merge` não envia mais `--project`/`--repository` ao `az repos pr update`, que aceita apenas `--organization` nesse subcomando
- `merge` sem ID usa o PR ativo salvo no `azure.json` antes de procurar o PR da branch atual

### Changed
- Writerside sincronizado com a CLI: `b.tree` corrigido, tópicos faltantes criados e comandos obsoletos removidos da navegação
- Versão do CLI, do pacote npm e do servidor MCP atualizada para `1.8.0`

## [1.7.0] - 2026-11-16

### Added
- Módulo `bytebabe agent`: gera knowledge pack de IA em `.bytebabe/SKILL.md` (inglês, formato de skill universal) com o mapa de comandos da CLI, procedures e contratos de segurança; subcomandos `init/update/status/remove`
- Módulo `bytebabe sonar` (alias `sq`): consultas somente leitura ao SonarQube — `login` (token validado e salvo em `~/.config/bytebabe/sonar.json`, JSON com 600 e escrita atômica, parseado com `jq`; config antigo em key=value é ignorado com aviso único), `overview` (TUI do painel geral do dia a dia: portão, cobertura/duplicação, LOC, score de saúde, apontamentos por tipo/severidade e hotspots por risco, com atalhos interativos `[1]` apontamentos, `[2]` hotspots, `[3]` métricas, `r` atualizar e `q` sair; aliases `resumo`/`painel`/`ov`), `issues` (dashboard de portão/coverage/duplicação + apontamentos com explicação das regras), `show`, `rule`, `rules`, `metrics`, `gate` e `hotspots`; opções `--somente-resumo` e `--sem-cores`; banner por subcomando, limpeza do terminal no momento da renderização dos dashboards (sem resíduo de banner/spinners), tabelas coloridas por severidade/status, barras de percentual em `metrics` e `bytebabe sonar` sem argumentos exibe o helper com versão e aviso de login; multi-projeto com autodetecção de `sonar-project.properties`/`.sonarcloud.properties` (sobe diretórios pais), override `-p/--projeto`, gestão de projetos em lista (`project`/`proj`: `list`, `next`/`prev` para alternar o ativo, `current`, `search`, `add` (só lista), `remove`, `use`/`set` (troca o ativo, com autodetecção quando sem chave) e `validate`; `projects[]` e `activeProject` no `sonar.json`) e pull requests por projeto (`pr`/`pull`: `list`, `add`, `remove`, `search` interativo e `use <numero>`; `prs[]` e `activePr` por projeto no `sonar.json`, fallback `defaultPullRequest`)

## [1.6.0] - 2026-11-05

### Added
- Resultado dos grupos completos do Azure (ex.: `bytebabe az project show`) exibido em tabela em vez de JSON cru: objetos aparecem como CAMPO/VALOR achatado com notação de ponto, listas como tabela colunar e nulos como `—`
- Comando `bytebabe az branches` (alias `br`/`refs`): branchs de um repositório em tabela compacta (branch, commit, autor), ordenada e paginada com `less`

## [1.5.0] - 2026-10-30

### Added
- Pasta `spec/` com PRD, arquitetura, specs dos 11 módulos, cenários BDD e templates SDD/OpenSpec

### Fixed
- Erros de sintaxe em `lib/core/tui/docker_dialogs.sh`, `lib/core/tui/spring_dialogs.sh`, `lib/backend/spring/deployment.sh` e `lib/pkg/quarantine/main.sh`

### Changed
- README com link para as specs do produto e módulos
- Refatoração incremental para centralizar helpers em `lib/core/` e padronizar o contrato de source/dispatch dos comandos
- Docker, Flux, Spring e Frontend passam a usar um único dispatcher canônico, com duplicatas arquivadas em `archive/legacy/`
- Frontend detecta npm, pnpm, yarn e bun via `detect_node_pkg_manager`
- Suíte ampliada para 244 testes em 20 arquivos, com CI de sintaxe e testes
- TUI antiga em `dialog` arquivada em `archive/legacy/core/` por não ter chamadores
- Criação de containers/imagens Docker sem `eval`, usando arrays de argumentos
- Gerenciamento de volumes Docker (`ls`, `create`, `inspect`, `rm`, `prune`) com menu e comandos diretos
- Módulos Spring de segurança, monitoramento e deploy conectados ao entrypoint, com relatórios, scans e exportação de logs/métricas
- Módulos de `pkg` e `devtools` passam a ser source-safe; `prime` despacha backup/log/service/list/info/quarantine/stats e retorna `1` em comando inválido
- Entrypoints `db`, `servers`, `json-server`, `git` e `datavision` não usam mais `exit` em funções reutilizáveis
- Falhas em `servers_services`, `db_services`, `clean`, `neo` e `check_root` propagam status sem encerrar o shell
- Todos os comandos reorganizados em pastas com `main.sh` (`commands/<nome>/main.sh`), seguindo o padrão de `backend` e `git`
- `bin/bytebabe` atualizado com novos caminhos de entrypoint e versão 1.5.0

## [1.4.0] - 2026-10-26

### Added
- Suporte a Atuin no módulo de terminal (`bytebabe devtools terminal atuin`)
- Aliases globais para `devtools`, `dev`, `dt`, `term` e `atuin`
- Nova lista de comandos no help global e comandos `help`/`h`
- Instalação de dependências por gerenciador de pacotes (apt, dnf, yum, pacman, zypper, apk)

### Fixed
- Resolução do `BASE_DIR` quando o CLI é executado via symlink
- Instalação local e extração de tarball com diretório raiz no `install.sh`
- Roteamento dos comandos `init` e `frontend`
- Cores ausentes (`CYBER_GRAY`) no help

### Changed
- Versão do CLI atualizada para 1.4.0
- Repositório e URLs apontando para `bytebabe-cli`

### 2025-04-04 
-  Atualização automática do repositório - 2025-04-04 16:57:21

### 2025-04-04 
-  docs prime module

### 2025-04-04 
-  Merge pull request #9 from mrpunkdasilva/update-bytebabe-changelog

### 2025-04-04 
-  docs: Update ByteBabe Changelog

### 2025-04-04 
-  Merge pull request #8 from MatheusVict/feat-add-elixir-suport

### 2025-04-04 
-  fix: typo

### 2025-04-04 
-  fix: fix typo

### 2025-04-04 
-  feat: add phoenix elixir framework to the list

### 2025-04-04 
-  feat: add elixir install to backend

### 2025-04-03 
-  Atualização automática do repositório - 2025-04-03 20:20:54

### 2025-04-03 
-  Atualização automática do repositório - 2025-04-03 19:07:51

### 2025-04-03 
-  Merge remote-tracking branch 'origin/main'

### 2025-04-03 
-  Atualização automática do repositório - 2025-04-03 19:07:21

### 2025-04-03 
-  Merge pull request #7 from mrpunkdasilva/doc

### 2025-04-03 
-  changes

### 2025-04-03 
-  feat(docs): add Flux API Studio documentation

### 2025-04-03 
-  docs: add troubleshooting documentation section

### 2025-04-03 
-  docs: adiciona tópicos futuros do módulo security

### 2025-04-03 
-  docs: adiciona documentação completa do módulo servers

### 2025-04-03 
-  docs: adiciona documentação do módulo de administração do sistema

### 2025-04-03 
-  docs: atualiza documentação do módulo DevTools

### 2025-04-03 
-  docs: add git module documentation suite

### 2025-04-03 
-  docs: add firewall module documentation suite

### 2025-04-03 
-  docs: add database module documentation suite

### 2025-04-03 
-  docs: add core modules documentation page

### 2025-04-03 
-  docs: addded docs

### 2025-04-03 
-  docs: remove incorrect project initialization example

### 2025-04-03 
-  added firewall module

### 2025-04-03 
-  Merge remote-tracking branch 'origin/main'

### 2025-04-03 
-  added automated pr

### 2025-04-03 
-  Merge pull request #6 from mrpunkdasilva/update-bytebabe-changelog

### 2025-04-03 
-  docs: Update ByteBabe Changelog

### 2025-04-03 
-  Merge remote-tracking branch 'origin/main'

### 2025-04-03 
-  action pulish bytebe

### 2025-04-03 
-  Merge pull request #5 from mrpunkdasilva/update-bytebabe-changelog

### 2025-04-03 
-  docs: Update ByteBabe Changelog

### 2025-04-03 
-  changes actions

### 2025-04-03 
-  changes

### 2025-04-03 
-  changes

### 2025-04-03 
-  changes

### 2025-04-03 
-  feat(core): add automated cyberpunk-styled changelog generator

### 2025-04-03 
-  changes

### 2025-04-03 
-  changes

### 2025-04-03 
-  Merge remote-tracking branch 'origin/main'

### 2025-04-03 
-  changes

### 2025-04-03 
-  docs: update README with comprehensive project overview and setup guide

### 2025-04-02 
-  Update README.md

### 2025-04-02 
-  Delete bin/~ directory

### 2025-04-02 
-  aaaaaaaaaaaaaaaaaa

### 2025-03-31 
-  changes

### 2025-03-31 
-  changes

### 2025-03-31 
-  changes

### 2025-03-31 
-  changes

### 2025-03-31 
-  changes

### 2025-03-31 
-  changes

### 2025-03-31 
-  changes

### 2025-03-31 
-  changes

### 2025-03-31 
-  changes

### 2025-03-31 
-  changes

### 2025-03-31 
-  changes

### 2025-03-31 
-  changes

### 2025-03-31 
-  changes

### 2025-03-31 
-  finished

### 2025-03-31 
-  updated

### 2025-03-30 
-  Merge remote-tracking branch 'origin/main'

### 2025-03-30 
-  added ui docker

### 2025-03-30 
-  added helpers docker

### 2025-03-30 
-  added images management

### 2025-03-30 
-  added docker commands

### 2025-03-30 
-  added containers service

### 2025-03-30 
-  Update README.md

### 2025-03-30 
-  changes

### 2025-03-30 
-  finished git services

### 2025-03-30 
-  added show time machine git ui service

### 2025-03-29 
-  added push controller git

### 2025-03-29 
-  new changes

### 2025-03-29 
-  feat: changes

### 2025-03-29 
-  feat: added new menu, new logic

### 2025-03-29 
-  aaaaaaaaaaaa

### 2025-03-29 
-  feat: added commit wizzard

### 2025-03-29 
-  changes

### 2025-03-29 
-  added stage git services

### 2025-03-29 
-  added git ui service

### 2025-03-29 
-  added git stage service

### 2025-03-29 
-  added git profile service

### 2025-03-29 
-  added git services

### 2025-03-29 
-  testing git ui

### 2025-03-29 
-  changes

### 2025-03-29 
-  added api services

### 2025-03-29 
-  iniciando devtools api

### 2025-03-28 
-  upgrated services frontend

### 2025-03-28 
-  added services backend

### 2025-03-28 
-  initialized

### 2025-03-28 
-  added IDE services

### 2025-03-28 
-  Atualização automática do repositório - 2025-03-28 15:02:29

### 2025-03-28 
-  Atualização automática do repositório - 2025-03-28 14:57:02

### 2025-03-28 
-  Atualização automática do repositório - 2025-03-28 14:56:29

### 2025-03-28 
-  Atualização automática do repositório - 2025-03-28 14:56:17

### 2025-03-28 
-  Atualização automática do repositório - 2025-03-28 14:54:30

### 2025-03-28 
-  Atualização automática do repositório - 2025-03-28 14:48:25

### 2025-03-28 
-  added database services

### 2025-03-28 
-  dale, banco tá sendo setupaziado e criado falta só sua mãe rebolar de ladinho

### 2025-03-27 
-  aeeeee caralho filho da puta, fuck you bitch suck my balls, i gonna make  database containers

### 2025-03-27 
-  aeeeee caralho filho da puta, fuck you bitch suck my balls, i gonna make  database containers

### 2025-03-27 
-  changes

### 2025-03-27 
-  changes

### 2025-03-27 
-  added frontend setup
