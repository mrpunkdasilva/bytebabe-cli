# Delta de especificação — Mapa de taqueamento do Whimsical

## Adicionado

### Requisitos

- `R-WHIM-01`: `bytebabe whim` MUST oferecer `status`, `use`, `list`, `show`, `prompt` e `help`.
- `R-WHIM-02`: o cliente MUST consumir o MCP remoto do Whimsical com paginação por cursor.
- `R-WHIM-03`: pendente MUST ser um evento com check `check-circle-08` vermelho associado ao evento mais próximo na mesma seção.
- `R-WHIM-04`: eventos/checks fora de seção MUST ficar em `outsideEvents`/`outsideChecks` e não contar como pendentes.
- `R-WHIM-05`: config, cache e Markdown MUST ser gravados com `600`.
- `R-WHIM-06`: o token MUST NOT ser impresso.
- `R-WHIM-07`: `status` MUST funcionar sem rede.

### Comandos

- `bytebabe whim status`: dependências, auth, board e cache.
- `bytebabe whim use <url|id>`: define board ativo, busca e grava config/cache.
- `bytebabe whim list [--section|--all|--refresh]`: pendentes ou todos os eventos.
- `bytebabe whim show <n|id> [--refresh]`: detalhe de um evento.
- `bytebabe whim prompt [--out|--refresh]`: Markdown único + clipboard.
- `bytebabe_whim`: ferramenta MCP correspondente.

## Modificado

### Requisitos

- `R-MCP-01`: o catálogo MCP passa a incluir `whim` além dos módulos existentes.

### Comportamento

- `bin/bytebabe` reconhece `whim` no dispatch e no help global.
- O README, Writerside e CHANGELOG documentam o novo módulo.
- `mcp/test/mcp.test.js` exige `bytebabe_whim`.

## Removido

- Nenhum requisito removido.

## Impacto em specs existentes

| Spec | Mudança |
|------|---------|
| `spec/modules/whim.md` | Novo módulo |
| `spec/behavior/whim.feature` | Novos cenários BDD |
| `spec/modules/mcp.md` | `bytebabe_whim` no catálogo |
| `spec/behavior/mcp.feature` | Cobertura indireta pelo catálogo |
| `spec/product/prd.md` | — (sem alteração; roadmap ainda não lista `whim`) |

## Rastreabilidade

| Requisito | Cenário BDD |
|-----------|-------------|
| `R-WHIM-01` | `whim.feature` — listar, detalhar, gerar Markdown |
| `R-WHIM-02` | `whim.feature` — definir board e listar |
| `R-WHIM-03` | `whim.feature` — listar somente pendentes |
| `R-WHIM-04` | `whim.feature` — ignorar amostras fora de seção |
| `R-WHIM-05` | `whim.feature` — definir board e gerar Markdown |
| `R-WHIM-06` | `whim.feature` — consultar status |
| `R-WHIM-07` | `whim.feature` — consultar status |
