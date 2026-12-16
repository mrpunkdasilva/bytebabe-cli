#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_search_help() {
  prime_header "PACKAGE SEARCH" "🔎" "${CYBER_CYAN}"
  prime_usage "search" "<termo> [--flatpak|--native|--all]"
  echo
  prime_section "OPÇÕES"
  echo -e "  ${CYBER_GREEN}--native${RESET}    Busca só no gerenciador nativo (apt/dnf/pacman)"
  echo -e "  ${CYBER_GREEN}--flatpak${RESET}   Busca só no Flathub"
  echo -e "  ${CYBER_GREEN}--all${RESET}       Busca em todas as fontes (padrão)"
  echo -e "  ${CYBER_GREEN}-h, --help${RESET}  Mostra esta ajuda"
  prime_examples "search docker" "search --native nginx" "search --flatpak spotify"
}

_search_native() {
  local q="$1"
  prime_section "Nativo ($(detect_pkg_manager 2>/dev/null || echo sistema))"
  if command -v apt-cache &>/dev/null; then
    apt-cache search --names-only "$q" 2>/dev/null | head -n 20 \
      | awk -v q="$q" -v G="$CYBER_GREEN" -v C="$CYBER_CYAN" -v R="$RESET" -v D="$CYBER_GRAY" '{
          name=$1; $1=""; desc=$0; gsub(/^ +/,"",desc);
          gsub(q, C q R, name);
          printf "  %s%-28s%s %s%s%s\n", G, name, R, D, desc, R
        }'
  elif command -v dnf &>/dev/null; then
    dnf search -q "$q" 2>/dev/null | awk -F' : ' 'NF>=2 {printf "  \033[38;5;118m%-28s\033[0m \033[38;5;244m%s\033[0m\n",$1,$2}' | head -n 20
  elif command -v pacman &>/dev/null; then
    pacman -Ss "$q" 2>/dev/null | awk 'NR%2{pkg=$0; next}{printf "  \033[38;5;118m%-40s\033[0m\033[38;5;244m%s\033[0m\n", pkg, $0}' | head -n 20
  else
    prime_warn "Gerenciador nativo não suportado."
    return 1
  fi
}

_search_flatpak() {
  local q="$1"
  prime_section "Flatpak (Flathub)"
  if ! command -v flatpak &>/dev/null; then
    prime_warn "Flatpak não instalado."
    return 0
  fi
  flatpak search --columns=application,name,description "$q" 2>/dev/null | head -n 15 \
    | awk -F'\t' -v G="$CYBER_GREEN" -v D="$CYBER_GRAY" -v R="$RESET" 'NF>=2{
        app=$1; name=$2; desc=$3;
        printf "  %s%-36s%s %s%s%s\n", G, name, R, D, desc, R;
        printf "    %s%s%s\n", D, app, R
      }'
}

run_search() {
  local query="" mode="all"
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -h|--help) show_search_help; return 0 ;;
      --native) mode="native"; shift ;;
      --flatpak) mode="flatpak"; shift ;;
      --all) mode="all"; shift ;;
      -*) prime_err "Opção desconhecida: $1"; return 1 ;;
      *) query="${query:+$query }$1"; shift ;;
    esac
  done

  if [[ -z "$query" ]]; then
    prime_err "Informe um termo de busca."
    show_search_help
    return 1
  fi

  prime_header "PACKAGE SEARCH" "🔎" "${CYBER_CYAN}"
  prime_info "Buscando por: ${CYBER_GREEN}${query}${RESET}"
  echo

  local found=0
  if [[ "$mode" == "all" || "$mode" == "native" ]]; then
    _search_native "$query" && found=1 || true
  fi
  if [[ "$mode" == "all" || "$mode" == "flatpak" ]]; then
    _search_flatpak "$query" && found=1 || true
  fi

  echo
  prime_info "Dica: instale com ${CYBER_CYAN}prime install <pacote>${RESET}"
}
