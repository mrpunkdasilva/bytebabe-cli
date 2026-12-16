#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

# Configurações
QUARANTINE_DIR="/var/lib/bytebabe/quarantine"
QUARANTINE_LOG="/var/log/bytebabe/quarantine.log"

show_quarantine_help() {
  prime_header "MALWARE QUARANTINE" "☣️" "${CYBER_RED}"
  prime_usage "quarantine" "<comando> [opções]"
  echo
  prime_section "COMANDOS"
  echo -e "  ${CYBER_GREEN}list${RESET}                 Lista itens em quarentena"
  echo -e "  ${CYBER_GREEN}isolate${RESET} <arquivo>     Isola arquivo suspeito (move + hash)"
  echo -e "  ${CYBER_GREEN}restore${RESET} <hash>        Restaura arquivo da quarentena"
  echo -e "  ${CYBER_GREEN}remove${RESET} <hash>         Remove ameaça permanentemente"
  echo -e "  ${CYBER_GREEN}analyze${RESET} <hash> [--deep] Analisa item em quarentena"
  echo
  prime_section "OPÇÕES"
  echo -e "  ${CYBER_YELLOW}--force${RESET}   Força isolamento mesmo se já existir"
  echo -e "  ${CYBER_YELLOW}--deep${RESET}    Análise profunda (clamscan/strings)"
  prime_examples "quarantine list" "quarantine isolate /tmp/suspeito.bin" "quarantine analyze <hash> --deep"
}

setup_quarantine_env() {
  sudo mkdir -p "$QUARANTINE_DIR"
  sudo chmod 700 "$QUARANTINE_DIR"
  sudo touch "$QUARANTINE_LOG"
  sudo chmod 600 "$QUARANTINE_LOG"
}

log_quarantine() {
  local action="$1" item="$2" timestamp
  timestamp=$(date '+%Y-%m-%d %H:%M:%S')
  echo "[$timestamp] $action: $item" | sudo tee -a "$QUARANTINE_LOG" > /dev/null
}

list_quarantine() {
  prime_header "MALWARE QUARANTINE" "☣️" "${CYBER_RED}"
  prime_section "Itens em quarentena"
  if [[ -d "$QUARANTINE_DIR" ]] && [[ -n "$(ls -A "$QUARANTINE_DIR" 2>/dev/null)" ]]; then
    local item name date risk
    for item in "$QUARANTINE_DIR"/*; do
      [[ "$item" == *.meta ]] && continue
      name=$(basename "$item")
      date=$(stat -c %y "$item" 2>/dev/null | cut -d'.' -f1)
      risk=$(grep "RISK:" "$item.meta" 2>/dev/null | cut -d':' -f2 || echo "desconhecido")
      printf "  ${CYBER_YELLOW}%-18s${RESET} %s\n" "Hash:" "$name"
      printf "  ${CYBER_BLUE}%-18s${RESET} %s\n" "Data:" "$date"
      printf "  ${CYBER_BLUE}%-18s${RESET} %s\n" "Risco:" "$risk"
      echo
    done
  else
    prime_ok "Nenhum item em quarentena."
  fi
}

isolate_file() {
  local file="$1" force="$2"
  if [[ ! -f "$file" ]]; then
    prime_err "Arquivo não encontrado: $file"
    return 1
  fi
  local hash quarantine_file
  hash=$(sha256sum "$file" | cut -d' ' -f1)
  quarantine_file="$QUARANTINE_DIR/$hash"

  if [[ -f "$quarantine_file" && "$force" != "--force" ]]; then
    prime_warn "Arquivo já está em quarentena (hash $hash). Use --force para sobrescrever."
    return 1
  fi

  prime_warn "O arquivo será movido para quarentena: $file"
  prime_confirm "Confirmar isolamento?" "Y" || { prime_info "Cancelado."; return 0; }

  if sudo mv "$file" "$quarantine_file"; then
    {
      echo "ORIGINAL_PATH:$file"
      echo "RISK:Medium"
      echo "TIMESTAMP:$(date '+%Y-%m-%d %H:%M:%S')"
    } | sudo tee "$quarantine_file.meta" > /dev/null
    log_quarantine "ISOLATED" "$file ($hash)"
    prime_ok "Arquivo isolado. Hash: $hash"
  else
    prime_err "Falha ao isolar arquivo."
    return 1
  fi
}

restore_file() {
  local hash="$1"
  local quarantine_file="$QUARANTINE_DIR/$hash"
  if [[ ! -f "$quarantine_file" ]]; then
    prime_err "Item não encontrado na quarentena: $hash"
    return 1
  fi
  local original_path
  original_path=$(grep "ORIGINAL_PATH:" "$quarantine_file.meta" 2>/dev/null | cut -d':' -f2-)
  if [[ -z "$original_path" ]]; then
    prime_err "Metadados sem caminho original. Restauração abortada."
    return 1
  fi
  prime_confirm "Restaurar para '${original_path}'?" "N" || { prime_info "Cancelado."; return 0; }
  if sudo mv "$quarantine_file" "$original_path"; then
    sudo rm -f "$quarantine_file.meta"
    log_quarantine "RESTORED" "$original_path ($hash)"
    prime_ok "Arquivo restaurado: $original_path"
  else
    prime_err "Falha ao restaurar arquivo."
    return 1
  fi
}

remove_threat() {
  local hash="$1"
  local quarantine_file="$QUARANTINE_DIR/$hash"
  if [[ ! -f "$quarantine_file" ]]; then
    prime_err "Item não encontrado na quarentena: $hash"
    return 1
  fi
  prime_warn "Remoção permanente (irreversível): $hash"
  prime_confirm "Confirmar remoção?" "N" || { prime_info "Cancelado."; return 0; }
  if sudo rm -f "$quarantine_file" "$quarantine_file.meta"; then
    log_quarantine "REMOVED" "$hash"
    prime_ok "Ameaça removida permanentemente."
  else
    prime_err "Falha ao remover ameaça."
    return 1
  fi
}

analyze_item() {
  local hash="$1" deep="$2"
  local quarantine_file="$QUARANTINE_DIR/$hash"
  if [[ ! -f "$quarantine_file" ]]; then
    prime_err "Item não encontrado na quarentena: $hash"
    return 1
  fi
  prime_header "THREAT ANALYSIS" "🔬" "${CYBER_RED}"
  prime_section "Análise básica"
  _prime_label() { printf "  ${CYBER_BLUE}%-12s${RESET} %s\n" "$1" "$2"; }
  _prime_label "Hash:" "$(sha256sum "$quarantine_file" | cut -d' ' -f1)"
  _prime_label "Tipo:" "$(file -b "$quarantine_file" 2>/dev/null)"
  _prime_label "Tamanho:" "$(du -h "$quarantine_file" | cut -f1)"
  _prime_label "Origem:" "$(grep "ORIGINAL_PATH:" "$quarantine_file.meta" 2>/dev/null | cut -d':' -f2- || echo '?')"

  if [[ "$deep" == "--deep" ]]; then
    prime_section "Análise profunda"
    if command -v clamscan &>/dev/null; then
      sudo clamscan --no-summary "$quarantine_file" 2>/dev/null || true
    else
      prime_warn "ClamAV não instalado (prime install clamav)."
    fi
    prime_section "Strings suspeitas"
    strings "$quarantine_file" 2>/dev/null | grep -iE "malware|virus|hack|exploit|/bin/sh|wget|curl" | head -n 20 || prime_info "Nenhuma string suspeita óbvia."
  fi
  log_quarantine "ANALYZED" "$hash"
  prime_ok "Análise concluída."
}

run_quarantine() {
  if [[ $# -eq 0 || "$1" == "--help" || "$1" == "-h" ]]; then
    show_quarantine_help
    return 0
  fi

  setup_quarantine_env
  local command="$1"; shift
  case "$command" in
    list)    list_quarantine ;;
    isolate)
      [[ -z "${1:-}" ]] && { prime_err "Informe o arquivo para isolar."; return 1; }
      isolate_file "$1" "${2:-}"
      ;;
    restore)
      [[ -z "${1:-}" ]] && { prime_err "Informe o hash do item."; return 1; }
      restore_file "$1"
      ;;
    remove)
      [[ -z "${1:-}" ]] && { prime_err "Informe o hash do item."; return 1; }
      remove_threat "$1"
      ;;
    analyze)
      [[ -z "${1:-}" ]] && { prime_err "Informe o hash do item."; return 1; }
      analyze_item "$1" "${2:-}"
      ;;
    *)
      prime_err "Comando de quarentena inválido: $command"
      show_quarantine_help
      return 1
      ;;
  esac
}
