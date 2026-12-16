#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

SNAP_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/bytebabe/snapshots"

show_snapshot_help() {
  prime_header "PACKAGE SNAPSHOT" "📸" "${CYBER_CYAN}"
  prime_usage "snapshot" "<export|import|list|show> [arquivo]"
  echo
  prime_section "COMANDOS"
  echo -e "  ${CYBER_GREEN}export${RESET} [arquivo]   Exporta manifesto de pacotes instalados"
  echo -e "  ${CYBER_GREEN}import${RESET} <arquivo>   Instala pacotes a partir de um manifesto"
  echo -e "  ${CYBER_GREEN}list${RESET}               Lista snapshots salvos"
  echo -e "  ${CYBER_GREEN}show${RESET} <arquivo>     Mostra resumo de um manifesto"
  prime_examples "snapshot export" "snapshot export ~/meu-pc.snapshot" "snapshot import ~/meu-pc.snapshot"
  echo
  echo -e "${CYBER_GRAY}Manifesta APT (manual), DNF, pacman e Flatpak. Não inclui configs/segredos.${RESET}"
}

_snapshot_path() {
  local name="${1:-}"
  if [[ -z "$name" ]]; then
    mkdir -p "$SNAP_DIR"
    echo "${SNAP_DIR}/snapshot-$(hostname)-$(date +%Y%m%d-%H%M%S).txt"
  elif [[ "$name" == */* || "$name" == *.txt || "$name" == *.snapshot ]]; then
    echo "$name"
  else
    mkdir -p "$SNAP_DIR"
    echo "${SNAP_DIR}/${name}"
  fi
}

snapshot_export() {
  local out; out=$(_snapshot_path "${1:-}")
  mkdir -p "$(dirname "$out")"
  prime_header "PACKAGE SNAPSHOT" "📸" "${CYBER_CYAN}"
  prime_step "Gerando manifesto em: ${out}"

  {
    echo "# ByteBabe package snapshot"
    echo "# host: $(hostname)"
    echo "# date: $(date -Iseconds)"
    echo "# os: $(. /etc/os-release 2>/dev/null; echo "${PRETTY_NAME:-unknown}")"
    echo

    if command -v apt-mark &>/dev/null; then
      echo "[apt]"
      apt-mark showmanual 2>/dev/null | sort
      echo
    elif command -v dnf &>/dev/null; then
      echo "[dnf]"
      dnf repoquery --userinstalled --qf '%{name}' 2>/dev/null | sort
      echo
    elif command -v pacman &>/dev/null; then
      echo "[pacman]"
      pacman -Qqe 2>/dev/null | sort
      echo
    fi

    if command -v flatpak &>/dev/null; then
      echo "[flatpak]"
      flatpak list --app --columns=application 2>/dev/null | sort
      echo
    fi

    if command -v snap &>/dev/null; then
      echo "[snap]"
      snap list 2>/dev/null | awk 'NR>1 {print $1}' | sort
      echo
    fi
  } > "$out"

  local lines; lines=$(grep -cv '^#\|^\$\|^\[' "$out" 2>/dev/null || echo 0)
  prime_ok "Manifesto criado: ${out}"
  prime_label "Pacotes:" "$lines"
}

snapshot_import() {
  local file="${1:-}"
  if [[ -z "$file" || ! -f "$file" ]]; then
    prime_err "Informe um arquivo de manifesto válido."
    return 1
  fi
  prime_header "PACKAGE SNAPSHOT" "📸" "${CYBER_CYAN}"
  prime_warn "Isso vai instalar pacotes listados em: $file"
  prime_confirm "Continuar?" "N" || { prime_info "Cancelado."; return 0; }

  local section="" pkg
  while IFS= read -r line || [[ -n "$line" ]]; do
    line="${line%%#*}"; line="$(echo "$line" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
    [[ -z "$line" ]] && continue
    if [[ "$line" =~ ^\[(.+)\]$ ]]; then section="${BASH_REMATCH[1]}"; prime_section "Seção: $section"; continue; fi
    pkg="$line"
    case "$section" in
      apt) command -v apt &>/dev/null && sudo apt install -y "$pkg" || prime_warn "Pulando $pkg (apt indisponível)" ;;
      dnf) command -v dnf &>/dev/null && sudo dnf install -y "$pkg" || prime_warn "Pulando $pkg" ;;
      pacman) command -v pacman &>/dev/null && sudo pacman -S --needed --noconfirm "$pkg" || prime_warn "Pulando $pkg" ;;
      flatpak) command -v flatpak &>/dev/null && flatpak install -y flathub "$pkg" || prime_warn "Pulando $pkg" ;;
      snap) command -v snap &>/dev/null && sudo snap install "$pkg" || prime_warn "Pulando $pkg" ;;
      *) prime_warn "Seção desconhecida para '$pkg'" ;;
    esac
  done < "$file"
  prime_ok "Importação concluída."
}

snapshot_list() {
  prime_header "PACKAGE SNAPSHOT" "📸" "${CYBER_CYAN}"
  prime_section "Snapshots em ${SNAP_DIR}"
  mkdir -p "$SNAP_DIR"
  local found=0 f
  while IFS= read -r -d '' f; do
    found=1
    printf "  ${CYBER_GREEN}%-40s${RESET} ${CYBER_GRAY}%s${RESET}\n" "$(basename "$f")" "$(date -r "$f" '+%Y-%m-%d %H:%M' 2>/dev/null)"
  done < <(find "$SNAP_DIR" -maxdepth 1 -type f \( -name '*.txt' -o -name '*.snapshot' \) -print0 2>/dev/null | sort -z)
  (( found == 0 )) && prime_warn "Nenhum snapshot salvo."
}

snapshot_show() {
  local file="${1:-}"
  [[ -z "$file" ]] && { prime_err "Informe o arquivo."; return 1; }
  [[ -f "$file" ]] || file="${SNAP_DIR}/${file}"
  [[ -f "$file" ]] || { prime_err "Arquivo não encontrado."; return 1; }
  prime_header "PACKAGE SNAPSHOT" "📸" "${CYBER_CYAN}"
  prime_section "Resumo: $(basename "$file")"
  grep '^#' "$file" | sed 's/^# /  /'
  echo
  local sect
  for sect in apt dnf pacman flatpak snap; do
    local n
    n=$(awk -v s="[$sect]" '$0==s{on=1;next} /^\[/{on=0} on && NF{c++} END{print c+0}' "$file")
    (( n > 0 )) && printf "  ${CYBER_CYAN}%-10s${RESET} %s pacote(s)\n" "$sect" "$n"
  done
}

run_snapshot() {
  case "${1:-}" in
    -h|--help|"") show_snapshot_help ;;
    export) shift; snapshot_export "${1:-}" ;;
    import) shift; snapshot_import "${1:-}" ;;
    list)   snapshot_list ;;
    show)   shift; snapshot_show "${1:-}" ;;
    *) prime_err "Subcomando desconhecido: $1"; show_snapshot_help; return 1 ;;
  esac
}
