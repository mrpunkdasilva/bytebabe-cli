#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_remove_help() {
  prime_header "LEGACY MODULE PURGE" "☠️" "${CYBER_RED}"
  prime_usage "remove" "[opções] <pacote>"
  echo
  prime_section "OPÇÕES"
  echo -e "  ${CYBER_GREEN}-c, --complete${RESET}   Remove pacote + dependências"
  echo -e "  ${CYBER_GREEN}-p, --purge${RESET}      Remove pacote + dependências + configs"
  echo -e "  ${CYBER_GREEN}-h, --help${RESET}       Mostra esta ajuda"
  prime_examples "remove nginx" "rm -c mongodb" "remove --purge mysql"
  echo
  prime_section "MODOS"
  echo -e "  ${CYBER_GREEN}simples${RESET}    remove só o pacote"
  echo -e "  ${CYBER_YELLOW}completo${RESET}   remove pacote e dependências"
  echo -e "  ${CYBER_RED}purge${RESET}      remove pacote, dependências e configs"
}

simple_remove() {
  local package="$1"
  prime_step "Removendo ${package} (simples)..."
  if command -v apt-get &>/dev/null; then
    sudo apt-get remove -y "$package"
  elif command -v dnf &>/dev/null; then
    sudo dnf remove -y "$package"
  elif command -v pacman &>/dev/null; then
    sudo pacman -R --noconfirm "$package"
  else
    prime_err "Nenhum gerenciador de pacotes compatível encontrado."
    return 1
  fi
}

complete_remove() {
  local package="$1"
  prime_step "Removendo ${package} + dependências (completo)..."
  if command -v apt-get &>/dev/null; then
    sudo apt-get autoremove -y "$package"
  elif command -v dnf &>/dev/null; then
    sudo dnf autoremove -y "$package"
  elif command -v pacman &>/dev/null; then
    sudo pacman -Rs --noconfirm "$package"
  else
    prime_err "Nenhum gerenciador de pacotes compatível encontrado."
    return 1
  fi
}

purge_remove() {
  local package="$1"
  prime_step "Purgando ${package} + configs (purge)..."
  if command -v apt-get &>/dev/null; then
    sudo apt-get purge -y "$package" && sudo apt-get autoremove -y
  elif command -v dnf &>/dev/null; then
    sudo dnf remove -y "$package" && sudo dnf clean all
  elif command -v pacman &>/dev/null; then
    sudo pacman -Rns --noconfirm "$package"
  else
    prime_err "Nenhum gerenciador de pacotes compatível encontrado."
    return 1
  fi
}

run_remove() {
  prime_header "LEGACY MODULE PURGE" "☠️" "${CYBER_RED}"

  local mode="simple" package=""
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -c|--complete) mode="complete"; shift ;;
      -p|--purge)    mode="purge"; shift ;;
      -h|--help)     show_remove_help; return 0 ;;
      -*)            prime_err "Opção desconhecida: $1"; show_remove_help; return 1 ;;
      *)             package="$1"; shift ;;
    esac
  done

  if [[ -z "$package" ]]; then
    prime_prompt package "Nome do pacote a remover"
  fi
  if [[ -z "$package" ]]; then
    prime_err "Nenhum pacote informado."
    return 1
  fi

  local label="$mode"
  [[ "$mode" == "simple" ]] && label="remoção simples"
  [[ "$mode" == "complete" ]] && label="remoção completa (+deps)"
  [[ "$mode" == "purge" ]] && label="PURGE (+deps+configs)"

  prime_warn "Ação: ${label} de '${package}'."
  prime_confirm "Confirmar remoção?" "N" || { prime_info "Operação cancelada."; return 0; }

  local rc=0
  case "$mode" in
    simple)   simple_remove "$package" || rc=$? ;;
    complete) complete_remove "$package" || rc=$? ;;
    purge)    purge_remove "$package" || rc=$? ;;
  esac

  if [[ $rc -eq 0 ]]; then
    prime_ok "Pacote '${package}' removido (${mode})."
  else
    prime_err "Falha ao remover '${package}'."
  fi
  return "$rc"
}
