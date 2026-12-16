#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_grep_help() {
  prime_header "TEXT SEEK" "🔎" "${CYBER_PINK}"
  prime_usage "seek" "<padrão> [caminho] [opções]"
  echo
  prime_section "OPÇÕES"
  echo -e "  ${CYBER_GREEN}-i, --ignore-case${RESET}   Ignora maiúsculas/minúsculas"
  echo -e "  ${CYBER_GREEN}-g, --glob <glob>${RESET}   Filtra arquivos (ex: '*.sh', '*.js')"
  echo -e "  ${CYBER_GREEN}--hidden${RESET}            Inclui arquivos ocultos"
  echo -e "  ${CYBER_GREEN}--no-color${RESET}          Desliga destaque"
  echo -e "  ${CYBER_GREEN}-m, --max <n>${RESET}       Máximo de resultados por arquivo (padrão: 50)"
  echo -e "  ${CYBER_GREEN}-h, --help${RESET}          Mostra esta ajuda"
  prime_examples "seek TODO ." "seek -i 'erro' src" "seek 'function main' lib --glob '*.sh'"
  echo
  echo -e "${CYBER_GRAY}Usa ripgrep (rg) quando disponível; fallback para grep.${RESET}"
}

run_grep() {
  local pattern="" path="." ignore_case=false hidden=false no_color=false
  local glob="" max_count=50
  local -a pos=()

  while [[ $# -gt 0 ]]; do
    case "$1" in
      -h|--help) show_grep_help; return 0 ;;
      -i|--ignore-case) ignore_case=true; shift ;;
      --hidden) hidden=true; shift ;;
      --no-color) no_color=true; shift ;;
      -g|--glob) glob="${2:-}"; shift 2 ;;
      -m|--max) max_count="${2:-50}"; shift 2 ;;
      --) shift; while [[ $# -gt 0 ]]; do pos+=("$1"); shift; done ;;
      -*) prime_err "Opção desconhecida: $1"; show_grep_help; return 1 ;;
      *) pos+=("$1"); shift ;;
    esac
  done

  pattern="${pos[0]:-}"
  [[ -n "${pos[1]:-}" ]] && path="${pos[1]}"

  if [[ -z "$pattern" ]]; then
    prime_err "Informe um padrão de busca."
    show_grep_help
    return 1
  fi

  prime_header "TEXT SEEK" "🔎" "${CYBER_PINK}"
  prime_info "Padrão: ${CYBER_CYAN}${pattern}${RESET}"
  prime_label "Caminho:" "$path"
  [[ -n "$glob" ]] && prime_label "Glob:" "$glob"
  echo

  local matches=0 files=0

  if command -v rg &>/dev/null; then
    local -a cmd=(rg --line-number --no-heading --with-filename --color)
    $ignore_case && cmd+=(--ignore-case)
    $hidden && cmd+=(--hidden)
    [[ -n "$glob" ]] && cmd+=(--glob "$glob")
    $no_color && cmd=(rg --line-number --no-heading --with-filename --color=never $($ignore_case && echo --ignore-case) $($hidden && echo --hidden))
    # rebuild cleanly for no_color case
    if $no_color; then
      cmd=(rg --line-number --no-heading --with-filename --color=never)
      $ignore_case && cmd+=(--ignore-case)
      $hidden && cmd+=(--hidden)
      [[ -n "$glob" ]] && cmd+=(--glob "$glob")
    fi
    cmd+=(--max-count "$max_count" -- "$pattern" "$path")

    local current_file=""
    while IFS= read -r line; do
      [[ -z "$line" ]] && continue
      # rg format: file:line:content
      local file lineno content
      file="${line%%:*}"; local rest="${line#*:}"; lineno="${rest%%:*}"; content="${rest#*:}"
      if [[ "$file" != "$current_file" ]]; then
        [[ -n "$current_file" ]] && echo
        echo -e "  ${CYBER_YELLOW}📄 ${file}${RESET}"
        current_file="$file"
        ((files++))
      fi
      printf "    ${CYBER_BLUE}%5s${RESET} ${CYBER_GRAY}│${RESET} %s\n" "$lineno" "$content"
      ((matches++))
    done < <("${cmd[@]}" 2>/dev/null)
  else
    local -a cmd=(grep -RInH --exclude-dir=.git --exclude-dir=node_modules --exclude-dir=dist --exclude-dir=build)
    $ignore_case && cmd+=( -i )
    [[ -n "$glob" ]] && cmd+=( --include="$glob" )

    local current_file=""
    while IFS= read -r line; do
      [[ -z "$line" ]] && continue
      local file lineno content
      file="${line%%:*}"; local rest="${line#*:}"; lineno="${rest%%:*}"; content="${rest#*:}"
      # handle case where grep omitted filename (single file without -H on some systems)
      if [[ "$file" =~ ^[0-9]+$ && -f "$path" ]]; then
        content="$lineno"; lineno="$file"; file="$path"
      fi
      if [[ "$file" != "$current_file" ]]; then
        [[ -n "$current_file" ]] && echo
        echo -e "  ${CYBER_YELLOW}📄 ${file}${RESET}"
        current_file="$file"
        ((files++))
      fi
      local out="$content"
      if ! $no_color; then
        if $ignore_case; then
          out=$(printf '%s\n' "$content" | GREP_COLORS="ms=01;38;5;213:mc=01;38;5;213:sl=:cx=:fn=:ln=:bn=:se=" grep --color=always -iE "$pattern|$" 2>/dev/null || printf '%s' "$content")
        else
          out=$(printf '%s\n' "$content" | GREP_COLORS="ms=01;38;5;213:mc=01;38;5;213:sl=:cx=:fn=:ln=:bn=:se=" grep --color=always -E "$pattern|$" 2>/dev/null || printf '%s' "$content")
        fi
      fi
      printf "    ${CYBER_BLUE}%5s${RESET} ${CYBER_GRAY}│${RESET} %b\n" "$lineno" "$out"
      ((matches++))
      (( matches >= max_count * 20 )) && break
    done < <("${cmd[@]}" -e "$pattern" "$path" 2>/dev/null)
  fi

  echo
  prime_divider
  if (( matches == 0 )); then
    prime_warn "Nenhum resultado para '${pattern}'."
    return 1
  else
    prime_ok "${matches} match(es) em ${files} arquivo(s)."
  fi
}
