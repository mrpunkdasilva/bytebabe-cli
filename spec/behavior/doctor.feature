# language: pt
Funcionalidade: Diagnóstico do ambiente ByteBabe
  Como pessoa desenvolvedora
  Quero inspecionar o ambiente e o projeto com um único comando
  Para corrigir problemas comuns com segurança

  Cenário: Exibir ajuda
    Quando executo `bytebabe doctor --help`
    Então vejo as flags, os grupos e os códigos de saída
    E nenhuma verificação é executada
    E o comando retorna 0

  Cenário: Ambiente saudável
    Dado que Bash 5, git, jq, curl e Node 18+ estão disponíveis
    E o repositório tem identidade Git e remote origin
    Quando executo `bytebabe doctor`
    Então cada check aparece com ícone, mensagem e grupo
    E o resumo mostra as contagens ok/warn/fail/fixed/skipped
    E nenhum fail é reportado
    E o comando retorna 0

  Cenário: Permissões corrigidas com --fix
    Dado que `~/.config/bytebabe` está com modo 755
    E que `azure.json` está com modo 644
    E que `~/.cache/bytebabe` não existe
    Quando executo `bytebabe doctor --fix --only cli`
    Então o diretório de config passa para modo 700
    E `azure.json` passa para modo 600
    E o diretório de cache é criado com modo 700
    E os checks corrigidos aparecem como fixed

  Cenário: Sem --fix não altera permissões
    Dado que `azure.json` está com modo 644
    Quando executo `bytebabe doctor --only cli`
    Então o check de segurança aparece como fail
    E a dica de correção é exibida
    E o modo de `azure.json` permanece 644

  Cenário: Saída JSON
    Dado que jq está instalado
    Quando executo `bytebabe doctor --json`
    Então a saída é um objeto JSON válido
    E contém `summary` com ok, warn, fail, fixed e skipped
    E contém `checks` com id, group, status, message e hint
    E não contém códigos de cor ANSI

  Cenário: JSON sem jq
    Dado que jq não está instalado
    Quando executo `bytebabe doctor --json`
    Então o comando informa que jq é necessário
    E retorna código de saída 1

  Cenário: Grupo inválido em --only
    Quando executo `bytebabe doctor --only inexistente`
    Então o comando lista os grupos válidos
    E retorna código de saída 1

  Cenário: Warnings não derrubam o comando
    Dado que há apenas avisos e nenhum fail
    Quando executo `bytebabe doctor`
    Então o resumo mostra warn maior que zero
    E o comando retorna 0

  Cenário: Porta ocupada não falha
    Dado que a porta 3000 está em uso por um processo
    Quando executo `bytebabe doctor --only portas`
    Então a porta aparece como aviso com o processo quando possível
    E o comando retorna 0
