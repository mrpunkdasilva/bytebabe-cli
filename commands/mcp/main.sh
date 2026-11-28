#!/bin/bash

# ==================================================
# MODULE MCP — diagnóstico do servidor MCP do ByteBabe
# ==================================================

source "${BASE_DIR}/lib/core/colors.sh"
source "${BASE_DIR}/lib/core/helpers.sh"

show_mcp_header() {
    echo -e "${CYBER_PINK}"
    echo '╔══════════════════════════════════════════════╗'
    echo '║         ⛁ BYTEBABE MCP SERVER ⛁             ║'
    echo '╚══════════════════════════════════════════════╝'
    echo -e "${RESET}"
    cyber_divider
}

mcp_usage() {
    echo -e "${CYBER_CYAN}Uso: bytebabe mcp <comando>${RESET}"
    echo ""
    echo -e "${CYBER_YELLOW}Comandos:${RESET}"
    echo -e "${CYBER_GREEN}  status${RESET}    Verifica Node.js, dependências e o entrypoint do servidor"
    echo -e "${CYBER_GREEN}  help${RESET}      Mostra esta ajuda e o comando de configuração do client"
    echo ""
    echo -e "${CYBER_GRAY}╰┈➤ O servidor fala MCP sobre stdio; use o caminho abaixo no seu client:${RESET}"
    echo -e "${CYBER_CYAN}  node ${BASE_DIR}/mcp/src/index.js${RESET}"
}

mcp_status() {
    local server="${BASE_DIR}/mcp/src/index.js"
    local sdk="${BASE_DIR}/mcp/node_modules/@modelcontextprotocol/sdk"
    local result=0

    if command -v node >/dev/null 2>&1; then
        echo -e "${CYBER_GREEN}✔ Node.js $(node --version)${RESET}"
    else
        echo -e "${CYBER_RED}✘ Node.js ausente${RESET}"
        echo -e "${CYBER_GRAY}╰┈➤ Instale Node.js 18+: https://nodejs.org/${RESET}"
        result=1
    fi

    if [[ -f "$server" ]]; then
        echo -e "${CYBER_GREEN}✔ Entrypoint ${server}${RESET}"
    else
        echo -e "${CYBER_RED}✘ Entrypoint ausente: ${server}${RESET}"
        result=1
    fi

    if [[ -d "$sdk" ]]; then
        echo -e "${CYBER_GREEN}✔ Dependências do MCP instaladas${RESET}"
    else
        echo -e "${CYBER_RED}✘ Dependências ausentes${RESET}"
        echo -e "${CYBER_GRAY}╰┈➤ Rode: cd ${BASE_DIR}/mcp && npm install${RESET}"
        result=1
    fi

    return "$result"
}

main() {
    local action="${1:-status}"
    [[ $# -gt 0 ]] && shift

    case "$action" in
        status)
            show_mcp_header
            mcp_status
            ;;
        help|-h|--help)
            show_mcp_header
            mcp_usage
            ;;
        *)
            show_mcp_header
            mcp_usage
            echo -e "${CYBER_RED}✘ Ação desconhecida: ${action}${RESET}"
            return 1
            ;;
    esac
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
