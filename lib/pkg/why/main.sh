#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_why_help() {
  prime_header "WHY INSTALLED" "❓" "${CYBER_PURPLE}"
  prime_usage "why" "<pacote>"
  echo
  echo -e "${CYBER_GRAY}Mostra por que um pacote está instalado (dependências reversas, manual/auto).${RESET}"
  prime_examples "why libssl3" "why docker-ce"
}

run_why() {
  local pkg="${1:-}"
  case "$pkg" in -h|--help|"") show_why_help; [[ -z "$pkg" ]] && return 0; return 0 ;; esac

  prime_header "WHY INSTALLED" "❓" "${CYBER_PURPLE}"
  prime_info "Pacote: ${CYBER_GREEN}${pkg}${RESET}"
  echo

  if command -v apt-cache &>/dev/null; then
    prime_section "Status"
    local status
    status=$(dpkg-query -W -f='${Status}\n' "$pkg" 2>/dev/null || echo "não instalado")
    prime_label "dpkg:" "$status"
    local auto
    auto=$(apt-mark showmanual 2>/dev/null | grep -x "$pkg" && echo "manual" || true)
    [[ -z "$auto" ]] && auto=$(apt-mark showauto 2>/dev/null | grep -x "$pkg" && echo "auto (dependência)" || echo "desconhecido")
    prime_label "Marcação:" "$auto"

    prime_section "Dependentes reversos (rdepends --installed)"
    apt-cache rdepends --installed --no-suggests --no-conflicts --no-breaks --no-replaces --no-enhances "$pkg" 2>/dev/null \
      | awk 'NR>2 && !/Reverse Depends:/ {gsub(/^[ |]*/,""); if($0!="") print "  "$0}' | head -n 25

    prime_section "Quem requer (apt rdepends direto)"
    apt-cache rdepends --installed "$pkg" 2>/dev/null | awk 'NR==1{next} /^[^ ]/{print "  • "$0}' | head -n 15

  elif command -v pacman &>/dev/null; then
    prime_section "Info"
    pacman -Qi "$pkg" 2>/dev/null | grep -E "Install Reason|Required By|Optional For" | sed 's/^/  /' || prime_warn "Pacote não encontrado."
  elif command -v rpm &>/dev/null; then
    prime_section "Quem requer"
    rpm -q --whatrequires "$pkg" 2>/dev/null | head -n 20 | sed 's/^/  • /' || prime_warn "Nada requer este pacote."
  else
    prime_err "Gerenciador não suportado."
    return 1
  fi

  echo
  prime_info "Remoção segura: ${CYBER_CYAN}prime remove $pkg${RESET} (ou --purge)."
}
