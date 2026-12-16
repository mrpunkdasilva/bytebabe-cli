#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_outdated_help() {
  prime_header "OUTDATED PACKAGES" "📤" "${CYBER_YELLOW}"
  prime_usage "outdated" "[--all]"
  echo
  prime_section "OPÇÕES"
  echo -e "  ${CYBER_GREEN}--all${RESET}       Mostra tudo (sem limite)"
  echo -e "  ${CYBER_GREEN}-h, --help${RESET}  Mostra esta ajuda"
  prime_examples "outdated"
  echo
  echo -e "${CYBER_GRAY}Lista pacotes com atualização disponível (nativo + flatpak + snap).${RESET}"
}

run_outdated() {
  local limit=40
  case "${1:-}" in -h|--help) show_outdated_help; return 0 ;; --all) limit=0 ;; esac

  prime_header "OUTDATED PACKAGES" "📤" "${CYBER_YELLOW}"
  local total=0

  prime_section "Sistema nativo"
  if command -v apt &>/dev/null; then
    prime_step "Atualizando índice APT (sudo)..."
    sudo apt update >/dev/null 2>&1 || true
    local count=0
    while IFS=/ read -r name rest; do
      [[ -z "$name" ]] && continue
      local ver new
      ver=$(apt-cache policy "$name" 2>/dev/null | awk '/Installed:/ {print $2; exit}')
      new=$(apt-cache policy "$name" 2>/dev/null | awk '/Candidate:/ {print $2; exit}')
      printf "  ${CYBER_GREEN}%-28s${RESET} ${CYBER_RED}%s${RESET} → ${CYBER_GREEN}%s${RESET}\n" "$name" "${ver:--}" "${new:--}"
      ((count++)); ((total++))
      (( limit > 0 && count >= limit )) && { prime_info "... (limitado)"; break; }
    done < <(apt list --upgradable 2>/dev/null | awk -F'/' 'NR>1 {print $1}')
    (( count == 0 )) && prime_ok "Nenhum pacote APT desatualizado."
  elif command -v dnf &>/dev/null; then
    local count=0
    while read -r name ver repo; do
      [[ -z "$name" || "$name" == "Last" ]] && continue
      printf "  ${CYBER_GREEN}%-32s${RESET} ${CYBER_YELLOW}%s${RESET}\n" "$name" "$ver"
      ((count++)); ((total++))
      (( limit > 0 && count >= limit )) && break
    done < <(dnf check-update -q 2>/dev/null | awk 'NF==3 {print $1,$2,$3}')
    (( count == 0 )) && prime_ok "Nenhum pacote DNF desatualizado."
  elif command -v pacman &>/dev/null; then
    local count=0
    while read -r name old arrow new; do
      [[ -z "$name" ]] && continue
      printf "  ${CYBER_GREEN}%-28s${RESET} ${CYBER_RED}%s${RESET} → ${CYBER_GREEN}%s${RESET}\n" "$name" "$old" "$new"
      ((count++)); ((total++))
      (( limit > 0 && count >= limit )) && break
    done < <(checkupdates 2>/dev/null || pacman -Qu 2>/dev/null)
    (( count == 0 )) && prime_ok "Nenhum pacote pacman desatualizado."
  else
    prime_warn "Gerenciador nativo não suportado."
  fi

  prime_section "Flatpak"
  if command -v flatpak &>/dev/null; then
    local count=0
    while IFS=$'\t' read -r name appid branch installed; do
      [[ -z "$name" ]] && continue
      printf "  ${CYBER_GREEN}%-28s${RESET} ${CYBER_GRAY}%s${RESET}\n" "$name" "$appid"
      ((count++)); ((total++))
      (( limit > 0 && count >= limit )) && break
    done < <(flatpak remote-ls --updates --columns=name,application,branch,version 2>/dev/null)
    (( count == 0 )) && prime_ok "Flatpaks em dia."
  else
    prime_info "Flatpak não instalado (ignorado)."
  fi

  prime_section "Snap"
  if command -v snap &>/dev/null; then
    local count=0
    while read -r name ver rev size notes; do
      [[ "$name" == "Name" || -z "$name" ]] && continue
      printf "  ${CYBER_GREEN}%-28s${RESET} ${CYBER_YELLOW}%s${RESET}\n" "$name" "$ver"
      ((count++)); ((total++))
    done < <(snap refresh --list 2>/dev/null)
    (( count == 0 )) && prime_ok "Snaps em dia."
  else
    prime_info "Snap não instalado (ignorado)."
  fi

  echo
  prime_divider
  if (( total > 0 )); then
    prime_warn "Total: ${total} atualização(ões) disponível(is)."
    prime_info "Aplique com: ${CYBER_CYAN}prime upgrade${RESET}"
  else
    prime_ok "Tudo em dia!"
  fi
}
