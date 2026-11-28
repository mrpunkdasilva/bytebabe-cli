# language: pt
Funcionalidade: Servidor MCP do ByteBabe
  Como um assistente de IA conectado via MCP
  Quero executar os módulos da CLI ByteBabe
  Para automatizar o fluxo de desenvolvimento sem sair do client

  Contexto:
    Dado que o servidor `mcp/src/index.js` foi iniciado via stdio
    E que o client MCP já concluiu o handshake

  Cenário: Listar as ferramentas disponíveis
    Quando o client solicita `tools/list`
    Então a resposta contém `bytebabe_<modulo>` para cada módulo do `bin/bytebabe`
    E contém também a ferramenta `bytebabe_run`

  Cenário: Executar um módulo pelo nome canônico
    Quando o client chama `bytebabe_run` com `command` igual a `pm` e `args` igual a `sysinfo`
    Então a ferramenta executa `bytebabe prime sysinfo`
    E o resultado não é marcado como erro

  Cenário: Rejeitar um nome de módulo arbitrário
    Quando o client chama `bytebabe_run` com `command` igual a `hello; echo pwned`
    Então nenhum processo da CLI é iniciado
    E o resultado é marcado como erro com a mensagem "Módulo desconhecido"

  Cenário: Limpar a saída cyberpunk
    Quando o client chama `bytebabe_version`
    Então o texto contém "BYTEBABE CLI v1.7.0"
    E não contém sequências de escape ANSI

  Cenário: Consultar o catálogo como recurso
    Quando o client lê o recurso `bytebabe://modules`
    Então o JSON contém os aliases `pm` e `ado`
    E cada entrada informa seus exemplos de uso

  Cenário: Encerrar comando preso por timeout
    Dado que um módulo interativo não recebe confirmação no `stdin`
    Quando o tempo configurado em `timeoutMs` é excedido
    Então o processo é encerrado
    E o resultado é marcado como erro com dica de aumento do timeout
