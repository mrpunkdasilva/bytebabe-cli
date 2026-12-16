# Mudança — Comando `bytebabe doctor`

| Campo | Valor |
|-------|-------|
| Status | `implementing` |
| Data | 2026-11-30 |
| Módulos afetados | `doctor`, `core` |
| Issues relacionadas | — |

## Motivação

O ambiente ByteBabe depende de ferramentas do sistema, permissões corretas de
config/cache, configuração Git e, opcionalmente, Docker, CI e MCP. Hoje a pessoa
descobre cada problema em um comando diferente, muitas vezes só quando uma
operação falha. Falta um diagnóstico único, legível e seguro.

## Escopo

### Incluído

- Novo entry point `commands/doctor/main.sh`, source-safe, com `main` e guard.
- Flags `--fix`, `--json`, `--only`, `--verbose` e `-h/--help`.
- Grupos `sistema`, `cli`, `git`, `projeto`, `docker`, `auth`, `portas` e `mcp`.
- Status `ok`, `warn`, `fail`, `fixed` e `skipped`, com mensagem e dica.
- Correções seguras de permissão/criação de config e cache.
- Saída textual cyberpunk e JSON via `jq -n`.
- Spec do módulo, cenário BDD e esta mudança.

### Não incluído

- Integração em `bin/bytebabe`, `mcp/`, README, CHANGELOG e Writerside.
- Instalação de pacotes, `npm install`, execução de testes do MCP, alteração de
  Git, remoção de arquivos, kill de processos ou operações Docker.
- Correções automáticas de identidade Git, dependências e daemon Docker.

## Decisões

- **Reusar `lib/core/project.sh`**: evita duplicar detecção de repositório,
  stack, provider, branch base e checks.
- **Coletar antes de renderizar**: permite montar o JSON completo e agrupar as
  dicas sem alterar a ordem dos checks.
- **Sem `exit`**: `main` e helpers propagam status com `return`, conforme o
  contrato do projeto.
- **Status informativo**: como não existe `info`, itens informativos usam `ok`
  quando presentes e `skipped` quando não aplicáveis.
- **Portas ocupadas são avisos**: nunca derrubam o comando.
- **JSON sempre com `hint`**: mantém o contrato estável; `--verbose` afeta só a
  saída textual.

## Validação

- `bash -n commands/doctor/main.sh`
- `git diff --check`
- `BASE_DIR=/home/gustajesus/bytebabe bash -c 'source commands/doctor/main.sh; main --help'`
- `bytebabe doctor --only sistema` sem `--fix` não altera nada.
- `bytebabe doctor --json` validado com `jq -e`.
- `--only inválido` retorna `1`; `--json` sem `jq` retorna `1`.
- `--fix --only cli` em `HOME` temporário corrige modos e retorna `0`.
