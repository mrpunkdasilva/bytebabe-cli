#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

# stdin do seletor (fd 3) preservado; usado por _prime_fd3_alive
_prime_install_stdin=""

_prime_fd3_alive() {
  [[ -n "$_prime_install_stdin" ]] || return 1
  local flags
  flags=$(fcntl -F GETFL 3 2>/dev/null) || return 1
  (( (16#$flags & 3) != 1 ))
}

_prime_menu_open_stdin() {
  local _dup_status=0
  _prime_install_stdin=""

  if [[ -r /dev/tty ]]; then
    exec 3</dev/tty 2>/dev/null
    _dup_status=$?
    if [[ $_dup_status -eq 0 ]] && _prime_fd3_alive; then
      _prime_install_stdin="/dev/tty"
      return 0
    fi
    exec 3<&- 2>/dev/null || true
  fi

  if [[ -t 0 ]]; then
    exec 3<&0 2>/dev/null
    _dup_status=$?
    if [[ $_dup_status -eq 0 ]] && _prime_fd3_alive; then
      _prime_install_stdin="&0"
      return 0
    fi
    exec 3<&- 2>/dev/null || true
  fi

  if [[ -r /dev/tty && -w /dev/tty ]]; then
    exec 3<>/dev/tty 2>/dev/null
    _dup_status=$?
    if [[ $_dup_status -eq 0 ]] && _prime_fd3_alive; then
      _prime_install_stdin="/dev/tty(rw)"
      return 0
    fi
    exec 3<&- 2>/dev/null || true
  fi

  if [[ -r /proc/$$/fd/0 ]] && exec 3</proc/$$/fd/0 2>/dev/null && _prime_fd3_alive; then
    _prime_install_stdin="/proc/$$/fd/0"
    return 0
  fi
  exec 3<&- 2>/dev/null || true
  return 1
}

_prime_menu_close_stdin() {
  exec 3<&- 2>/dev/null || true
  _prime_install_stdin=""
}

show_install_help() {
  prime_header "CYBERWARE INSTALLATION" "⚡" "${CYBER_BLUE}"
  prime_usage "install" "<pacote...>"
  echo
  prime_section "OPÇÕES"
  echo -e "  ${CYBER_GREEN}-h, --help${RESET}   Mostra esta ajuda"
  prime_examples "install docker" "install vlc gimp" "in firefox"
  echo
  echo -e "${CYBER_GRAY}Tenta Flatpak (flathub) primeiro; fallback para apt/dnf/pacman.${RESET}"
}

ensure_flatpak() {
  if command -v flatpak &>/dev/null; then
    return 0
  fi
  prime_warn "Flatpak não encontrado. Instalando..."
  if command -v apt &>/dev/null; then
    sudo apt install -y flatpak && flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
  elif command -v dnf &>/dev/null; then
    sudo dnf install -y flatpak && flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
  elif command -v pacman &>/dev/null; then
    sudo pacman -S --noconfirm flatpak && flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
  else
    prime_err "Não foi possível instalar Flatpak automaticamente."
    return 1
  fi
  local rc=$?
  if [[ $rc -eq 0 ]]; then
    prime_ok "Flatpak instalado."
  else
    prime_err "Falha ao instalar Flatpak."
  fi
  return "$rc"
}

install_package() {
  local pkg="$1"
  prime_step "Instalando ${CYBER_CYAN}${pkg}${RESET}..."

  if command -v flatpak &>/dev/null; then
    if flatpak install -y flathub "$pkg" 2>/dev/null; then
      prime_ok "${pkg} instalado via Flatpak."
      return 0
    fi
  fi

  if command -v apt &>/dev/null; then
    sudo apt install -y "$pkg" && { prime_ok "${pkg} instalado via APT."; return 0; }
  elif command -v dnf &>/dev/null; then
    sudo dnf install -y "$pkg" && { prime_ok "${pkg} instalado via DNF."; return 0; }
  elif command -v pacman &>/dev/null; then
    sudo pacman -S --noconfirm "$pkg" && { prime_ok "${pkg} instalado via pacman."; return 0; }
  fi

  prime_err "Falha ao instalar ${pkg}."
  return 1
}

show_installed_packages() {
  prime_header "PACOTES INSTALADOS" "📦" "${CYBER_CYAN}"
  prime_divider
  prime_section "FLATPAK (apps)"
  if command -v flatpak &>/dev/null; then
    flatpak list --app --columns=name,application 2>/dev/null | head -15 | while read -r name appid; do
      [[ -z "$name" ]] && continue
      printf "  ${CYBER_GREEN}%-30s${RESET} ${CYBER_GRAY}%s${RESET}\n" "$name" "$appid"
    done
  else
    prime_warn "Flatpak não instalado."
  fi

  prime_section "PACOTES NATIVOS (top 10)"
  if command -v apt &>/dev/null; then
    dpkg --list 2>/dev/null | awk '/^ii/ {printf "  \033[38;5;118m%-32s\033[0m \033[38;5;244m%s\033[0m\n", $2, $3}' | head -10
  elif command -v dnf &>/dev/null; then
    dnf list installed 2>/dev/null | awk 'NR>1 {printf "  \033[38;5;118m%-32s\033[0m \033[38;5;244m%s\033[0m\n", $1, $2}' | head -10
  elif command -v pacman &>/dev/null; then
    pacman -Q 2>/dev/null | awk '{printf "  \033[38;5;118m%-32s\033[0m \033[38;5;244m%s\033[0m\n", $1, $2}' | head -10
  else
    prime_warn "Gerenciador nativo não detectado."
  fi
  prime_divider
}

show_installable_flatpak() {
  prime_header "CYBERWARE INSTALLATION" "⚡" "${CYBER_BLUE}"
  prime_step "Buscando apps disponíveis no Flathub (top 15)..."
  echo
  if command -v flatpak &>/dev/null; then
    flatpak remote-ls --app flathub --columns=name,application 2>/dev/null | sort | head -15 \
      | awk '{name=$1; $1=""; app=$0; gsub(/^ +/,"",app); printf "  \033[38;5;118m%-28s\033[0m \033[38;5;244m%s\033[0m\n", name, app}'
  else
    prime_warn "Flatpak não instalado; não é possível listar o Flathub."
  fi
  echo
}

choose_install_mode() {
  local options=("Buscar no Flathub (recomendado)" "Listar instalados" "Sair")
  local selected=0 key

  echo -e "${CYBER_CYAN}Use ↑↓/j/k para navegar, Enter para selecionar, q para sair.${RESET}" >&2
  while true; do
    local i=0
    for opt in "${options[@]}"; do
      if [[ $i -eq $selected ]]; then
        printf "\r\033[K  ${CYBER_GREEN}▸ %s${RESET}\n" "$opt" >&2
      else
        printf "\r\033[K  ${CYBER_GRAY}  %s${RESET}\n" "$opt" >&2
      fi
      ((i++))
    done

    if ! IFS= read -rsn1 key <&3; then
      printf '\033[%dA\r\033[J' "${#options[@]}" >&2
      printf 'list\n'
      return 0
    fi
    if [[ "$key" == $'\x1b' ]]; then
      local _r1 _r2
      IFS= read -rsn1 -t 0.2 _r1 <&3 || _r1=""
      IFS= read -rsn1 -t 0.2 _r2 <&3 || _r2=""
      key+="${_r1}${_r2}"
    fi

    case "$key" in
      $'\x1b[A'|k) ((selected = (selected - 1 + ${#options[@]}) % ${#options[@]})) ;;
      $'\x1b[B'|j) ((selected = (selected + 1) % ${#options[@]})) ;;
      '') printf '\033[%dA\r\033[J' "${#options[@]}" >&2
          case $selected in
            0) printf 'search\n' ;; 1) printf 'list\n' ;; 2) printf 'quit\n' ;;
          esac
          return 0 ;;
      q|Q) printf '\033[%dA\r\033[J' "${#options[@]}" >&2; printf 'quit\n'; return 0 ;;
    esac
    printf '\033[%dA' "${#options[@]}" >&2
  done
}

interactive_search_install() {
  local query selection

  while true; do
    printf '\n%b🔍 Buscar app (vazio = menu, q = sair):%b ' "$CYBER_CYAN" "$RESET" >&2
    if ! IFS= read -r query <&3; then
      prime_warn "Entrada encerrada. Voltando ao menu."
      return 0
    fi
    query="$(printf '%s' "$query" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
    [[ -z "$query" ]] && return 0
    [[ "$query" == "q" || "$query" == "Q" ]] && return 1

    prime_step "Buscando '${query}' no Flathub..."
    local results=() line
    while IFS= read -r line; do
      [[ -n "$line" ]] && results+=("$line")
    done < <(flatpak search --columns=application,name "$query" 2>/dev/null | awk -F'\t' 'NF>=2 && !seen[$1]++ {print $1 "\t" $2}' | head -15)

    if [[ ${#results[@]} -eq 0 ]]; then
      prime_warn "Nenhum resultado para '${query}'."
      continue
    fi

    local options=()
    local r app name
    for r in "${results[@]}"; do
      app="${r%%$'\t'*}"
      name="${r#*$'\t'}"
      options+=("$(printf '%-28s  %s' "$name" "$app")")
    done
    options+=("↩ Nova busca")

    local selected=0 key total=${#options[@]}
    echo -e "${CYBER_CYAN}Selecione um app para instalar:${RESET}" >&2
    while true; do
      local i=0
      for opt in "${options[@]}"; do
        if [[ $i -eq $selected ]]; then
          printf "\r\033[K  ${CYBER_GREEN}▸ %s${RESET}\n" "$opt" >&2
        else
          printf "\r\033[K  ${CYBER_GRAY}  %s${RESET}\n" "$opt" >&2
        fi
        ((i++))
      done

      if ! IFS= read -rsn1 key <&3; then
        selection=$total
        break
      fi
      if [[ "$key" == $'\x1b' ]]; then
        local _r1 _r2
        IFS= read -rsn1 -t 0.2 _r1 <&3 || _r1=""
        IFS= read -rsn1 -t 0.2 _r2 <&3 || _r2=""
        key+="${_r1}${_r2}"
      fi
      case "$key" in
        $'\x1b[A'|k) ((selected = (selected - 1 + total) % total)) ;;
        $'\x1b[B'|j) ((selected = (selected + 1) % total)) ;;
        '') printf '\033[%dA\r\033[J' "$total" >&2; selection=$((selected + 1)); break ;;
        q|Q) printf '\033[%dA\r\033[J' "$total" >&2; selection=$total; break ;;
      esac
      printf '\033[%dA' "$total" >&2
    done

    if [[ "$selection" -ge 1 && "$selection" -lt "$total" ]]; then
      local picked="${results[$((selection - 1))]}"
      local app_id="${picked%%$'\t'*}"
      prime_step "Instalando ${app_id}..."
      install_package "$app_id"
    fi
  done
}

interactive_install() {
  local mode
  if ! _prime_menu_open_stdin; then
    prime_warn "Seleção interativa indisponível neste terminal. Listando instalados."
    show_installed_packages
    return 0
  fi

  trap '_prime_menu_close_stdin' RETURN
  while true; do
    prime_header "CYBERWARE INSTALLATION" "⚡" "${CYBER_BLUE}"
    mode="$(choose_install_mode)"

    case "$mode" in
      search)
        show_installable_flatpak
        interactive_search_install || break
        ;;
      list)
        show_installed_packages
        printf '\n%bPressione Enter para voltar...%b' "$CYBER_CYAN" "$RESET" >&2
        local _pause
        IFS= read -r _pause <&3 || true
        ;;
      quit|"")
        prime_info "Instalação cancelada."
        break
        ;;
    esac
  done
}

run_install() {
  case "${1:-}" in
    -h|--help) show_install_help; return 0 ;;
  esac
  if [[ $# -eq 0 ]]; then
    interactive_install
    return $?
  fi

  prime_header "CYBERWARE INSTALLATION" "⚡" "${CYBER_BLUE}"
  ensure_flatpak || true
  local pkg rc=0
  for pkg in "$@"; do
    install_package "$pkg" || rc=$?
  done
  return "$rc"
}
