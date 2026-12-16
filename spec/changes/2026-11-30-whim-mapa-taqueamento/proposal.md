# Proposta — Mapa de taqueamento do Whimsical

| Campo | Valor |
|-------|-------|
| ID | `2026-11-30-whim-mapa-taqueamento` |
| Status | `verifying` |
| Autor | ByteBabe |
| Data | 2026-11-30 |
| Módulos afetados | `whim`, `mcp`, `core` |
| Issues relacionadas | — |

## Problema

Os eventos do board de taqueamento do Whimsical são revisados visualmente: um ícone de check vermelho indica que o evento ainda não foi instrumentado. Encontrar cada caso, copiar os campos de tracking e abrir a tela correspondente na IDE é manual, repetitivo e sujeito a omissão.

## Motivação

O board é a fonte de verdade da jornada, mas não oferece uma lista acionável. Sem uma extração automatizada, o time continua caçando ícones no canvas e transcrevendo campos à mão, o que atrasa a correção dos gaps e aumenta o risco de divergência entre board e código.

## Escopo

### Incluído

- Comando de topo `bytebabe whim` com `status`, `use`, `list`, `show` e `prompt`.
- Cliente MCP remoto em `mcp/src/whim-client.js` com fetch paginado, parsers e renderização.
- Detecção de pendentes por check vermelho associado ao evento mais próximo na mesma seção.
- Config/cache com permissão `600`, clipboard e Markdown único.
- Ferramenta `bytebabe_whim` no catálogo MCP, specs, BDD, testes e documentação.

### Não incluído

- Escrita de volta no board ou alteração de checks.
- Sincronização automática com git/IDE.
- Suporte a outros ícones de status além de `check-circle-08` vermelho.
- Interpretação de boards fora do padrão `event:`/`screenName:`/`event_detail:`.

## Solução proposta

O cliente Node usa o SDK MCP já instalado para chamar a ferramenta `fetch` do servidor remoto do Whimsical, seguindo o cursor até o fim. As linhas CSV são normalizadas em seções, eventos e checks; cada check vermelho é ligado ao evento mais próximo na mesma seção. O comando Bash consome o JSON do cliente, mantém config/cache e oferece listagem, detalhe e geração de um Markdown único copiado para a IDE.

## Alternativas consideradas

| Alternativa | Prós | Contras | Decisão |
|-------------|------|---------|---------|
| API REST do Whimsical | Contrato estável | Não expõe o board como o MCP; exigiria outro token | Rejeitada |
| Raspagem do HTML | Sem auth extra | Frágil, sem dados estruturados de posição | Rejeitada |
| MCP remoto do Whimsical | Dados estruturados, mesma auth dos clients | Depende de rede e do servidor remoto | Aceita |
| Detecção por qualquer ícone vermelho | Mais simples | Falsos positivos com ícones decorativos | Rejeitada |

## Riscos

| Risco | Impacto | Mitigação |
|-------|---------|-----------|
| Servidor MCP remoto indisponível | Comando falha sem cache | Cache local e `--refresh` explícito |
| Token expirado | Erro de autenticação | Mensagem clara com `opencode mcp auth whimsical` |
| Heurística de proximidade errada | Evento associado ao check errado | `show` expõe distância e ids; `unmatched` preserva órfãos |
| Board grande | Fetch lento ou truncado | Paginação com limite e marcação `partial` |

## Critérios de aceite

- [x] `bytebabe whim status` funciona offline e mostra dependências/auth/board.
- [x] `use`, `list`, `show` e `prompt` funcionam contra o board de referência.
- [x] 119 eventos, 113 pendentes, 118 checks, 0 unmatched e `partial: false`.
- [x] Amostras fora de seção não entram em pendentes.
- [x] `npm test` em `mcp/` passa, incluindo a fixture do `whim`.
- [x] Validações `bash -n` e `git diff --check` passam.
