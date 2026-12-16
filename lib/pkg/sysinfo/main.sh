#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

_sysinfo_row() { printf "  ${CYBER_BLUE}%-14s${RESET} %s\n" "$1" "$2"; }
_sysinfo_bar() {
  local label="$1" pct="${2:-0}" width=20 filled i bar=""
  [[ "$pct" =~ ^[0-9]+$ ]] || pct=0
  (( pct > 100 )) && pct=100
  filled=$(( pct * width / 100 ))
  for (( i=0; i<width; i++ )); do if (( i < filled )); then bar+="█"; else bar+="░"; fi; done
  printf "  ${CYBER_BLUE}%-14s${RESET} ${CYBER_PURPLE}[${CYBER_GREEN}%s${CYBER_PURPLE}]${RESET} %3s%%\n" "$label" "$bar" "$pct"
}

show_sysinfo_help() {
  prime_header "SYSTEM INFO" "🖥️" "${CYBER_CYAN}"
  prime_usage "sysinfo" ""
  echo
  echo -e "${CYBER_GRAY}Mostra SO, hardware, disco, ambiente e rede.${RESET}"
  prime_examples "sysinfo" "sys"
}

run_sysinfo() {
  case "${1:-}" in -h|--help) show_sysinfo_help; return 0 ;; esac

  prime_header "SYSTEM INFO" "🖥️" "${CYBER_CYAN}"

  local os_name kernel arch host uptime_text
  os_name=$(. /etc/os-release 2>/dev/null; echo "${PRETTY_NAME:-desconhecido}")
  kernel=$(uname -r)
  arch=$(uname -m)
  host=$(hostname 2>/dev/null || uname -n)
  uptime_text=$(uptime -p 2>/dev/null || uptime)

  prime_section "🖥️  Sistema"
  _sysinfo_row "Host:" "$host"
  _sysinfo_row "SO:" "$os_name"
  _sysinfo_row "Kernel:" "$kernel"
  _sysinfo_row "Arquitetura:" "$arch"
  _sysinfo_row "Uptime:" "$uptime_text"

  local cpu_model cores ram_total ram_mb ram_used_mb ram_pct
  cpu_model=$(awk -F': ' '/model name/ {print $2; exit}' /proc/cpuinfo 2>/dev/null)
  cores=$(nproc 2>/dev/null || echo "?")
  ram_total=$(free -h 2>/dev/null | awk '/Mem:/ {print $2}')
  read -r ram_mb ram_used_mb <<< "$(free -m 2>/dev/null | awk '/Mem:/ {print $2, $3}')"
  ram_pct=$(( ${ram_mb:-0} > 0 ? ram_used_mb * 100 / ram_mb : 0 ))

  prime_section "🧠 Hardware"
  _sysinfo_row "CPU:" "${cpu_model:-desconhecida}"
  _sysinfo_row "Núcleos:" "$cores"
  _sysinfo_row "RAM total:" "${ram_total:-?}"
  _sysinfo_bar "RAM uso:" "$ram_pct"
  if command -v lspci &>/dev/null; then
    local gpu
    gpu=$(lspci 2>/dev/null | grep -iE 'vga|3d|display' | sed 's/^[^:]*: //' | head -n1)
    _sysinfo_row "GPU:" "${gpu:-não detectada}"
  fi

  local root_line root_pct
  root_line=$(df -h / 2>/dev/null | awk 'NR==2 {print $2" total, "$3" usados, "$4" livres ("$5")"}')
  root_pct=$(df / --output=pcent 2>/dev/null | tail -n1 | tr -dc '0-9')
  prime_section "💽 Armazenamento"
  _sysinfo_row "Raiz (/):" "${root_line:-desconhecido}"
  _sysinfo_bar "Disco uso:" "${root_pct:-0}"

  prime_section "👤 Ambiente"
  _sysinfo_row "Usuário:" "$(whoami 2>/dev/null)"
  _sysinfo_row "Shell:" "$(basename "${SHELL:-?}")"
  _sysinfo_row "Desktop:" "${XDG_CURRENT_DESKTOP:-não detectado}"
  _sysinfo_row "Terminal:" "${TERM:-desconhecido}"

  local local_ip
  local_ip=$(ip -4 -o addr show scope global 2>/dev/null | awk '{print $4}' | cut -d/ -f1 | head -n1)
  prime_section "🌐 Rede"
  _sysinfo_row "IP local:" "${local_ip:-não detectado}"

  prime_divider
  prime_ok "Info coletada."
}
