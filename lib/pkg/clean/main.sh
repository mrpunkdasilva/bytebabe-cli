#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_clean_help() {
  prime_header "SYSTEM PURGE" "🧹" "${CYBER_BLUE}"
  prime_usage "clean" "<basic|deep> [opções]"
  echo
  prime_section "MODOS"
  echo -e "  ${CYBER_GREEN}basic${RESET}   Limpeza segura (cache, logs 7d, órfãos, thumbnails)"
  echo -e "  ${CYBER_RED}deep${RESET}    Limpeza profunda (+tmp, pacotes, docker/flatpak) — pede confirmação"
  prime_examples "clean basic" "clean deep"
}

basic_clean() {
  prime_header "SYSTEM PURGE" "🧹" "${CYBER_BLUE}"
  prime_section "Limpeza básica"

  prime_step "Limpando cache do sistema..."
  sudo rm -rf /var/cache/* 2>/dev/null
  prime_ok "Cache do sistema limpo."

  prime_step "Rotacionando logs (mantendo 7 dias)..."
  sudo journalctl --vacuum-time=7d 2>/dev/null
  prime_ok "Logs rotacionados."

  prime_step "Removendo pacotes órfãos..."
  if command -v apt-get &>/dev/null; then
    sudo apt-get autoremove -y 2>/dev/null && prime_ok "Órfãos removidos (APT)."
  elif command -v dnf &>/dev/null; then
    sudo dnf autoremove -y 2>/dev/null && prime_ok "Órfãos removidos (DNF)."
  elif command -v yum &>/dev/null; then
    sudo yum autoremove -y 2>/dev/null && prime_ok "Órfãos removidos (YUM)."
  elif command -v pacman &>/dev/null; then
    sudo pacman -Rns --noconfirm $(pacman -Qtdq 2>/dev/null) 2>/dev/null || true
    prime_ok "Órfãos verificados (pacman)."
  else
    prime_warn "Nenhum gerenciador conhecido para órfãos."
  fi

  prime_step "Limpando thumbnails do usuário..."
  rm -rf ~/.cache/thumbnails/* 2>/dev/null
  prime_ok "Thumbnails limpos."

  prime_divider
  prime_ok "Limpeza básica concluída."
}

deep_clean() {
  prime_header "SYSTEM PURGE • DEEP" "☠️" "${CYBER_RED}"
  prime_warn "Limpeza profunda remove caches de pacotes, /tmp, docker e runtimes flatpak não usados."
  prime_confirm "Tem certeza que deseja continuar?" "N" || { prime_info "Operação cancelada."; return 0; }

  prime_section "Limpeza profunda"

  prime_step "Limpando cache de pacotes..."
  if command -v apt-get &>/dev/null; then
    sudo apt-get clean 2>/dev/null
  elif command -v dnf &>/dev/null; then
    sudo dnf clean all 2>/dev/null
  elif command -v yum &>/dev/null; then
    sudo yum clean all 2>/dev/null
  elif command -v pacman &>/dev/null; then
    sudo pacman -Sc --noconfirm 2>/dev/null
  fi
  prime_ok "Cache de pacotes limpo."

  prime_step "Limpando arquivos temporários (/tmp, /var/tmp)..."
  sudo rm -rf /tmp/* /var/tmp/* 2>/dev/null
  prime_ok "Temporários removidos."

  if command -v docker &>/dev/null; then
    prime_step "Limpando recursos Docker não utilizados..."
    docker system prune -af 2>/dev/null && prime_ok "Docker limpo."
  fi

  if command -v flatpak &>/dev/null; then
    prime_step "Removendo runtimes Flatpak não usados..."
    flatpak uninstall --unused -y 2>/dev/null && prime_ok "Flatpak não usados removidos."
  fi

  prime_step "Esvaziando lixeira do usuário..."
  rm -rf ~/.local/share/Trash/* 2>/dev/null
  prime_ok "Lixeira esvaziada."

  prime_divider
  prime_ok "Limpeza profunda concluída."
}

run_clean() {
  case "${1:-}" in
    -h|--help|"") show_clean_help; [[ -n "${1:-}" ]] && return 0; echo; prime_info "Escolha um modo: basic ou deep."; return 0 ;;
    basic)  basic_clean ;;
    deep)   deep_clean ;;
    *)
      prime_err "Modo desconhecido: $1"
      show_clean_help
      return 1
      ;;
  esac
}
