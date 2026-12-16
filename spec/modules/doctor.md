# Módulo Doctor

## Objetivo

Diagnosticar o ambiente ByteBabe e o projeto atual, reportar problemas com dicas
acionáveis e aplicar apenas correções seguras quando solicitado.

## Entry point

`commands/doctor/main.sh`, com dependência do helper `lib/core/project.sh`.

## Comando

```text
bytebabe doctor [--fix] [--json] [--only <grupo>]... [--verbose]
```

| Flag | Ação |
|------|------|
| `--fix` | Aplica correções seguras e idempotentes |
| `--json` | Emite `{summary,checks}` em JSON (requer `jq`) |
| `--only <grupo>` | Executa só um grupo; pode ser repetido |
| `--verbose` | Inclui ids e detalhes dos checks |
| `-h`, `--help` | Exibe a ajuda |

## Grupos

| Grupo | Verifica |
|-------|----------|
| `sistema` | Bash 5+, `git`/`jq`/`curl`, `timeout`, Node 18+, npm |
| `cli` | `bin/bytebabe`, `lib/core`, config/cache e permissões |
| `git` | Identidade, remote, branch, status, conflitos, base e `.gitignore` |
| `projeto` | Stack, lockfile, scripts, `node_modules`, `.env`, compose e arquivos grandes |
| `docker` | CLI, daemon e `docker compose` |
| `auth` | `gh`, `az` e extensão `azure-devops` |
| `portas` | Portas 3000, 5173, 8000, 8080, 5432 e 6379 |
| `mcp` | SDK, catálogo e versão do Node para o MCP |

## Status

| Status | Significado |
|--------|-------------|
| `ok` | Verificação passou |
| `warn` | Atenção; não altera o código de saída |
| `fail` | Problema bloqueante |
| `fixed` | Problema corrigido por `--fix` |
| `skipped` | Verificação não aplicável no contexto |

`info` não é um status; verificações informativas usam `ok` quando o item existe
e `skipped` quando não se aplica.

## Correções seguras (`--fix`)

- Cria `~/.config/bytebabe` e `~/.cache/bytebabe` com modo `700`.
- Ajusta diretórios de config/cache para `700`.
- Ajusta `azure.json`, `whim.json` e demais arquivos de config para `600`.
- Não instala pacotes, não roda `npm install`/testes, não altera Git, não apaga
  arquivos, não mata processos e não executa Docker.
- Se a correção falhar, o check vira `fail` com dica manual.

## Saída

Texto:

- Cabeçalho cyberpunk.
- Uma linha por check com ícone, cor, mensagem e sufixo `[grupo]`.
- Resumo com `ok/warn/fail/fixed/skipped`.
- Dicas agrupadas por grupo.

JSON:

```json
{
  "summary": {"ok": 0, "warn": 0, "fail": 0, "fixed": 0, "skipped": 0},
  "checks": [
    {"id": "sistema.bash", "group": "sistema", "status": "ok", "message": "...", "hint": ""}
  ]
}
```

O JSON é montado com `jq -n`, sem cores e sem cabeçalho.

## Códigos de retorno

- `0`: nenhum `fail` após as tentativas de correção.
- `1`: uso inválido, `--only` inválido, `--json` sem `jq` ou ao menos um `fail`.

`warn` e `fixed` não alteram o código de saída. Portas ocupadas nunca falham.

## Segurança

- Nunca imprime tokens ou credenciais; URLs de remote são sanitizadas.
- `--fix` só altera permissões/cria diretórios de config e cache.
- Não executa testes do MCP (`npm --prefix mcp test`) nem instala dependências.

## Critérios de aceite

- `bytebabe doctor --help` retorna `0` sem executar verificações.
- `bytebabe doctor` não altera o sistema sem `--fix`.
- `bytebabe doctor --fix` corrige permissões de config/cache e reporta `fixed`.
- `bytebabe doctor --json` produz JSON válido quando `jq` existe.
- `bytebabe doctor --only inválido` retorna `1`.
- Com `fail` presente, o comando retorna `1`; apenas `warn` retorna `0`.
