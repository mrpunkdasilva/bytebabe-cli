#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_list_help() {
  prime_header "CYBERWARE CATALOG" "📋" "${CYBER_CYAN}"
  prime_usage "list" "[--packages|--services] [--all]"
  echo
  prime_section "OPÇÕES"
  echo -e "  ${CYBER_GREEN}--packages${RESET}   Lista pacotes instalados (padrão)"
  echo -e "  ${CYBER_GREEN}--services${RESET}   Lista serviços systemd em execução"
  echo -e "  ${CYBER_GREEN}--all${RESET}        Mostra lista completa (sem truncar)"
  prime_examples "list" "list --packages --all" "list --services"
}

list_packages() {
  local show_all="${1:-false}"
  prime_header "CYBERWARE CATALOG" "📋" "${CYBER_CYAN}"
  prime_section "Pacotes instalados"
  local limit_cmd=(head -n 25)
  $show_all && limit_cmd=(cat)

  if command -v apt &>/dev/null; then
    prime_info "Fonte: APT (dpkg)"
    dpkg-query -W -f='  ${Package}\t${Version}\n' 2>/dev/null | "${limit_cmd[@]}" \
      | awk -F'\t' '{printf "  \033[38;5;118m%-36s\033[0m \033[38;5;244m%s\033[0m\n", $1, $2}'
  elif command -v dnf &>/dev/null; then
    prime_info "Fonte: DNF/RPM"
    rpm -qa --qf '  %{NAME}\t%{VERSION}-%{RELEASE}\n' 2>/dev/null | sort | "${limit_cmd[@]}" \
      | awk -F'\t' '{printf "  \033[38;5;118m%-36s\033[0m \033[38;5;244m%s\033[0m\n", $1, $2}'
  elif command -v pacman &>/dev/null; then
    prime_info "Fonte: pacman"
    pacman -Q 2>/dev/null | "${limit_cmd[@]}" \
      | awk '{printf "  \033[38;5;118m%-36s\033[0m \033[38;5;244m%s\033[0m\n", $1, $2}'
  else
    prime_err "Nenhum gerenciador de pacotes suportado encontrado."
    return 1
  fi

  if ! $show_all; then
    echo
    prime_info "Mostrando os 25 primeiros. Use ${CYBER_CYAN}--all${RESET} para ver tudo."
  fi
}

list_services() {
  prime_header "CYBERWARE CATALOG" "🛠️" "${CYBER_CYAN}"
  prime_section "Serviços systemd em execução"
  if ! command -v systemctl &>/dev/null; then
    prime_err "systemctl não disponível neste sistema."
    return 1
  fi
  systemctl list-units --type=service --state=running --no-pager --no-legend 2>/dev/null \
    | awk '{printf "  \033[38;5;118m●\033[0m %-40s \033[38;5;244m%s\033[0m\n", $1, $4}' | head -n 30
  echo
  prime_info "Mostrando até 30 serviços ativos."
}

run_list() {
  case "${1:-}" in
    -h|--help) show_list_help; return 0 ;;
    --services)
      list_services
      ;;
    --packages|"")
      local show_all=false
      [[ "${2:-}" == "--all" || "${1:-}" == "--all" ]] && show_all=true
      list_packages "$show_all"
      ;;
    --all)
      list_packages true
      ;;
    *)
      prime_err "Opção desconhecida: $1"
      show_list_help
      return 1
      ;;
  esac
}
