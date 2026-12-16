# Change — comando `bytebabe ship`

| Campo | Valor |
|-------|-------|
| ID | `ship` |
| Status | `implementing` |
| Data | `2026-11-30` |
| Módulos afetados | `ship` |
| Dependências | `git`, `jq` (apenas `--json`), `gh` (PR GitHub), `az` (PR Azure) |

## Motivação

O fluxo de entrega está espalhado entre `git`, inspeção manual de segredos, execução de checks e abertura de PR. Isso gera commits com arquivos esquecidos, PRs sem contexto e validações inconsistentes entre stacks. O `ship` concentra esse fluxo em um único comando com um draft de PR padronizado.

## Escopo

### Incluído

- Detecção de repositório, branch, base, provider, stack e checks via `lib/core/project.sh`.
- Varredura de segredos no diff e em untracked, além de arquivos sensíveis esquecidos.
- Geração de draft Markdown em `.bytebabe/ship/pr.md` com permissão `600`.
- Execução de checks automáticos e manuais com timeout e saída resumida.
- Commit, push e abertura de PR no GitHub (`gh`) ou Azure DevOps (`az`).
- `--dry-run`, `--json`, `--yes` e confirmação interativa.

### Não incluído

- Dispatch em `bin/bytebabe`, catálogo MCP, README, CHANGELOG e Writerside (integração posterior).
- Novas dependências de runtime.
- Alteração de `lib/core/project.sh`.
- Suporte a providers diferentes de GitHub e Azure DevOps.

## Decisões

- **Draft como fonte do PR:** o mesmo Markdown serve de relatório local e corpo do PR, evitando duplicação.
- **Erro x aviso:** segredo provável, conflito e check falho bloqueiam ações; arquivos esquecidos e whitespace apenas avisam.
- **Checks sem pipe:** a execução redireciona stdout/stderr para temporário e preserva o status real.
- **PR Azure sem `az_pr`:** o helper atual não suporta corpo/draft; usa-se `az repos pr create` diretamente.
- **Dry-run sem efeitos:** não roda checks, não executa git/PR e não exige `gh`/`az`; apenas lista e imprime comandos.
- **JSON opcional:** `jq` é exigido somente com `--json`, com erro claro quando ausente.

## Validação

```bash
bash -n commands/ship/main.sh
BASE_DIR=/home/gustajesus/bytebabe bash -c 'source commands/ship/main.sh; main --help'
git diff --check
```

Teste em repositório temporário:

```bash
tmp="$(mktemp -d)"; cd "$tmp"
git init -q && git config user.email t@t && git config user.name t
echo a > a.txt && git add a.txt && git commit -qm "chore: inicial"
echo b >> a.txt
BASE_DIR=/home/gustajesus/bytebabe bash -c 'source /home/gustajesus/bytebabe/commands/ship/main.sh; main --dry-run --commit --push'
git status --short   # a.txt continua apenas modificado, sem commit/push
```
