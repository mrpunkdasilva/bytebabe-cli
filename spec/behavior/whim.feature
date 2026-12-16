# language: pt
Funcionalidade: Mapa de taqueamento do Whimsical
  Como pessoa responsável por instrumentação
  Quero listar os eventos com check vermelho no board
  Para corrigir os gaps de tracking sem abrir o Whimsical

  Contexto:
    Dado que o comando `commands/whim/main.sh` está disponível no dispatch
    E que `mcp/src/whim-client.js` está instalado

  Cenário: Consultar o status sem board configurado
    Quando executo `bytebabe whim status`
    Então vejo as dependências, a origem da autenticação e o aviso de board ativo ausente
    E nenhuma chamada ao MCP é feita

  Cenário: Definir o board ativo por URL
    Quando executo `bytebabe whim use <url-do-board>`
    Então o título e o resumo de eventos/pendentes são exibidos
    E a config é gravada com permissão `600`
    E o cache é gravado com permissão `600`

  Cenário: Listar somente os pendentes
    Dado um board ativo com eventos e checks vermelhos
    Quando executo `bytebabe whim list`
    Então cada pendente aparece numerado com seção e `event_detail`
    E eventos com check verde não aparecem

  Cenário: Filtrar por seção mantendo os índices
    Quando executo `bytebabe whim list --section Sucesso`
    Então apenas eventos da seção correspondente são exibidos
    E os números continuam sendo os índices globais de pendentes

  Cenário: Detalhar um pendente pelo índice
    Quando executo `bytebabe whim show 1`
    Então vejo seção, status, id, todos os campos e os checks associados
    E a distância em pixels é exibida

  Cenário: Detalhar um evento pelo id
    Quando executo `bytebabe whim show <id>`
    Então o evento é encontrado mesmo que esteja fora de uma seção

  Cenário: Ignorar amostras fora de seção
    Dado que a legenda do board contém eventos e checks de exemplo fora de seções
    Quando os dados são normalizados
    Então essas amostras ficam em `outsideEvents` e `outsideChecks`
    E não entram na contagem de pendentes

  Cenário: Gerar o Markdown único
    Quando executo `bytebabe whim prompt --out /tmp/taqueamentos.md`
    Então o arquivo contém resumo por seção, pendentes e detalhes
    E o arquivo é gravado com permissão `600`
    E o conteúdo é copiado para o clipboard quando disponível

  Cenário: Recusar entrada inválida
    Quando executo `bytebabe whim show 999`
    Então o comando termina com código diferente de zero
    E informa que o índice não existe
