#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_health_help() {
  prime_header "PACKAGE HEALTH" "🩺" "${CYBER_GREEN}"
  prime_usage "health" "[--fix]"
  echo
  prime_section "CHECAGENS"
  echo -e "  ${CYBER_GREEN}•${RESET} Locks do apt/dpkg"
  echo -e "  ${CYBER_GREEN}•${RESET} Dependências quebradas"
  echo -e "  ${CYBER_GREEN}•${RESET} Pacotes órfãos / autoremove"
  echo -e "  ${CYBER_GREEN}•${RESET} Serviços systemd com falha"
  echo -e "  ${CYBER_GREEN}•${RESET} Reboot pendente / kernel"
  echo -e "  ${CYBER_GREEN}•${RESET} Flatpak runtimes não usados"
  echo
  prime_section "OPÇÕES"
  echo -e "  ${CYBER_GREEN}--fix${RESET}       Aplica correções seguras (apt --fix-broken, autoremove) com confirmação"
  echo -e "  ${CYBER_GREEN}-h, --help${RESET}  Mostra esta ajuda"
  prime_examples "health" "health --fix"
}

run_health() {
  local do_fix=false
  case "${1:-}" in -h|--help) show_health_help; return 0 ;; --fix) do_fix=true ;; esac

  prime_header "PACKAGE HEALTH" "🩺" "${CYBER_GREEN}"
  local issues=0

  prime_section "Gerenciador de pacotes"
  local pm; pm=$(detect_pkg_manager 2>/dev/null || echo "?")
  prime_label "Detectado:" "$pm"

  if command -v apt &>/dev/null; then
    prime_section "Locks (dpkg/apt)"
    local locked=0
    for f in /var/lib/dpkg/lock-frontend /var/lib/apt/lists/lock /var/cache/apt/archives/lock; do
      if fuser "$f" &>/dev/null; then
        prime_warn "Lock ativo: $f (processo em uso)"
        locked=1; ((issues++))
      fi
    done
    (( locked == 0 )) && prime_ok "Sem locks ativos."

    prime_section "Dependências quebradas"
    local broken
    broken=$(apt-get check 2>&1 || true)
    if echo "$broken" | grep -qi "broken\|unmet"; then
      prime_err "Dependências quebradas detectadas."
      echo "$broken" | tail -n 10 | sed 's/^/  /'
      ((issues++))
      if $do_fix; then
        prime_confirm "Rodar 'sudo apt --fix-broken install -y'?" "N" && sudo apt --fix-broken install -y
      fi
    else
      prime_ok "Sem dependências quebradas."
    fi

    prime_section "Pacotes órfãos (autoremove)"
    local orphans
    orphans=$(apt-get -s autoremove 2>/dev/null | awk '/^Remv/ {print $2}')
    local ocount
    ocount=$(echo "$orphans" | sed '/^$/d' | wc -l | tr -d ' ')
    if (( ocount > 0 )); then
      prime_warn "${ocount} pacote(s) órfão(s) para autoremove."
      echo "$orphans" | sed '/^$/d' | head -n 15 | sed 's/^/  • /'
      ((issues++))
      if $do_fix; then
        prime_confirm "Remover órfãos com 'sudo apt autoremove -y'?" "N" && sudo apt autoremove -y
      fi
    else
      prime_ok "Sem órfãos."
    fi
  fi

  if command -v pacman &>/dev/null; then
    prime_section "Órfãos (pacman -Qtdq)"
    local o; o=$(pacman -Qtdq 2>/dev/null || true)
    if [[ -n "$o" ]]; then
      prime_warn "Órfãos encontrados:"; echo "$o" | sed 's/^/  • /'
      ((issues++))
      if $do_fix; then
        prime_confirm "Remover órfãos (pacman -Rns)?" "N" && sudo pacman -Rns --noconfirm $(pacman -Qtdq)
      fi
    else
      prime_ok "Sem órfãos."
    fi
  fi

  prime_section "Serviços com falha (systemd)"
  if command -v systemctl &>/dev/null; then
    local failed
    failed=$(systemctl --failed --no-legend 2>/dev/null | awk '{print $1}')
    local fcount; fcount=$(echo "$failed" | sed '/^$/d' | wc -l | tr -d ' ')
    if (( fcount > 0 )); then
      prime_warn "${fcount} serviço(s) com falha:"
      echo "$failed" | sed '/^$/d' | head -n 10 | sed 's/^/  • /'
      ((issues++))
    else
      prime_ok "Nenhum serviço com falha."
    fi
  fi

  prime_section "Reboot / kernel"
  if [[ -f /var/run/reboot-required ]]; then
    prime_warn "Reboot pendente (/var/run/reboot-required)."
    [[ -f /var/run/reboot-required.pkgs ]] && sed 's/^/  • /' /var/run/reboot-required.pkgs
    ((issues++))
  else
    prime_ok "Sem reboot pendente."
  fi

  prime_section "Flatpak"
  if command -v flatpak &>/dev/null; then
    local unused
    unused=$(flatpak uninstall --unused --noninteractive 2>/dev/null | awk '/^ /{print $0}' || true)
    # fallback count
    local ucount
    ucount=$(flatpak list --runtime --columns=application 2>/dev/null | wc -l | tr -d ' ')
    prime_info "Runtimes instalados: ${ucount}. Use ${CYBER_CYAN}prime clean deep${RESET} para limpar não usados."
  else
    prime_info "Flatpak não instalado."
  fi

  echo
  prime_divider
  if (( issues > 0 )); then
    prime_warn "Saúde: ${issues} ponto(s) de atenção."
  else
    prime_ok "Sistema saudável."
  fi
}
