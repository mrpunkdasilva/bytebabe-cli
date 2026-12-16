# Tarefas — Mapa de taqueamento do Whimsical

## Implementação

- [x] Criar `mcp/src/whim-client.js`
- [x] Criar `commands/whim/main.sh`
- [x] Atualizar dispatch em `bin/bytebabe`
- [x] Atualizar help global
- [x] Adicionar `bytebabe_whim` em `mcp/src/catalog.js`
- [x] Adicionar mensagens de erro em português
- [x] Validar dependências externas (Node 18+, SDK, jq, clipboard)
- [x] Adicionar cenário BDD em `spec/behavior/whim.feature`

## Documentação

- [x] Atualizar `spec/modules/whim.md`
- [x] Atualizar README
- [x] Atualizar Writerside e `b.tree`
- [x] Atualizar CHANGELOG
- [ ] Atualizar versão (se release)

## Verificação

- [x] `bash -n` nos arquivos alterados
- [x] `node --check mcp/src/whim-client.js`
- [x] `git diff --check`
- [x] `npm test` em `mcp/`
- [x] `bytebabe whim status/use/list/show/prompt` fora do repositório
- [x] Nenhum segredo no diff
- [x] `spec-delta.md` revisado
