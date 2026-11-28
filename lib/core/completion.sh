#!/bin/bash

# Gera o script de autocompletion
generate_completion() {
    cat > "$COMPLETION_DIR/bytebabe.bash" << 'EOF'
_bytebabe_completion() {
    local cur prev words cword
    _init_completion || return

    # Comandos principais
    local commands="spring docker git devtools terminal db azure agent sonar"

    # Subcomandos para cada comando principal
    local spring_subcmds="new template dependency profile config generator generate run build test docs docker clean"
    local docker_subcmds="containers images volumes networks compose stats"
    local git_subcmds="init clone status commit push pull"
    local devtools_subcmds="terminal term t database db d api a browser bwsr b docker install-docker help h"
    local terminal_subcmds="zsh z ohmyzsh omz oh-my-zsh spaceship sp space atuin altuin at plugins p all a help h"
    local db_subcmds="setup start backup restore"
    local azure_subcmds="install setup login pr prs search-pr projects branches tags merge projeto repositorio pr-local pull-request config cfg c project repo pr-manage pipelines pipes pipeline-list pipe-list pipe-repo pipeline-repo runs pipeline-runs pipe-runs pipes-runs run-repo pipeline-run-repo pipeline boards artifacts devops cli help"
    local agent_subcmds="init update status remove help h"
    local sonar_subcmds="login project proj pr pull overview resumo painel ov issues show issue rule rules metrics gate hotspots version help h"

    # Se estamos no primeiro argumento
    if [[ $cword -eq 1 ]]; then
        COMPREPLY=($(compgen -W "$commands" -- "$cur"))
        return
    fi

    # Autocompletion baseado no comando principal
    case "${words[1]}" in
        spring)
            COMPREPLY=($(compgen -W "$spring_subcmds" -- "$cur"))
            ;;
        docker)
            COMPREPLY=($(compgen -W "$docker_subcmds" -- "$cur"))
            ;;
        git)
            COMPREPLY=($(compgen -W "$git_subcmds" -- "$cur"))
            ;;
        devtools)
            COMPREPLY=($(compgen -W "$devtools_subcmds" -- "$cur"))
            ;;
        terminal)
            COMPREPLY=($(compgen -W "$terminal_subcmds" -- "$cur"))
            ;;
        db)
            COMPREPLY=($(compgen -W "$db_subcmds" -- "$cur"))
            ;;
        azure|ado|az)
            COMPREPLY=($(compgen -W "$azure_subcmds" -- "$cur"))
            ;;
        agent)
            COMPREPLY=($(compgen -W "$agent_subcmds" -- "$cur"))
            ;;
        sonar|sq|sonarqube)
            COMPREPLY=($(compgen -W "$sonar_subcmds" -- "$cur"))
            ;;
    esac
}

complete -F _bytebabe_completion bytebabe
EOF

    # Instala o script de autocompletion
    if [[ -f ~/.bashrc ]]; then
        echo "source $COMPLETION_DIR/bytebabe.bash" >> ~/.bashrc
    fi
    if [[ -f ~/.zshrc ]]; then
        echo "source $COMPLETION_DIR/bytebabe.bash" >> ~/.zshrc
    fi
}