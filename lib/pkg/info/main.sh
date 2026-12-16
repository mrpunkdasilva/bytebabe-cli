#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_info_help() {
  prime_header "PACKAGE INSPECTOR" "🔎" "${CYBER_BLUE}"
  prime_usage "info" "<pacote> | files <pacote> | deps <pacote>"
  echo
  prime_section "COMANDOS"
  echo -e "  ${CYBER_GREEN}info <pacote>${RESET}         Informações do pacote"
  echo -e "  ${CYBER_GREEN}info files <pacote>${RESET}   Lista arquivos do pacote"
  echo -e "  ${CYBER_GREEN}info deps <pacote>${RESET}    Mostra dependências"
  prime_examples "info nginx" "info files python3" "info deps nodejs"
}

show_package_info() {
  local pkg="$1"
  prime_header "PACKAGE INSPECTOR" "🔎" "${CYBER_BLUE}"
  prime_section "Pacote: $pkg"

  if command -v apt &>/dev/null; then
    apt show "$pkg" 2>/dev/null | grep -E 'Package|Version|Priority|Section|Maintainer|Depends|Description' \
      | awk -F': ' -v c="$CYBER_CYAN" -v r="$RESET" '{printf "  %s%-14s%s %s\n", c, $1":", r, $2}'
    echo
    prime_section "Arquivos (primeiros 20)"
    dpkg -L "$pkg" 2>/dev/null | head -n 20 || prime_warn "Pacote não instalado ou sem lista de arquivos."
  elif command -v dnf &>/dev/null; then
    dnf info "$pkg" 2>/dev/null | grep -E 'Name|Version|Release|Architecture|Size|License|Summary' \
      | awk -F': ' -v c="$CYBER_CYAN" -v r="$RESET" '{printf "  %s%-14s%s %s\n", c, $1":", r, $2}'
    echo
    prime_section "Arquivos (primeiros 20)"
    rpm -ql "$pkg" 2>/dev/null | head -n 20
  elif command -v pacman &>/dev/null; then
    pacman -Qi "$pkg" 2>/dev/null | grep -E 'Name|Version|Description|Architecture|URL|Depends On' \
      | awk -F': ' -v c="$CYBER_CYAN" -v r="$RESET" '{printf "  %s%-14s%s %s\n", c, $1":", r, $2}'
    echo
    prime_section "Arquivos (primeiros 20)"
    pacman -Ql "$pkg" 2>/dev/null | head -n 20 | awk '{print "  "$2}'
  else
    prime_err "Nenhum gerenciador de pacotes suportado encontrado."
    return 1
  fi
  echo
  prime_info "Use ${CYBER_CYAN}prime info files $pkg${RESET} para a lista completa."
}

show_package_files() {
  local pkg="$1"
  prime_header "PACKAGE INSPECTOR" "📂" "${CYBER_BLUE}"
  prime_section "Arquivos de: $pkg"
  if command -v apt &>/dev/null; then
    dpkg -L "$pkg" 2>/dev/null
  elif command -v dnf &>/dev/null; then
    rpm -ql "$pkg" 2>/dev/null
  elif command -v pacman &>/dev/null; then
    pacman -Ql "$pkg" 2>/dev/null | awk '{print $2}'
  else
    prime_err "Nenhum gerenciador de pacotes suportado."
    return 1
  fi
}

show_dependencies() {
  local pkg="$1"
  prime_header "PACKAGE INSPECTOR" "🔗" "${CYBER_BLUE}"
  prime_section "Dependências de: $pkg"
  if command -v apt &>/dev/null; then
    apt-cache depends "$pkg" 2>/dev/null | sed 's/^/  /'
  elif command -v dnf &>/dev/null; then
    dnf repoquery --requires --resolve "$pkg" 2>/dev/null | sed 's/^/  /'
  elif command -v pacman &>/dev/null; then
    pactree -d 1 "$pkg" 2>/dev/null | sed 's/^/  /' || pacman -Qi "$pkg" 2>/dev/null | grep "Depends On"
  else
    prime_err "Nenhum gerenciador de pacotes suportado."
    return 1
  fi
}

run_info() {
  case "${1:-}" in
    -h|--help|"") show_info_help ;;
    files)
      [[ -z "${2:-}" ]] && { prime_err "Informe o nome do pacote."; return 1; }
      show_package_files "$2"
      ;;
    deps|depends)
      [[ -z "${2:-}" ]] && { prime_err "Informe o nome do pacote."; return 1; }
      show_dependencies "$2"
      ;;
    *)
      show_package_info "$1"
      ;;
  esac
}
