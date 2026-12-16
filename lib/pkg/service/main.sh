#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_service_help() {
  prime_header "SERVICE HACKER" "🛠️" "${CYBER_PINK}"
  prime_usage "service" "<scan|activate|terminate|reboot|diagnose> [serviço]"
  echo
  prime_section "COMANDOS"
  echo -e "  ${CYBER_GREEN}scan${RESET}                 Lista serviços (ativos/inativos)"
  echo -e "  ${CYBER_GREEN}activate <svc>${RESET}       Inicia um serviço"
  echo -e "  ${CYBER_GREEN}terminate <svc>${RESET}      Para um serviço"
  echo -e "  ${CYBER_GREEN}reboot <svc>${RESET}         Reinicia um serviço"
  echo -e "  ${CYBER_GREEN}diagnose <svc>${RESET}       Mostra status detalhado"
  prime_examples "service scan" "service activate nginx" "service diagnose docker"
  echo
  prime_info "Sem argumentos: abre modo interativo."
}

list_services() {
  prime_header "SERVICE HACKER" "🛠️" "${CYBER_PINK}"
  prime_section "Serviços do sistema (top 25)"
  systemctl list-units --type=service --all --no-pager --no-legend 2>/dev/null \
    | awk '{print $1, $3}' | head -n 25 \
    | while read -r svc state; do
        if [[ "$state" == "active" ]]; then
          printf "  ${CYBER_GREEN}● %-45s${RESET} ${CYBER_GREEN}ativo${RESET}\n" "$svc"
        elif [[ "$state" == "failed" ]]; then
          printf "  ${CYBER_RED}● %-45s${RESET} ${CYBER_RED}falhou${RESET}\n" "$svc"
        else
          printf "  ${CYBER_GRAY}○ %-45s${RESET} ${CYBER_GRAY}%s${RESET}\n" "$svc" "$state"
        fi
      done
}

service_action() {
  local action="$1" service="$2"
  if [[ -z "$service" ]]; then
    prime_err "Informe o nome do serviço."
    return 1
  fi
  case "$action" in
    start)
      prime_step "Ativando ${service}..."
      sudo systemctl start "$service" && prime_ok "${service} ativado." || { prime_err "Falha ao ativar ${service}."; return 1; }
      ;;
    stop)
      prime_warn "Isso vai parar o serviço '${service}'."
      prime_confirm "Confirmar?" "N" || { prime_info "Cancelado."; return 0; }
      prime_step "Parando ${service}..."
      sudo systemctl stop "$service" && prime_ok "${service} parado." || { prime_err "Falha ao parar ${service}."; return 1; }
      ;;
    restart)
      prime_step "Reiniciando ${service}..."
      sudo systemctl restart "$service" && prime_ok "${service} reiniciado." || { prime_err "Falha ao reiniciar ${service}."; return 1; }
      ;;
    status)
      prime_section "Diagnóstico: ${service}"
      sudo systemctl status "$service" --no-pager -l 2>&1 | sed 's/^/  /'
      ;;
  esac
}

interactive_mode() {
  while true; do
    prime_header "SERVICE HACKER" "🛠️" "${CYBER_PINK}"
    echo -e "  ${CYBER_GREEN}1)${RESET} Scan (listar serviços)"
    echo -e "  ${CYBER_GREEN}2)${RESET} Ativar serviço"
    echo -e "  ${CYBER_GREEN}3)${RESET} Parar serviço"
    echo -e "  ${CYBER_GREEN}4)${RESET} Reiniciar serviço"
    echo -e "  ${CYBER_GREEN}5)${RESET} Diagnóstico"
    echo -e "  ${CYBER_RED}6)${RESET} Sair"
    echo
    local choice svc
    prime_prompt choice "Escolha [1-6]"
    case "$choice" in
      1) list_services ;;
      2) prime_prompt svc "Serviço para ativar";   service_action start "$svc" ;;
      3) prime_prompt svc "Serviço para parar";    service_action stop "$svc" ;;
      4) prime_prompt svc "Serviço para reiniciar"; service_action restart "$svc" ;;
      5) prime_prompt svc "Serviço para diagnosticar"; service_action status "$svc" ;;
      6|q|Q) prime_info "Saindo."; return 0 ;;
      *) prime_warn "Opção inválida." ;;
    esac
    echo
    read -r -p "$(echo -e "${CYBER_GRAY}Enter para continuar...${RESET}")" _
  done
}

direct_mode() {
  case "$1" in
    scan)      list_services ;;
    activate)  service_action start "$2" ;;
    terminate) service_action stop "$2" ;;
    reboot)    service_action restart "$2" ;;
    diagnose)  service_action status "$2" ;;
    -h|--help) show_service_help ;;
    *)
      prime_err "Comando de serviço inválido: ${1:-<vazio>}"
      show_service_help
      return 1
      ;;
  esac
}
