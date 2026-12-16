# MCP Server

## Objetivo

Expor todos os módulos da CLI ByteBabe como ferramentas MCP sobre stdio, permitindo que assistentes de código (opencode, Claude Desktop, etc.) operem a CLI com os mesmos contratos do terminal.

## Comandos

| Comando | Comportamento |
|---------|---------------|
| `node mcp/src/index.js` | Inicia o servidor MCP no transporte stdio |
| `npm test` (em `mcp/`) | Testes de integração com um client MCP real |
| `bytebabe mcp status` | Verifica Node.js, entrypoint e dependências instaladas |
| `bytebabe mcp help` | Mostra o comando de configuração do client |

### Ferramentas expostas

`bytebabe_<modulo>` para `hello`, `init`, `alias`, `frontend`, `backend`, `spring`, `servers`, `db`, `datavision`, `edit`, `ide`, `devtools`, `docker`, `prime`, `gh`, `azure`, `sonar`, `agent`, `flux`, `whim`, `help` e `version`. Também `bytebabe_run` (qualquer módulo ou alias) e o recurso `bytebabe://modules`.

## Contratos

- O catálogo de módulos é a fonte de verdade: `mcp/src/catalog.js` MUST refletir a tabela de dispatch de `bin/bytebabe`.
- Cada ferramenta MUST aceitar `args: string[]`, `cwd?`, `stdin?` e `timeoutMs` (1000–120000, padrão 30000).
- O diretório `cwd` MUST existir e ser um diretório; caminhos são resolvidos antes do `spawn`.
- A CLI MUST ser executada com `spawn(..., { shell: false })` e argumentos em array. `eval` e concatenação de comando são proibidos.
- O nome do módulo MUST passar por allowlist; valores fora do catálogo retornam `isError: true`.
- `stdin` MUST ser fechado quando omitido, para que confirmações interativas sejam canceladas por EOF.
- Processos MUST ser encerrados ao exceder `timeoutMs` (SIGTERM, depois SIGKILL).
- A saída MUST ter no máximo 512 KiB, com aviso de truncamento, e ter códigos ANSI removidos.
- Resultados MUST usar `content: [{ type: "text", ... }]`; `isError` é `true` para código de saída não zero, timeout ou erro de validação.
- `mcp/src/index.js` MUST manter o stdout exclusivo para o protocolo MCP; logs de erro vão para stderr.
- `mcp/src/catalog.js` e `mcp/src/runner.js` são módulos puros: sem saída e sem `process.exit` no import.
- As dependências npm ficam restritas a `mcp/`; o runtime Bash da CLI não as carrega.

## Critérios de aceite

- `tools/list` devolve uma ferramenta para cada módulo do `bin/bytebabe`, além de `bytebabe_run`.
- `bytebabe_version` retorna `código 0` com `BYTEBABE CLI v1.8.0` e sem sequências ANSI.
- `bytebabe_run` com `command: "pm"` executa o módulo `prime`; com `command: "git; echo pwned"` falha sem executar nada.
- `bytebabe://modules` devolve JSON com os aliases `pm` e `ado`.
- `bytebabe mcp status` reporta Node.js, entrypoint e dependências.

## Gaps conhecidos

- Comandos que abrem TUI ou menu interativo (ex.: `sonar overview`, `docker containers`) não são utilizáveis sem terminal; o timeout encerra o processo.
- A ferramenta expõe operações destrutivas da CLI; a confirmação continua sendo responsabilidade da CLI e não pode ser automatizada via MCP.

## Status

`1.8.0` (não-release) - Beta.
