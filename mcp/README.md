# ByteBabe MCP Server

Servidor [Model Context Protocol](https://modelcontextprotocol.io/) que expõe **todos os módulos da CLI ByteBabe** como ferramentas para assistentes de IA (opencode, Claude Desktop, etc.).

O transporte é **stdio**. O servidor não imprime nada no stdout além de mensagens MCP — o banner cyberpunk da CLI é capturado e limpo antes de chegar ao client.

## Instalação

Requisitos: Node.js 18+ e a CLI ByteBabe instalada em `<repo>/bin/bytebabe`.

```bash
cd mcp
npm install
npm test
```

O entrypoint é `mcp/src/index.js` (executável, bin `bytebabe-mcp`).

## Configuração

### opencode (v2)

```jsonc title="opencode.json"
{
  "$schema": "opencode.ai/config.json",
  "mcp": {
    "servers": {
      "bytebabe": {
        "type": "local",
        "command": ["node", "/caminho/para/bytebabe/mcp/src/index.js"],
        "cwd": "."
      }
    }
  }
}
```

Também dá para adicionar pela CLI:

```bash
opencode mcp add bytebabe -- node /caminho/para/bytebabe/mcp/src/index.js
opencode mcp list
```

Em versões antigas do opencode, as chaves ficam diretamente sob `mcp` (sem `servers`).

### Claude Desktop

```json title="claude_desktop_config.json"
{
  "mcpServers": {
    "bytebabe": {
      "command": "node",
      "args": ["/caminho/para/bytebabe/mcp/src/index.js"]
    }
  }
}
```

## Ferramentas

Uma tool por módulo da CLI, todas com o prefixo `bytebabe_`:

`hello`, `init`, `alias`, `frontend`, `backend`, `spring`, `servers`, `db`, `datavision`, `edit`, `ide`, `devtools`, `docker`, `prime`, `gh`, `azure`, `sonar`, `agent`, `flux`, `whim`, `help`, `version`.

Além delas:

| Tool | Função |
|------|--------|
| `bytebabe_run` | Executa qualquer módulo pelo nome canônico ou alias (`pm`, `ado`, `dv`, `sq`...). |
| Recurso `bytebabe://modules` | Catálogo JSON com módulos, aliases, exemplos e flag `readOnly`. |

### Parâmetros comuns

| Parâmetro | Tipo | Padrão | Descrição |
|-----------|------|--------|-----------|
| `args` | `string[]` | `[]` | Argumentos e flags na ordem esperada pela CLI. |
| `cwd` | `string` | Diretório do servidor | Diretório de execução; precisa existir. |
| `stdin` | `string` | `''` | Entrada enviada ao processo (ex.: corpo do `flux post`). |
| `timeoutMs` | `number` | `30000` | Limite de 1s a 120s; processo é morto ao exceder. |

Exemplo de chamada:

```json
{
  "name": "bytebabe_flux",
  "arguments": {
    "args": ["get", "https://api.github.com/zen"],
    "timeoutMs": 20000
  }
}
```

## Segurança

- Nomes de módulos vêm de um **allowlist**; `bytebabe_run` rejeita qualquer nome fora do catálogo.
- Processos são iniciados com `spawn(..., { shell: false })` e argumentos em array — sem `eval` e sem interpolação de shell.
- `stdin` é fechado por padrão: comandos interativos pedem confirmação, recebem EOF e cancelam sem efeito.
- `timeoutMs` evita que menus presos bloqueiem o client; saída é limitada a 512 KiB.
- Códigos de escape ANSI são removidos da saída para legibilidade.
- Ferramentas marcadas como `destructiveHint` (instalação, remoção, prune) exigem a confirmação **dentro da própria CLI**, como de costume.

## Diagnóstico

```bash
bytebabe mcp status
bytebabe mcp help
```

Variável de ambiente opcional:

| Variável | Uso |
|----------|-----|
| `BYTEBABE_BIN` | Sobrescreve o caminho de `bin/bytebabe` (útil em instalações via symlink ou testes com stub). |
