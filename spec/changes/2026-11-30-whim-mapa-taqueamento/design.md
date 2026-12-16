# Design — Mapa de taqueamento do Whimsical

## Visão técnica

`mcp/src/whim-client.js` concentra a integração: resolve o token, abre `StreamableHTTPClientTransport`, chama `tool fetch`, extrai o JSON de `content[0].text`, pagina pelo cursor e normaliza seções/eventos/checks. `commands/whim/main.sh` é a camada de UX: valida dependências, resolve o board ativo, mantém config/cache, formata a saída e grava/copia o Markdown. O cliente também é um CLI standalone (`id`, `status`, `fetch`, `render`, `help`).

## Arquivos afetados

| Arquivo | Mudança |
|---------|---------|
| `mcp/src/whim-client.js` | Novo cliente MCP, parsers, associação e renderer |
| `commands/whim/main.sh` | Novo comando de topo source-safe |
| `bin/bytebabe` | Dispatch e help de `whim` |
| `mcp/src/catalog.js` | Ferramenta `bytebabe_whim` |
| `mcp/test/whim.test.js`, `mcp/test/fixtures/whim-board.txt` | Testes puros do cliente |
| `mcp/test/mcp.test.js` | Catálogo inclui `bytebabe_whim` |
| `spec/modules/whim.md`, `spec/behavior/whim.feature` | Spec e BDD |
| `README.md`, `CHANGELOG.md`, `Writerside/` | Documentação |

## Contratos

### Entrada

```text
bytebabe whim status
bytebabe whim use <url|id>
bytebabe whim list [--section <texto>] [--all] [--refresh]
bytebabe whim show <n|id> [--refresh]
bytebabe whim prompt [--out <arquivo>] [--refresh]
```

Auth: `WHIM_ACCESS_TOKEN`, `WHIM_AUTH_FILE` ou `~/.local/share/opencode/mcp-auth.json`.
Board: URL do Whimsical ou id de 6+ caracteres.

### Saída

```text
JSON normalizado:
  id, title, url, fetchedAt, partial, pages, rowCount
  sections[{id,title,events,total,pending}]
  events[], pending[], checks[], unmatched[]
  outsideEvents[], outsideChecks[]

Markdown:
  resumo por seção, checklist de pendentes, detalhes por seção,
  campos completos, ids e checks com distância

Exit:
  0 sucesso; 1 dependência/auth/fetch; 2 uso inválido
```

## Fluxo

```text
auth → fetch (5 páginas) → parse CSV → seções (select_kinds) → associação
     → JSON/cache → list/show → render Markdown → arquivo 600 → clipboard
```

## Dependências

- Node.js 18+ e `@modelcontextprotocol/sdk` em `mcp/node_modules`.
- `jq` para config/cache no Bash.
- Clipboard opcional: `wl-copy`, `xclip`, `xsel`, `pbcopy`, `clip.exe`.
- Nenhuma dependência nova no runtime Bash.

## Compatibilidade

- Linux/WSL: caminho principal; clipboard depende do ambiente gráfico.
- macOS: `pbcopy`; caminhos XDG respeitam `$HOME`.
- Versão anterior: não quebra comandos existentes; `whim` é aditivo.

## Segurança

- [x] Nenhum segredo exposto (token só em memória/header; `status` mostra a origem).
- [x] Comandos destrutivos pedem confirmação (não aplicável; `prompt` sobrescreve apenas o arquivo de saída).
- [x] Downloads usam HTTPS (`https://mcp.whimsical.com/mcp`).
- [x] Privilégios mínimos (config/cache/arquivo `600`, sem `sudo`).
