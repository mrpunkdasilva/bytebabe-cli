#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

# Exibe ajuda do módulo upgrade
show_upgrade_help() {
  prime_header "SYSTEM ENHANCEMENT PROTOCOL" "🔄" "${CYBER_GREEN}"
  prime_usage "upgrade" "[opções]"
  echo
  prime_section "OPÇÕES"
  echo -e "  ${CYBER_GREEN}-h, --help${RESET}   Mostra esta ajuda"
  prime_examples "upgrade" "up"
  echo
  echo -e "${CYBER_GRAY}Atualiza pacotes via gerenciador detectado (apt/dnf/yum/pacman).${RESET}"
}

run_upgrade() {
  case "${1:-}" in
    -h|--help) show_upgrade_help; return 0 ;;
  esac

  prime_header "SYSTEM ENHANCEMENT PROTOCOL" "🔄" "${CYBER_GREEN}"
  prime_step "Verificando atualizações disponíveis..."

  local pkg_manager
  pkg_manager=$(detect_pkg_manager)

  if [[ "$pkg_manager" == "pacman" ]]; then
    prime_info "Arch Linux detectado. BTW..."
  fi

  case "$pkg_manager" in
    apt)
      prime_step "Usando gerenciador APT"
      sudo apt update && sudo apt upgrade -y
      ;;
    dnf|yum)
      prime_step "Usando gerenciador ${pkg_manager^^}"
      sudo "$pkg_manager" upgrade -y
      ;;
    pacman)
      prime_step "Usando gerenciador Pacman"
      sudo pacman -Syu --noconfirm
      ;;
    *)
      prime_err "Gerenciador de pacotes não suportado."
      return 1
      ;;
  esac
  local rc=$?
  if [[ $rc -ne 0 ]]; then
    prime_err "Atualização falhou (código $rc)."
    return "$rc"
  fi

  local msgs=(
    "Atualização concluída. Sistema turbinado!"
    "Upgrade completo. Pronto pra hackear o planeta!"
    "Sistema na potência máxima!"
    "Sequência de atualização finalizada."
  )
  prime_ok "${msgs[$((RANDOM % ${#msgs[@]}))]}"
  if (( RANDOM % 20 == 0 )); then
    echo -e "${CYBER_PINK}💖 ByteBabe ama você! Tenha um dia byte-tástico! 🚀${RESET}"
  fi
}
