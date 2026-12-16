# Módulo Whim

## Objetivo

Transformar o board de taqueamento do Whimsical em uma lista acionável: detectar eventos com check vermelho, mostrar os dados de tracking e gerar um Markdown único para colar na IDE. O board é acessado pelo servidor MCP remoto do Whimsical, usando a mesma autenticação dos clients de IA.

## Entry points

- `commands/whim/main.sh`
- `mcp/src/whim-client.js`

## Comandos

| Comando | Aliases | Ação |
|---------|---------|------|
| `bytebabe whim status` | — | Mostra dependências, autenticação, board ativo e cache sem acessar a rede |
| `bytebabe whim use <url\|id>` | — | Define o board ativo, busca os dados e grava config/cache |
| `bytebabe whim list [--section <texto>] [--all] [--refresh]` | — | Lista pendentes ou todos os eventos, opcionalmente filtrados por seção |
| `bytebabe whim show <n\|id> [--refresh]` | — | Detalha um pendente pelo índice ou qualquer evento pelo id |
| `bytebabe whim prompt [--out <arquivo>] [--refresh]` | — | Renderiza o Markdown, grava com `600` e copia para o clipboard |
| `bytebabe whim help` | `-h`, `--help` | Ajuda do módulo |

## Requisitos

- MUST ser source-safe: nenhuma saída, leitura de input, instalação ou `exit` ao carregar `commands/whim/main.sh`.
- MUST expor `main` e só executar sob guard de `BASH_SOURCE`.
- MUST resolver autenticação nesta ordem: `WHIM_ACCESS_TOKEN`, `WHIM_AUTH_FILE`, `~/.local/share/opencode/mcp-auth.json` (`whimsical.tokens.accessToken`).
- MUST nunca imprimir o token; `status` informa apenas a origem (`env`, `file:...`).
- MUST usar `mcp/src/whim-client.js` como única implementação de fetch, parsing e renderização.
- MUST seguir a paginação `Next page: fetch {json}` até o fim, com limite de segurança e marcação `partial`.
- MUST considerar pendente somente evento `shape:*` com ícone `check-circle-08` vermelho associado ao evento mais próximo, por centro, na mesma seção.
- MUST separar eventos e checks fora de qualquer seção em `outsideEvents`/`outsideChecks`; eles não entram em pendentes.
- MUST preservar checks dentro de seção sem evento em `unmatched`, sem descartar dados.
- MUST gravar config (`whim.json`) e cache com permissão `600` e escrita atômica.
- `status` MUST funcionar offline e não chamar o MCP.
- `list` MUST numerar pendentes globalmente; `--section` apenas filtra a exibição.
- `show` MUST aceitar `--refresh` em qualquer posição e buscar também em `outsideEvents`.
- `prompt` SHOULD copiar via `wl-copy`, `xclip`, `xsel`, `pbcopy` ou `clip.exe`, com fallback para o caminho do arquivo.
- MAY aceitar outro board por URL/ID sem alterar o board ativo ao usar `fetch` diretamente.
- O cliente MCP SHOULD usar `detail: detailed`, `expand_groups: true` e `spatial: false`.

## Efeitos colaterais

- Requisições HTTPS para `https://mcp.whimsical.com/mcp`.
- Config em `${XDG_CONFIG_HOME:-$HOME/.config}/bytebabe/whim.json` (`600`).
- Cache em `${XDG_CACHE_HOME:-$HOME/.cache}/bytebabe/whim/<board>.json` (`600`).
- Markdown em `.bytebabe/whim/taqueamentos.md` por padrão (`600`), ou no caminho de `--out`.
- Substituição do conteúdo do clipboard quando um utilitário está disponível.

## Critérios de aceite

- `bytebabe whim status` mostra Node.js, jq, client, SDK, autenticação e board ativo, sem rede.
- `bytebabe whim use <url>` grava o board e resume eventos/pendentes.
- `bytebabe whim list` mostra `113` pendentes no board de referência e mantém a numeração ao filtrar.
- `bytebabe whim show 1` mostra seção, status, id, campos e checks; `show <id>` funciona para evento pendente ou fora de seção.
- `bytebabe whim prompt` gera Markdown com resumo, pendentes e detalhes, grava com `600` e copia.
- `mcp/test/whim.test.js` cobre parsers, associação e renderização com fixture local.
- `npm test` em `mcp/` passa com `bytebabe_whim` no catálogo.

## Gaps conhecidos

- A associação usa proximidade por centro; um check muito distante na mesma seção ainda é associado ao evento mais próximo.
- Só o ícone `check-circle-08` vermelho é reconhecido como gap.
- A busca de seções considera apenas a primeira página do `select_kinds:["section"]`; boards com milhares de seções podem ficar incompletos.
- Não escreve de volta no Whimsical; qualquer correção é manual no board.
- Boards que não seguem o padrão `event:`/`screenName:`/`event_detail:` não são interpretados.
