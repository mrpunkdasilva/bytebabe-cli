#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_clean_help() {
  prime_header "SYSTEM PURGE" "🧹" "${CYBER_BLUE}"
  prime_usage "clean" "<basic|deep> [--dry-run]"
  echo
  prime_section "MODOS"
  echo -e "  ${CYBER_GREEN}basic${RESET}   Limpeza segura (cache, logs 7d, órfãos, thumbnails)"
  echo -e "  ${CYBER_RED}deep${RESET}    Limpeza profunda (+tmp, pacotes, docker/flatpak) — pede confirmação"
  prime_section "OPÇÕES"
  echo -e "  ${CYBER_GREEN}--dry-run${RESET}  Estima o que seria limpo, sem apagar"
  prime_examples "clean basic" "clean deep" "clean basic --dry-run"
}

_human_size() { du -sh "$1" 2>/dev/null | cut -f1; }

basic_clean() {
  local dry="${1:-false}"
  prime_header "SYSTEM PURGE" "🧹" "${CYBER_BLUE}"
  prime_section "Limpeza básica"
  $dry && prime_warn "Modo dry-run: nada será apagado."

  prime_step "Cache do sistema (/var/cache)..."
  local csize; csize=$(_human_size /var/cache 2>/dev/null || echo "?")
  prime_label "Tamanho:" "${csize:-?}"
  if ! $dry; then sudo rm -rf /var/cache/* 2>/dev/null; prime_ok "Cache do sistema limpo."; else prime_info "(dry-run) pularia limpeza."; fi

  prime_step "Logs do journal (mantendo 7 dias)..."
  local jsize; jsize=$(journalctl --disk-usage 2>/dev/null | awk -F': ' '{print $2}' || echo "?")
  prime_label "Journal:" "${jsize:-?}"
  if ! $dry; then sudo journalctl --vacuum-time=7d 2>/dev/null; prime_ok "Logs rotacionados."; else prime_info "(dry-run) pularia vacuum."; fi

  prime_step "Pacotes órfãos..."
  if command -v apt-get &>/dev/null; then
    local o; o=$(apt-get -s autoremove 2>/dev/null | awk '/^Remv/ {print $2}' | wc -l | tr -d ' ')
    prime_label "Órfãos:" "${o:-0}"
    if ! $dry; then sudo apt-get autoremove -y 2>/dev/null && prime_ok "Órfãos removidos (APT)."; fi
  elif command -v dnf &>/dev/null; then
    if ! $dry; then sudo dnf autoremove -y 2>/dev/null && prime_ok "Órfãos removidos (DNF)."; else prime_info "(dry-run) dnf autoremove."; fi
  elif command -v yum &>/dev/null; then
    if ! $dry; then sudo yum autoremove -y 2>/dev/null && prime_ok "Órfãos removidos (YUM)."; fi
  elif command -v pacman &>/dev/null; then
    local o; o=$(pacman -Qtdq 2>/dev/null | wc -l | tr -d ' ')
    prime_label "Órfãos:" "${o:-0}"
    if ! $dry && [[ "${o:-0}" -gt 0 ]]; then sudo pacman -Rns --noconfirm $(pacman -Qtdq) 2>/dev/null || true; prime_ok "Órfãos removidos (pacman)."; fi
  else
    prime_warn "Nenhum gerenciador conhecido para órfãos."
  fi

  prime_step "Thumbnails do usuário..."
  local tsize; tsize=$(_human_size ~/.cache/thumbnails 2>/dev/null || echo "0")
  prime_label "Tamanho:" "${tsize:-0}"
  if ! $dry; then rm -rf ~/.cache/thumbnails/* 2>/dev/null; prime_ok "Thumbnails limpos."; fi

  prime_divider
  if $dry; then prime_ok "Dry-run concluído (nada foi apagado)."; else prime_ok "Limpeza básica concluída."; fi
}

deep_clean() {
  local dry="${1:-false}"
  prime_header "SYSTEM PURGE • DEEP" "☠️" "${CYBER_RED}"
  prime_warn "Limpeza profunda remove caches de pacotes, /tmp, docker e runtimes flatpak não usados."
  if $dry; then
    prime_warn "Modo dry-run: estimando sem apagar."
  else
    prime_confirm "Tem certeza que deseja continuar?" "N" || { prime_info "Operação cancelada."; return 0; }
  fi

  prime_section "Limpeza profunda"

  prime_step "Cache de pacotes..."
  if command -v apt-get &>/dev/null; then
    local s; s=$(_human_size /var/cache/apt/archives 2>/dev/null || echo "?")
    prime_label "APT cache:" "${s:-?}"
    if ! $dry; then sudo apt-get clean 2>/dev/null; prime_ok "Cache APT limpo."; fi
  elif command -v dnf &>/dev/null; then
    if ! $dry; then sudo dnf clean all 2>/dev/null; prime_ok "Cache DNF limpo."; else prime_info "(dry-run) dnf clean all"; fi
  elif command -v pacman &>/dev/null; then
    if ! $dry; then sudo pacman -Sc --noconfirm 2>/dev/null; prime_ok "Cache pacman limpo."; else prime_info "(dry-run) pacman -Sc"; fi
  fi

  prime_step "Temporários (/tmp, /var/tmp)..."
  prime_label "/tmp:" "$(_human_size /tmp 2>/dev/null || echo "?")"
  prime_label "/var/tmp:" "$(_human_size /var/tmp 2>/dev/null || echo "?")"
  if ! $dry; then sudo rm -rf /tmp/* /var/tmp/* 2>/dev/null; prime_ok "Temporários removidos."; fi

  if command -v docker &>/dev/null; then
    prime_step "Docker (imagens/containers/cache não usados)..."
    docker system df 2>/dev/null | sed 's/^/  /' || true
    if ! $dry; then docker system prune -af 2>/dev/null && prime_ok "Docker limpo."; fi
  fi

  if command -v flatpak &>/dev/null; then
    prime_step "Flatpak runtimes não usados..."
    flatpak uninstall --unused 2>/dev/null | sed -n '1,10p' | sed 's/^/  /' || true
    if ! $dry; then flatpak uninstall --unused -y 2>/dev/null && prime_ok "Flatpak não usados removidos."; fi
  fi

  prime_step "Lixeira do usuário..."
  prime_label "Trash:" "$(_human_size ~/.local/share/Trash 2>/dev/null || echo "0")"
  if ! $dry; then rm -rf ~/.local/share/Trash/* 2>/dev/null; prime_ok "Lixeira esvaziada."; fi

  prime_divider
  if $dry; then prime_ok "Dry-run concluído (nada foi apagado)."; else prime_ok "Limpeza profunda concluída."; fi
}

run_clean() {
  local mode="" dry=false
  for a in "$@"; do
    case "$a" in --dry-run) dry=true ;; -h|--help) show_clean_help; return 0 ;; basic|deep) mode="$a" ;; *) ;; esac
  done
  case "$mode" in
    basic) basic_clean "$dry" ;;
    deep)  deep_clean "$dry" ;;
    "")
      show_clean_help; echo; prime_info "Escolha um modo: basic ou deep."; return 0 ;;
    *)
      prime_err "Modo desconhecido: $mode"; show_clean_help; return 1 ;;
  esac
}
