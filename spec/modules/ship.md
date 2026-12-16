# Módulo Ship

## Objetivo

Preparar a entrega de uma alteração: detectar o projeto Git, varrer segredos e arquivos esquecidos, rodar os checks da stack, gerar um draft de PR em Markdown e, quando pedido, executar commit, push e abertura de PR (GitHub ou Azure DevOps).

## Entry points

- `commands/ship/main.sh`

## Comandos

| Comando | Aliases | Ação |
|---------|---------|------|
| `bytebabe ship [opções]` | — | Gera relatório/draft e opcionalmente executa commit/push/PR |
| `bytebabe ship --help` | `-h` | Ajuda do módulo |

### Opções

| Opção | Efeito |
|-------|--------|
| `--check <nome:comando>` | Adiciona um check manual (repetível; split no primeiro `:`) |
| `--no-checks` | Não executa checks |
| `--no-secret-scan` | Pula a varredura de segredos e arquivos sensíveis |
| `--out <arquivo>` | Draft Markdown (padrão `.bytebabe/ship/pr.md`) |
| `--base <branch>` | Branch base (padrão: `bytebabe_project_base_branch`) |
| `--commit` | `git add -A` + `git commit -m <título>` após scan/checks |
| `--push` | Push da branch atual (com upstream ou `git push -u origin`) |
| `--pr` | Cria PR; implica push; provider `github` ou `azure` |
| `--draft` | Cria o PR como rascunho |
| `--yes` | Não pede confirmação |
| `--dry-run` | Mostra o que faria; não roda checks nem ações git/PR |
| `--json` | Resumo final em JSON (requer `jq`) |

## Requisitos

- MUST ser source-safe: carregar `commands/ship/main.sh` não imprime, não lê input e não executa ações.
- MUST expor `main` e só executar sob guard de `BASH_SOURCE`.
- MUST exigir repositório Git e usar os helpers de `lib/core/project.sh`.
- MUST resolver as flags com arrays; flag desconhecida ou argumento inesperado retorna `1`.
- MUST varrer o diff (`git diff` e `git diff --cached`) e arquivos untracked atrás de chaves PEM/OpenSSH, chaves AWS, tokens GitHub/Slack/OpenAI/Google e literais de `password`/`token`.
- MUST ignorar binários (`grep -I`), `.git/` e arquivos acima de 2MB na varredura de conteúdo.
- MUST sinalizar `.env` (exceto `.env.example`), `*.pem`, `*.key`, `*.p12`, `id_rsa`, `*.sqlite`, `*.db`, `*.log`, `node_modules/`, `dist/`, `coverage/`, `.DS_Store` e arquivos acima de 5MB.
- MUST classificar segredo provável e conflito como `erro`; arquivo esquecido, whitespace e arquivo grande como `aviso`.
- MUST usar `bytebabe_project_checks` e os `--check` manuais; comando ausente vira `pulado`, exceto `./gradlew`.
- MUST executar checks com `timeout 600` quando disponível, preservando o status e mostrando até 40 linhas em falha.
- MUST gerar o draft com título, branch/base, diff stat, arquivos, commits, checks, achados, riscos e checklist, com permissão `600`.
- MUST confirmar commit/push/PR uma vez, salvo `--yes`; sem TTY e sem `--yes`, retorna erro.
- MUST usar `gh` para GitHub e `az repos pr create` para Azure (sem `az_pr`), exigindo organização/projeto/repositório.
- MUST nunca imprimir o valor de um segredo; apenas arquivo, tipo e valor mascarado.
- SHOULD derivar o título do último commit quando útil; caso contrário, da branch (`feat/foo-bar` → `Feat: foo bar`).
- SHOULD respeitar `--dry-run` sem executar `git add`, commit, push, PR ou checks.

## Efeitos colaterais

- Escrita do draft em `--out` (padrão `.bytebabe/ship/pr.md`, modo `600`).
- Com `--commit`: `git add -A` e um novo commit.
- Com `--push`/`--pr`: push para o remote e possível PR no GitHub/Azure.
- Leitura da configuração Azure em `lib/azure/config.sh` quando o provider é `azure`.
- Arquivos temporários em `$TMPDIR` para saída de checks e diff, removidos ao final.

## Critérios de aceite

- `bytebabe ship --help` mostra uso, flags, segurança e exemplos, sem exigir repositório Git.
- `bytebabe ship` em repositório Git gera `.bytebabe/ship/pr.md` com modo `600`.
- `bytebabe ship --dry-run` lista checks detectados e comandos previstos sem executar nada.
- Segredo provável no diff encerra com `1` e não revela o valor.
- Check manual falho encerra com `1`; check ausente é `pulado` e não derruba o fluxo.
- `--commit --push --pr --yes` só executa quando não há erro e o provider é suportado.
- `--json` emite um único objeto JSON com `ok`, `title`, `branch`, `base`, `changed_files`, `findings` e `checks`.

## Gaps conhecidos

- A varredura de segredos é baseada em regex; ofuscação ou formatos novos podem escapar.
- A varredura considera linhas adicionadas de arquivos rastreados e o conteúdo integral de untracked.
- O corpo do PR Azure é enviado via `--description`, sujeito ao limite de argumento do sistema.
- PRs são suportados apenas para GitHub e Azure DevOps; outros providers retornam erro.
- `--dry-run` não valida a existência de `gh`/`az` nem a configuração Azure.
