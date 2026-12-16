#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_backup_help() {
  prime_header "DATA ARCHIVAL" "💾" "${CYBER_PURPLE}"
  prime_usage "backup" "<create|restore|list> [args]"
  echo
  prime_section "COMANDOS"
  echo -e "  ${CYBER_GREEN}create${RESET}  <origem> <destino>   Cria arquivo .tar.gz"
  echo -e "  ${CYBER_GREEN}restore${RESET} <arquivo> <destino> Restaura um backup"
  echo -e "  ${CYBER_GREEN}list${RESET}    [dir]               Lista backups no diretório"
  prime_examples "backup create /home/user /mnt/backup" "backup restore backup_20250101.tar.gz /home/user" "backup list /mnt/backup"
}

create_backup() {
  local source="$1" destination="$2"
  local backup_name="backup_$(date +%Y%m%d_%H%M%S).tar.gz"

  prime_header "DATA ARCHIVAL" "💾" "${CYBER_PURPLE}"
  if [[ ! -e "$source" ]]; then
    prime_err "Origem não encontrada: $source"
    return 1
  fi
  if [[ ! -d "$destination" ]]; then
    prime_err "Diretório de destino não encontrado: $destination"
    return 1
  fi

  prime_step "Arquivando '${source}' → '${destination}/${backup_name}'..."
  if tar -czf "${destination}/${backup_name}" -C "$(dirname "$source")" "$(basename "$source")"; then
    local size
    size=$(du -h "${destination}/${backup_name}" | cut -f1)
    prime_ok "Backup criado: ${destination}/${backup_name} (${size})"
  else
    prime_err "Falha ao criar backup (verifique permissões/espaço)."
    return 1
  fi
}

restore_backup() {
  local backup_file="$1" target="$2"

  prime_header "DATA RECOVERY" "♻️" "${CYBER_PURPLE}"
  if [[ ! -f "$backup_file" ]]; then
    prime_err "Arquivo de backup não encontrado: $backup_file"
    return 1
  fi
  if [[ ! -d "$target" ]]; then
    prime_err "Diretório de destino não encontrado: $target"
    return 1
  fi

  prime_warn "Isso vai extrair o conteúdo em: ${target}"
  prime_confirm "Confirmar restauração?" "N" || { prime_info "Operação cancelada."; return 0; }

  prime_step "Restaurando '${backup_file}'..."
  if tar -xzf "$backup_file" -C "$target"; then
    prime_ok "Restauração concluída em: ${target}"
  else
    prime_err "Falha ao restaurar (arquivo inválido ou sem permissão/espaço)."
    return 1
  fi
}

list_backups() {
  local dir="${1:-.}"
  prime_header "DATA ARCHIVAL" "💾" "${CYBER_PURPLE}"
  prime_section "Backups em $(realpath "$dir" 2>/dev/null || echo "$dir")"

  local found=0
  while IFS= read -r -d '' f; do
    found=1
    local name size mtime
    name=$(basename "$f")
    size=$(du -h "$f" 2>/dev/null | cut -f1)
    mtime=$(date -r "$f" '+%Y-%m-%d %H:%M' 2>/dev/null)
    printf "  ${CYBER_GREEN}%-38s${RESET} ${CYBER_CYAN}%8s${RESET}  ${CYBER_GRAY}%s${RESET}\n" "$name" "$size" "$mtime"
  done < <(find "$dir" -maxdepth 2 -name "backup_*.tar.gz" -print0 2>/dev/null | sort -z)

  if [[ $found -eq 0 ]]; then
    prime_warn "Nenhum backup_*.tar.gz encontrado em ${dir}."
  fi
}

run_backup() {
  case "${1:-}" in
    create)
      if [[ $# -lt 3 ]]; then prime_err "Uso: prime backup create <origem> <destino>"; return 1; fi
      create_backup "$2" "$3"
      ;;
    restore)
      if [[ $# -lt 3 ]]; then prime_err "Uso: prime backup restore <arquivo> <destino>"; return 1; fi
      restore_backup "$2" "$3"
      ;;
    list)
      list_backups "${2:-.}"
      ;;
    -h|--help|"")
      show_backup_help
      ;;
    *)
      prime_err "Subcomando desconhecido: $1"
      show_backup_help
      return 1
      ;;
  esac
}
