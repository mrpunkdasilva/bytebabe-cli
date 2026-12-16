#!/bin/bash
# Helpers visuais/UX compartilhados dos módulos prime (source-safe).

[[ -n "${_BYTEBABE_PRIME_COMMON_LOADED:-}" ]] && return 0
_BYTEBABE_PRIME_COMMON_LOADED=1

# Cores/effects canônicos (idempotentes)
if [[ -z "${CYBER_RED:-}" || -z "${RESET:-}" ]]; then
  # shellcheck source=/dev/null
  source "${BASE_DIR}/lib/core/colors.sh"
fi
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/core/ui.sh"
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/core/feedback.sh"
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/core/pkg.sh"

prime_header() {
  local title="$1" icon="${2:-⚡}" color="${3:-$CYBER_BLUE}"
  clear 2>/dev/null || true
  show_header_custom "$title" "$icon" "$color"
}

prime_divider() {
  echo -e "${CYBER_PURPLE}${BOLD}▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓${RESET}"
}

prime_section() {
  echo -e "\n${CYBER_YELLOW}${BOLD}▸ $1${RESET}"
}

prime_info()    { echo -e "${CYBER_BLUE}ℹ ${1}${RESET}"; }
prime_ok()      { echo -e "${CYBER_GREEN}✔ ${1}${RESET}"; }
prime_warn()    { echo -e "${CYBER_YELLOW}⚠ ${1}${RESET}"; }
prime_err()     { echo -e "${CYBER_RED}✖ ${1}${RESET}" >&2; }
prime_step()    { echo -e "${CYBER_CYAN}» ${1}${RESET}"; }
prime_label()   { printf "  ${CYBER_BLUE}%-14s${RESET} %s\n" "$1" "$2"; }

prime_confirm() {
  local prompt="${1:-Confirmar?}" default="${2:-N}" reply hint
  if [[ "$default" == "Y" ]]; then hint="[S/n]"; else hint="[s/N]"; fi
  read -r -p "$(echo -e "${CYBER_YELLOW}${prompt} ${hint}: ${RESET}")" reply
  reply="${reply:-$default}"
  [[ "$reply" =~ ^[sSyY]$ ]]
}

prime_prompt() {
  local __var="$1" prompt="$2" default="${3:-}" reply
  if [[ -n "$default" ]]; then
    read -r -p "$(echo -e "${CYBER_CYAN}${prompt} ${CYBER_GRAY}(${default})${RESET}${CYBER_CYAN}: ${RESET}")" reply
    reply="${reply:-$default}"
  else
    read -r -p "$(echo -e "${CYBER_CYAN}${prompt}: ${RESET}")" reply
  fi
  printf -v "$__var" '%s' "$reply"
}

prime_choose() {
  # prime_choose __var "Prompt" opt1 opt2 ...
  local __var="$1" prompt="$2"; shift 2
  local PS3
  echo -e "${CYBER_YELLOW}${prompt}${RESET}"
  PS3="$(echo -e "${CYBER_PINK}»» ${RESET}")"
  select opt in "$@"; do
    if [[ -n "${opt:-}" ]]; then
      printf -v "$__var" '%s' "$opt"
      return 0
    fi
    prime_warn "Opção inválida. Tente de novo."
  done
  return 1
}

prime_usage() {
  local cmd="$1" desc="$2"
  echo -e "${CYBER_BLUE}USO:${RESET}"
  echo -e "  prime ${CYBER_GREEN}${cmd}${RESET} ${desc}"
}

prime_examples() {
  echo -e "\n${CYBER_BLUE}EXEMPLOS:${RESET}"
  local ex
  for ex in "$@"; do
    echo -e "  ${CYBER_CYAN}prime ${ex}${RESET}"
  done
}
