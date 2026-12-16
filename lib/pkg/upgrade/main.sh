#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_upgrade_help() {
  prime_header "SYSTEM ENHANCEMENT PROTOCOL" "🔄" "${CYBER_GREEN}"
  prime_usage "upgrade" "[--native|--flatpak|--snap|--all] [--dry-run] [-y]"
  echo
  prime_section "OPÇÕES"
  echo -e "  ${CYBER_GREEN}--all${RESET}       Atualiza tudo (padrão: nativo + flatpak + snap)"
  echo -e "  ${CYBER_GREEN}--native${RESET}    Só gerenciador nativo"
  echo -e "  ${CYBER_GREEN}--flatpak${RESET}   Só Flatpak"
  echo -e "  ${CYBER_GREEN}--snap${RESET}      Só Snap"
  echo -e "  ${CYBER_GREEN}--dry-run${RESET}   Mostra o que seria atualizado (sem aplicar)"
  echo -e "  ${CYBER_GREEN}-y, --yes${RESET}   Não pedir confirmação"
  echo -e "  ${CYBER_GREEN}-h, --help${RESET}  Mostra esta ajuda"
  prime_examples "upgrade" "upgrade --dry-run" "upgrade --native -y" "up --flatpak"
}

_upgrade_native() {
  local dry="$1"
  local pkg_manager
  pkg_manager=$(detect_pkg_manager)
  prime_section "Nativo (${pkg_manager})"
  case "$pkg_manager" in
    apt)
      prime_step "APT: atualizando índices..."
      sudo apt update
      prime_step "Pacotes atualizáveis:"
      apt list --upgradable 2>/dev/null | sed -n '2,20p' | sed 's/^/  /'
      if $dry; then prime_info "(dry-run) não aplicando apt upgrade."; return 0; fi
      sudo apt upgrade -y
      ;;
    dnf|yum)
      if $dry; then sudo "$pkg_manager" check-update || true; prime_info "(dry-run) não aplicando."; return 0; fi
      sudo "$pkg_manager" upgrade -y
      ;;
    pacman)
      if $dry; then checkupdates 2>/dev/null || pacman -Qu 2>/dev/null || true; prime_info "(dry-run) não aplicando."; return 0; fi
      sudo pacman -Syu --noconfirm
      ;;
    *)
      prime_warn "Gerenciador nativo não suportado."
      return 0
      ;;
  esac
}

_upgrade_flatpak() {
  local dry="$1"
  command -v flatpak &>/dev/null || { prime_info "Flatpak não instalado (pulando)."; return 0; }
  prime_section "Flatpak"
  prime_step "Atualizações Flatpak disponíveis:"
  flatpak remote-ls --updates --columns=name,application,version 2>/dev/null | head -n 15 | sed 's/^/  /' || true
  if $dry; then prime_info "(dry-run) não aplicando flatpak update."; return 0; fi
  flatpak update -y
}

_upgrade_snap() {
  local dry="$1"
  command -v snap &>/dev/null || { prime_info "Snap não instalado (pulando)."; return 0; }
  prime_section "Snap"
  prime_step "Snaps com atualização:"
  snap refresh --list 2>/dev/null | sed 's/^/  /' || true
  if $dry; then prime_info "(dry-run) não aplicando snap refresh."; return 0; fi
  sudo snap refresh
}

_upgrade_fwupd() {
  local dry="$1"
  command -v fwupdmgr &>/dev/null || return 0
  prime_section "Firmware (fwupd)"
  fwupdmgr get-updates 2>/dev/null | sed -n '1,20p' | sed 's/^/  /' || true
  if $dry; then prime_info "(dry-run) não aplicando fwupd."; return 0; fi
  prime_warn "Atualização de firmware pode requerer reboot."
  fwupdmgr update -y 2>/dev/null || prime_warn "fwupd update não aplicado (pode exigir interação)."
}

run_upgrade() {
  local mode="all" dry=false yes=false
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -h|--help) show_upgrade_help; return 0 ;;
      --native) mode="native"; shift ;;
      --flatpak) mode="flatpak"; shift ;;
      --snap) mode="snap"; shift ;;
      --all) mode="all"; shift ;;
      --dry-run) dry=true; shift ;;
      -y|--yes) yes=true; shift ;;
      *) prime_err "Opção desconhecida: $1"; show_upgrade_help; return 1 ;;
    esac
  done

  prime_header "SYSTEM ENHANCEMENT PROTOCOL" "🔄" "${CYBER_GREEN}"
  $dry && prime_warn "Modo dry-run: nada será aplicado."
  if ! $dry && ! $yes; then
    prime_confirm "Iniciar atualização (${mode})?" "Y" || { prime_info "Cancelado."; return 0; }
  fi

  local rc=0
  if [[ "$mode" == "all" || "$mode" == "native" ]]; then _upgrade_native "$dry" || rc=$?; fi
  if [[ "$mode" == "all" || "$mode" == "flatpak" ]]; then _upgrade_flatpak "$dry" || rc=$?; fi
  if [[ "$mode" == "all" || "$mode" == "snap" ]]; then _upgrade_snap "$dry" || rc=$?; fi
  if [[ "$mode" == "all" ]]; then _upgrade_fwupd "$dry" || true; fi

  echo
  prime_divider
  if $dry; then
    prime_ok "Dry-run concluído."
  elif [[ $rc -eq 0 ]]; then
    local msgs=("Atualização concluída. Sistema turbinado!" "Upgrade completo. Pronto pra hackear o planeta!" "Sequência de atualização finalizada.")
    prime_ok "${msgs[$((RANDOM % ${#msgs[@]}))]}"
  else
    prime_err "Upgrade terminou com erros (código $rc)."
  fi
  [[ -f /var/run/reboot-required ]] && prime_warn "Reboot pendente."
  return "$rc"
}
