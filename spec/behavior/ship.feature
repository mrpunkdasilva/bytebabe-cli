# language: pt
Funcionalidade: Pacote de entrega com ship
  Como pessoa desenvolvedora
  Quero inspecionar, validar e publicar minhas alterações
  Para abrir um PR com segurança e sem esquecer arquivos ou segredos

  Contexto:
    Dado que o comando `commands/ship/main.sh` está disponível
    E que estou dentro de um repositório Git

  Cenário: Mostrar a ajuda sem executar nada
    Quando executo `bytebabe ship --help`
    Então vejo o uso, todas as opções e exemplos
    E o comando termina com código 0
    E nenhum arquivo é criado ou alterado

  Cenário: Detectar checks da stack
    Dado um projeto com `package.json` e scripts de lint e test
    Quando executo `bytebabe ship`
    Então os checks detectados incluem lint e test
    E cada check aparece no draft com seu status

  Cenário: Adicionar um check manual
    Quando executo `bytebabe ship --check "smoke:npm run smoke"`
    Então o check `smoke` é executado junto com os checks detectados
    E seu comando aparece no draft

  Cenário: Pular check cujo comando não existe
    Dado um check manual com um comando não instalado
    Quando executo `bytebabe ship --check "x:comando-inexistente"`
    Então o check é marcado como `pulado`
    E um aviso é exibido
    E o fluxo continua

  Cenário: Bloquear segredo provável
    Dado que o diff adiciona uma chave de acesso AWS
    Quando executo `bytebabe ship`
    Então o achado aparece como `erro` com arquivo e tipo
    E o valor do segredo não é exibido
    E o comando termina com código 1
    E nenhuma ação de commit/push/PR é executada

  Cenário: Avisar sobre arquivo esquecido
    Dado que existe um arquivo `.env` não versionado
    Quando executo `bytebabe ship`
    Então o arquivo aparece como `aviso`
    E um `.env.example` não gera aviso
    E o comando não termina com erro apenas por isso

  Cenário: Simular a execução com dry-run
    Dado que existem alterações, checks detectados e `--commit --push --pr`
    Quando executo `bytebabe ship --dry-run --commit --push --pr`
    Então os checks são apenas listados, sem execução
    E os comandos de commit, push e PR são impressos
    E nada é commitado, enviado ou publicado

  Cenário: Gerar o draft padrão
    Quando executo `bytebabe ship`
    Então o arquivo `.bytebabe/ship/pr.md` é criado com permissão `600`
    E contém título, branch/base, resumo do diff, arquivos, commits, checks, achados, riscos e checklist

  Cenário: Criar PR no GitHub
    Dado que o provider do remote é GitHub e `gh` está disponível
    E não há erros no relatório
    Quando executo `bytebabe ship --pr --yes`
    Então a branch é enviada com push
    E `gh pr create` usa o draft como corpo
    E `--draft` é incluído quando solicitado

  Cenário: Recusar PR sem confirmação em modo não interativo
    Dado que `--commit`, `--push` ou `--pr` foi solicitado
    E que `--yes` não foi informado
    E que a entrada padrão não é um terminal
    Quando executo `bytebabe ship --pr`
    Então o comando termina com erro antes de qualquer ação

  Cenário: Emitir resumo em JSON
    Dado que `jq` está disponível
    Quando executo `bytebabe ship --json`
    Então a saída final é um objeto JSON com `ok`, `title`, `branch`, `base`, `changed_files`, `findings` e `checks`

  Cenário: Rejeitar opção desconhecida
    Quando executo `bytebabe ship --inexistente`
    Então o comando termina com código 1
    E informa que a opção é desconhecida
