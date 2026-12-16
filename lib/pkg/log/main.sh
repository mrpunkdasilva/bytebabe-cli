#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_log_help() {
  prime_header "LOG SCANNER" "📜" "${CYBER_YELLOW}"
  prime_usage "log" "<system|monitor|service|clear> [args]"
  echo
  prime_section "COMANDOS"
  echo -e "  ${CYBER_GREEN}system${RESET}            Últimas 20 entradas do journal"
  echo -e "  ${CYBER_GREEN}monitor${RESET}           Acompanha /var/log/syslog em tempo real"
  echo -e "  ${CYBER_GREEN}service${RESET} <nome> [n] Últimas n linhas de um serviço"
  echo -e "  ${CYBER_GREEN}clear${RESET}             Limpa logs do journal (vacuum 100M)"
  prime_examples "log system" "log monitor" "log service nginx 50" "log clear"
}

_colorize_log() {
  awk -v y="$CYBER_YELLOW" -v r="$CYBER_RED" -v g="$CYBER_GREEN" -v n="$RESET" '{
    if ($0 ~ /error|fail|crash|critical/) print r $0 n;
    else if ($0 ~ /warn/) print y $0 n;
    else if ($0 ~ /start|stop|success|ready/) print g $0 n;
    else print $0;
  }'
}

show_system_logs() {
  prime_header "LOG SCANNER" "📜" "${CYBER_YELLOW}"
  prime_section "Journal do sistema (últimas 20)"
  sudo journalctl -n 20 --no-pager 2>/dev/null | _colorize_log
}

monitor_logs() {
  prime_header "LOG SCANNER" "📜" "${CYBER_YELLOW}"
  prime_warn "Monitorando /var/log/syslog em tempo real. Ctrl+C para parar."
  echo
  if [[ ! -r /var/log/syslog ]]; then
    prime_warn "/var/log/syslog não legível; usando journalctl -f."
    sudo journalctl -f -n 50 --no-pager 2>/dev/null | _colorize_log
    return
  fi
  sudo tail -f /var/log/syslog | _colorize_log
}

show_service_logs() {
  local service="$1" lines="${2:-15}"
  prime_header "LOG SCANNER" "📜" "${CYBER_YELLOW}"
  prime_section "Serviço: ${service} (últimas ${lines})"
  if ! systemctl is-active "$service" &>/dev/null; then
    prime_warn "Serviço '${service}' não está ativo (mostrando logs mesmo assim)."
  fi
  sudo journalctl -u "$service" -n "$lines" --no-pager 2>/dev/null | _colorize_log
}

clear_logs() {
  prime_header "LOG SCANNER" "📜" "${CYBER_YELLOW}"
  prime_warn "Isso vai limitar o journal a 100M (journalctl --vacuum-size=100M)."
  prime_confirm "Confirmar limpeza dos logs?" "N" || { prime_info "Operação cancelada."; return 0; }
  prime_step "Limpando logs..."
  sudo journalctl --vacuum-size=100M
  prime_ok "Logs limpos."
}

run_log() {
  case "${1:-}" in
    system)  show_system_logs ;;
    monitor) monitor_logs ;;
    service)
      if [[ -z "${2:-}" ]]; then prime_err "Informe o nome do serviço."; show_log_help; return 1; fi
      show_service_logs "$2" "${3:-15}"
      ;;
    clear)   clear_logs ;;
    -h|--help|"") show_log_help ;;
    *) prime_err "Subcomando desconhecido: $1"; show_log_help; return 1 ;;
  esac
}
