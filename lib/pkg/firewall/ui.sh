#!/bin/bash
# UI menus do firewall (source-safe)

show_firewall_menu() {
    echo -e "  ${CYBER_GREEN}1)${RESET}  Instalar/Detectar firewall"
    echo -e "  ${CYBER_GREEN}2)${RESET}  Ver status"
    echo -e "  ${CYBER_GREEN}3)${RESET}  Habilitar firewall"
    echo -e "  ${CYBER_GREEN}4)${RESET}  Desabilitar firewall"
    echo -e "  ${CYBER_GREEN}5)${RESET}  Listar regras"
    echo -e "  ${CYBER_GREEN}6)${RESET}  Adicionar regra"
    echo -e "  ${CYBER_GREEN}7)${RESET}  Remover regra"
    echo -e "  ${CYBER_GREEN}8)${RESET}  Resetar regras"
    echo -e "  ${CYBER_GREEN}9)${RESET}  Perfis rápidos (setup)"
    echo -e "  ${CYBER_GREEN}10)${RESET} Opções avançadas"
    echo -e "  ${CYBER_RED}0)${RESET}  Sair"
    echo
}

show_setup_profiles() {
    prime_header "FIREWALL • PERFIS" "🛡️" "${CYBER_PURPLE}"
    echo -e "  ${CYBER_GREEN}1)${RESET} Desenvolvedor  ${CYBER_GRAY}(HTTP/HTTPS, dev ports, DBs, SSH/Git)${RESET}"
    echo -e "  ${CYBER_GREEN}2)${RESET} DevOps         ${CYBER_GRAY}(containers, k8s, CI/CD, monitoramento)${RESET}"
    echo -e "  ${CYBER_GREEN}3)${RESET} Segurança      ${CYBER_GRAY}(política restrita, VPN, logging, ferramentas)${RESET}"
    echo -e "  ${CYBER_RED}0)${RESET} Voltar"
    echo
}

show_advanced_menu() {
    prime_header "FIREWALL • AVANÇADO" "🛡️" "${CYBER_PURPLE}"
    echo -e "  ${CYBER_GREEN}1)${RESET} Rate limiting"
    echo -e "  ${CYBER_GREEN}2)${RESET} Port forwarding"
    echo -e "  ${CYBER_GREEN}3)${RESET} Nível de logging"
    echo -e "  ${CYBER_GREEN}4)${RESET} Bloquear faixa de IP"
    echo -e "  ${CYBER_GREEN}5)${RESET} Backup/Restore de regras"
    echo -e "  ${CYBER_GREEN}6)${RESET} Conexões ativas"
    echo -e "  ${CYBER_RED}0)${RESET} Voltar"
    echo
}
