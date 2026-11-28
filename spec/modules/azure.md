# Módulo Azure DevOps

## Objetivo

Encapsular o Azure CLI (`az`) em comandos curtos com saída tabelada, cobrindo o
fluxo de pull requests (criar, ler, editar, abandonar, listar, filtrar, categorizar,
mergear), visualização de pipelines/execuções e passthrough completo para os demais
grupos do `az devops`.

## Entry points

- `commands/azure/main.sh`: dispatcher com banners por subcomando.
- `lib/azure/main.sh`: coordinator que carrega as bibliotecas do domínio.
- `lib/azure/prs.sh`: CRUD de PR (`az_pr_crud`, `az_pr_show`, `az_pr_edit`, `az_pr_delete`, `az_prs`, `az_merge`), filtragem e query ao `az`.
- `lib/azure/pr_render.sh`: classificação de PRs e renderização (lista, agrupamentos, dashboard).
- `lib/azure/repos.sh`: projetos, branchs, tags e grupos de operação (`az_operations`).
- `lib/azure/pipelines.sh`: listagem de pipelines (`az_pipelines`) e execuções (`az_pipeline_runs`) com defaults do `azure.json`.
- `lib/azure/render.sh`: render genérico de respostas `az` (JSON → tabela) e runner `_az_run`.
- `lib/azure/install.sh`: instalação da CLI e decisores por distro.
- `lib/azure/config.sh`: leitura/escrita de `organization`/`project` no JSON do bytebabe, respeitando `activeOrganization`/`organizations[]` quando presentes.
- `lib/azure/helpers.sh`: verificação de CLI/extensão, git helpers e utilitários.
- `lib/azure/help.sh`: central de comandos do módulo.

Ponto de final: pr CRUD, merge, projects, branches, tags, pipelines, pipeline runs.
Passthrough intencional: operations (project, repo, pr-manage, pipeline, boards, artifacts, devops) retornam pelo render genérico de az.

## Comandos

| Comando | Aliases | Ação |
|---------|---------|------|
| `install` | `i` | Instala o Azure CLI via dnf/apt/zypper/tdnf |
| `setup` | — | Instala CLI/extensão, faz login e salva organização/projeto |
| `pr <ação> [args]` | — | CRUD de PRs: `create`, `list`, `read/show`, `edit/update`, `delete`, `merge`, `use`, `current`; forma curta `pr <título> [base]` continua criando |
| `prs [termo] [opções]` | `pr-list`, `search-pr`, `pr-search`, `find-pr` | Lista, busca, filtra, agrupa e mostra dashboard de PRs |
| `merge [id] [merge|squash]` | — | Completa o PR; sem ID, usa o PR ativo do `azure.json` ou da branch atual |
| `projects [org]` | `proj` | Lista projetos remotos em tabela compacta |
| `pipelines [filtro]` | `pipes`, `pipeline-list`, `pipe-list`, `pipe-repo` | Lista pipelines do projeto ativo em tabela compacta; `--repo` sem valor usa o repositório ativo, aceita `--top`, `--name`, `--folder`, `--org`, `--project` |
| `runs [pipeline] [opções]` | `pipeline-runs`, `pipe-runs`, `pipes-runs`, `run-repo` | Lista execuções recentes com `--top`, `--status`, `--result`, `--branch` e `--repo` |
| `config projeto <ação>` | `config project`, `cfg`, `c`, `p`, `az projeto` | CRUD local dos projetos em `azure.json`: `listar`, `adicionar`, `remover`, `usar`, `atual` (atalhos antigos mantidos); aceita `--org <organização>` |
| `config repositorio <ação>` | `config repo`, `r`, `az repositorio` | Mesmo CRUD local para repositórios (`repositories[]`/`repository` no `azure.json`) |
| `config pr <ação>` | `pull`, `az pr-local`, `az pull-request` | CRUD local de PRs por repositório (`pullRequests[<repo>].prs`/`.pr`); aceita `--org` e `--repo` |
| `project` | `repo`, `pr-manage`, `pipeline`, `boards`, `artifacts`, `devops`, `cli` | Passthrough do grupo `az` correspondente com render em tabela |
| `branches <repo>` | `br`, `refs` | Lista branchs ordenadas e paginadas |
| `tags <repo>` | `tag` | Lista tags ordenadas e paginadas |
| `help` | `--help`, `-h` | Central de comandos do módulo |

## Requisitos

- Comandos de PR MUST verificar `check_az_cli` (CLI + extensão azure-devops) e falhar com orientação.
- `pr` e `merge` sem ID MUST executar apenas dentro de um repositório Git.
- `prs --mine` MUST resolver o usuário via `git config`, `az account show` ou `whoami`.
- A renderização de PRs (classificação, badges, agrupamentos, dashboard) MUST permanecer em `lib/azure/pr_render.sh`; `prs.sh` chama a apresentação, mas não define os renderers.
- Comandos que aceitam organização/projeto/repositório MUST usar os valores ativos do `azure.json` quando o argumento correspondente for omitido; argumentos explícitos têm prioridade.
- "Cada arquivo de lib/azure/*.sh deve ser seguro para source, sem ações em carga."
- `config project`, `config repo` e `config pr` MUST operar somente no `azure.json`, sem invocar `az`, e MUST manter `pat`, `project` e `repository` das entradas existentes.
- PRs salvos MUST ser escopados por organização e repositório; remover o PR ativo MUST promover o primeiro restante da lista.
- `pr create` MUST salvar o ID retornado como ativo no `azure.json`; `pr delete` MUST removê-lo; `pr read/edit/delete` sem ID MUST usar o PR ativo local.
- `pr read`, `pr edit` e `pr delete` MUST enviar apenas `--organization` ao `az`, pois os subcomandos `show`/`update` não aceitam `--project`/`--repository`.
- `pipelines`/`runs` MUST usar organization/project ativos do `azure.json` e renderizar tabela compacta com `less` quando em TTY.
- Grupos passthrough MUST encaminhar argumentos extras ao `az` via array (sem `eval`).
- A saída de retorno de `az` em JSON precisa ser exibida em tabela (objetos como CAMPO/VALOR, listas como tabela colunar, nulos como —).
- Falhas de credenciais MUST produzir orientação específica (`az login`/`az devops login`/`bytebabe azure setup`) em vez de apenas a mensagem genérica, e MUST silenciar o `ERROR:` cru do `az`.

## Efeitos colaterais

- `install` executa instalações via gerenciador de pacotes (root/sudo).
- `setup` grava os defaults da CLI (`az devops configure`) e o config do bytebabe (`~/.config/bytebabe/azure.json`, JSON 600), entra em login interativo e executa a extensão azure-devops.
- `config project`, `config repo` e `config pr` gravam somente o `azure.json` local; nenhuma operação remota é disparada.
- `pr`/`merge`/`prs` chamam operações remotas do Azure DevOps (criar, completar, listar PRs) — merge é irreversível em repositórios sem política de branch.

## Critérios de aceite

- `bytebabe azure setup <org> [projeto]` aceita nome curto ou URL, inclusive org antiga `*.visualstudio.com` e projeto URL-encodado, e persiste ambos no `azure.json`.
- `bytebabe azure login <org>` também persiste organização/projeto no `azure.json`.
- `bytebabe az config projeto adicionar/usar/remover/listar` (ou `cfg p a/u/d/l`) atualiza `projects[]` e `project` da organização ativa (ou de `--org`) sem chamar o `az`.
- `bytebabe az config repositorio adicionar/usar/remover/listar` (ou `cfg r a/u/d/l`) atualiza `repositories[]` e `repository` da organização ativa (ou de `--org`) sem chamar o `az`.
- `bytebabe az config pr adicionar/usar/remover/listar` (ou `cfg pr a/u/d/l`) atualiza `pullRequests[<repo>].prs`/`.pr` do repositório ativo (ou de `--repo`) sem chamar o `az`.
- `bytebabe az projeto atual`, `bytebabe az repositorio atual` e `bytebabe az pr-local atual` mostram os valores ativos.
- `bytebabe az branches` sem `<repo>` usa o `repository` ativo; `projects`/`prs`/`pr` usam `organization`/`project`/`repository` ativos.
- `bytebabe az merge` sem ID usa o PR ativo do `azure.json` quando presente.
- `bytebabe az pr create "título" main` cria o PR remoto e o marca como ativo no config local; `bytebabe az pr read` sem ID mostra esse PR.
- `bytebabe az pipes --top 5` lista até cinco pipelines do projeto ativo; `bytebabe az pipe-repo` e `bytebabe az run-repo` filtram pelo repositório ativo do `azure.json`.
- `bytebabe az prs --stats` exibe total, distribuição por categoria, principais destinos e top contribuidores.
- `bytebabe az prs --group` agrupa por categoria; `--by-author` e `--by-target` agrupam por autor e branch de destino.
- `bytebabe az merge dados_id` mostra método inválido para valor diferente de merge/squash.
- `bytebabe az branches <repo>` mostra BRANCH/ID/AUTOR válido ordenado e "Total:"; sem repo, narra o uso.
- Sem `az` ou sem a extensão, cada comando informa como instalar (`bytebabe az install`/`setup`).
- Com sessão do `az` não autenticada, `az branches <repo>` orientando `az login` e `bytebabe azure setup`, sem vazar o stderr cru da CLI.

## Gaps conhecidos

- Ops passthrough (`pipeline`, `boards`, etc.) dependem do `az` local.
- Paginação de prs usa `--top`; sem cursor interativo.
- merge sem política: sem aprovações, conclui sem revisores.
