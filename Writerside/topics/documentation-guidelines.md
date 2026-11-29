# Documentation Guidelines

## Estrutura da Documentação

### Headers de script

````bash
#!/bin/bash
#
# ByteBabe - Terminal Tools
#
# Descrição:
#   Implementa o comando hello do ByteBabe
#
# Uso:
#   bytebabe hello
````

### Funções

````bash
# Exibe a mensagem de boas-vindas
#
# Argumentos:
#   Nenhum
#
# Retorna:
#   0 se sucesso, 1 se erro
hello() {
    echo "ByteBabe"
}
````

## Markdown Guidelines

### Headers

````markdown
# Título Principal
## Seção Secundária
### Subseção
````

### Blocos de código

````markdown
```bash
./bin/bytebabe hello
```
````

### Listas

````markdown
- Item 1
  - Subitem 1.1
  - Subitem 1.2
````

## Exemplos {id="exemplos_1"}

### Documentação de comando

````markdown
# Comando Hello

Exibe uma mensagem de boas-vindas personalizada.

## Uso

```bash
bytebabe hello
```

## Argumentos

- Nenhum

## Exemplos

```bash
bytebabe hello
```
````

### Documentação de erro

````markdown
## Mensagens de Erro

- "Comando não encontrado": verifique a instalação
- "Permissão negada": execute com sudo
````

## Best Practices

### Clareza

- Use linguagem simples
- Forneça exemplos práticos
- Documente casos de uso comuns

### Completude

- Documente todos os comandos
- Explique todas as opções
- Verifique exemplos contra o runtime

### Manutenção

- Mantenha docs atualizadas
- Atualize o `b.tree` quando criar tópicos
- Rode `git diff --check` antes de commitar
