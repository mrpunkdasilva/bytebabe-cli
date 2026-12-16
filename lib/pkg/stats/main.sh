#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

# Barra de progresso
progress_bar() {
  local percent=${1%%.*}
  local color=${2:-$CYBER_GREEN}
  local width=20 i bar="" filled
  [[ "$percent" =~ ^[0-9]+$ ]] || percent=0
  (( percent > 100 )) && percent=100
  filled=$(( percent * width / 100 ))
  for (( i = 0; i < width; i++ )); do
    if (( i < filled )); then bar+="█"; else bar+="░"; fi
  done
  printf "${CYBER_PURPLE}[${color}%s${CYBER_PURPLE}]${RESET} %3d%%" "$bar" "$percent"
}

_stats_section() { prime_section "$1"; }
_stats_row() { printf "  ${CYBER_BLUE}%-14s${RESET} ${CYBER_GREEN}%s${RESET}\n" "$1" "$2"; }
_stats_label() { printf "  ${CYBER_BLUE}%-14s${RESET} " "$1"; }

_cpu_usage() {
  local _ user nice system idle iowait irq softirq steal
  local total1 idle1 total2 idle2
  read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
  total1=$(( user + nice + system + idle + iowait + irq + softirq + steal ))
  idle1=$(( idle + iowait ))
  sleep 0.3
  read -r _ user nice system idle iowait irq softirq steal _ < /proc/stat
  total2=$(( user + nice + system + idle + iowait + irq + softirq + steal ))
  idle2=$(( idle + iowait ))
  (( total2 > total1 )) || { echo 0; return; }
  echo $(( 100 * ((total2 - total1) - (idle2 - idle1)) / (total2 - total1) ))
}

show_cpu_stats() {
  local cpu_usage cpu_model cores load cpu_temp raw_temp cpu_freq
  cpu_usage=$(_cpu_usage 2>/dev/null)
  cpu_model=$(awk -F: '/model name/ {sub(/^ +/, "", $2); print $2; exit}' /proc/cpuinfo 2>/dev/null)
  cpu_freq=$(awk -F: '/cpu MHz/ {s += $2; n++} END {if (n) printf "%.0f MHz", s / n}' /proc/cpuinfo 2>/dev/null)
  cores=$(nproc 2>/dev/null)
  read -r load _ < /proc/loadavg
  raw_temp=$(cat /sys/class/thermal/thermal_zone*/temp 2>/dev/null | head -n1)
  [[ "$raw_temp" =~ ^[0-9]+$ ]] && cpu_temp=$((raw_temp / 1000))

  _stats_section "🧠 CPU"
  _stats_label "Uso:"; echo -e "$(progress_bar "${cpu_usage:-0}" "$CYBER_GREEN")"
  _stats_row "Modelo:" "${cpu_model:-desconhecido}"
  _stats_row "Núcleos:" "${cores:-?}"
  [[ -n "$cpu_freq" ]] && _stats_row "Frequência:" "$cpu_freq"
  _stats_row "Load (1m):" "${load:-?}"
  if [[ -n "$cpu_temp" ]]; then
    if (( cpu_temp > 70 )); then
      _stats_label "Temp:"; echo -e "${CYBER_RED}${cpu_temp}°C ⚠ QUENTE${RESET}"
    elif (( cpu_temp > 50 )); then
      _stats_label "Temp:"; echo -e "${CYBER_YELLOW}${cpu_temp}°C${RESET}"
    else
      _stats_label "Temp:"; echo -e "${CYBER_GREEN}${cpu_temp}°C${RESET}"
    fi
  fi
}

show_mem_stats() {
  local mem_total mem_used mem_cache mem_avail swap_total swap_used
  read -r mem_total mem_used mem_cache mem_avail <<< "$(free -m | awk '/Mem:/ {print $2, $3, $6, $7}')"
  read -r swap_total swap_used <<< "$(free -m | awk '/Swap:/ {print $2, $3}')"
  local mem_percent=$(( ${mem_total:-0} > 0 ? mem_used * 100 / mem_total : 0 ))

  _stats_section "💾 Memória"
  _stats_label "RAM:"; printf "%s ${CYBER_GREEN}%sMB${RESET}/${CYBER_BLUE}%sMB${RESET}\n" "$(progress_bar "$mem_percent" "$CYBER_CYAN")" "$mem_used" "$mem_total"
  if (( ${swap_total:-0} > 0 )); then
    local swap_percent=$((swap_used * 100 / swap_total))
    _stats_label "SWAP:"; printf "%s ${CYBER_GREEN}%sMB${RESET}/${CYBER_BLUE}%sMB${RESET}\n" "$(progress_bar "$swap_percent" "$CYBER_PURPLE")" "$swap_used" "$swap_total"
  else
    _stats_row "SWAP:" "não configurado"
  fi
  _stats_row "Disponível:" "${mem_avail:-?} MB"
  _stats_row "Cache:" "${mem_cache:-?} MB"
}

show_disk_stats() {
  _stats_section "💽 Disco"
  df -h -x tmpfs -x devtmpfs -x squashfs -x overlay --output=source,target,pcent,size,used 2>/dev/null \
    | awk 'NR>1 && $2 !~ /^\/(usr\/lib|run|init|dev|mnt\/wsl)/ && !seen[$1]++ {print $2, $3, $4, $5}' \
    | while read -r mount usage total used; do
        local percent=${usage%\%}
        _stats_label "$mount"
        printf "%s ${CYBER_GREEN}%s${RESET}/${CYBER_BLUE}%s${RESET}\n" "$(progress_bar "$percent" "$CYBER_YELLOW")" "$used" "$total"
      done
}

show_network_stats() {
  local iface local_ip rx_bytes tx_bytes
  iface=$(ip -4 route show default 2>/dev/null | awk '{for (i = 1; i < NF; i++) if ($i == "dev") {print $(i + 1); exit}}')
  if [[ -n "$iface" ]]; then
    local_ip=$(ip -4 -o addr show dev "$iface" 2>/dev/null | awk '{split($4, a, "/"); print a[1]; exit}')
  fi
  [[ -n "$local_ip" ]] || local_ip=$(ip -4 -o addr show scope global 2>/dev/null | awk '{split($4, a, "/"); print a[1]; exit}')
  rx_bytes=$(($(cat /sys/class/net/*/statistics/rx_bytes 2>/dev/null | paste -sd '+')))
  tx_bytes=$(($(cat /sys/class/net/*/statistics/tx_bytes 2>/dev/null | paste -sd '+')))

  _stats_section "🌐 Rede"
  _stats_row "Interface:" "${iface:-não detectada}"
  _stats_row "IP local:" "${local_ip:-não detectado}"
  _stats_row "Download:" "$((rx_bytes / 1024 / 1024)) MB"
  _stats_row "Upload:" "$((tx_bytes / 1024 / 1024)) MB"
}

show_system_stats() {
  local up load users procs boot
  up=$(uptime -p 2>/dev/null)
  load=$(uptime | awk -F 'load average: ' '{print $2}')
  users=$(who | wc -l)
  procs=$(ps -e --no-headers 2>/dev/null | wc -l)
  boot=$(uptime -s 2>/dev/null)
  _stats_section "🖥️  Sistema"
  _stats_row "Uptime:" "${up:-?}"
  _stats_row "Boot:" "${boot:-desconhecido}"
  _stats_row "Load:" "${load:-?}"
  _stats_row "Usuários:" "$users"
  _stats_row "Processos:" "$procs"
}

show_top_processes() {
  _stats_section "⚙️  Top processos (CPU)"
  printf "  ${CYBER_BLUE}%-8s %-22s %7s %7s${RESET}\n" "PID" "COMANDO" "%CPU" "%MEM"
  ps -eo pid=,%cpu=,%mem=,args= --sort=-%cpu 2>/dev/null | head -n 5 \
    | while read -r pid cpu mem cmd _; do
        printf "  ${CYBER_GREEN}%-8s${RESET} %-22.22s %7s %7s\n" "$pid" "${cmd##*/}" "$cpu" "$mem"
      done
}

show_stats_help() {
  prime_header "SYSTEM VITALS" "📊" "${CYBER_PURPLE}"
  prime_usage "stats" "[cpu|mem|disk|net|sys|top|--all] [-i|--interactive]"
  echo
  prime_section "OPÇÕES"
  echo -e "  ${CYBER_GREEN}cpu|mem|disk|net|sys|top${RESET}  Mostra uma seção"
  echo -e "  ${CYBER_GREEN}--all${RESET}                     Mostra todas as seções (padrão)"
  echo -e "  ${CYBER_GREEN}-i, --interactive${RESET}         Menu interativo"
  prime_examples "stats" "stats cpu" "stats --all" "stats -i"
}

interactive_menu() {
  while true; do
    prime_header "SYSTEM VITALS" "📊" "${CYBER_PURPLE}"
    echo -e "  ${CYBER_GREEN}1)${RESET} CPU    ${CYBER_GREEN}2)${RESET} Memória  ${CYBER_GREEN}3)${RESET} Disco"
    echo -e "  ${CYBER_GREEN}4)${RESET} Rede   ${CYBER_GREEN}5)${RESET} Sistema  ${CYBER_GREEN}6)${RESET} Top processos"
    echo -e "  ${CYBER_GREEN}7)${RESET} Tudo   ${CYBER_RED}8)${RESET} Sair"
    echo
    local choice
    prime_prompt choice "Escolha [1-8]"
    case "$choice" in
      1) show_cpu_stats ;;
      2) show_mem_stats ;;
      3) show_disk_stats ;;
      4) show_network_stats ;;
      5) show_system_stats ;;
      6) show_top_processes ;;
      7) show_cpu_stats; show_mem_stats; show_disk_stats; show_network_stats; show_system_stats; show_top_processes ;;
      8|q|Q) return 0 ;;
      *) prime_warn "Opção inválida." ;;
    esac
    echo
    read -r -p "$(echo -e "${CYBER_GRAY}Enter para continuar...${RESET}")" _
  done
}

run_stats() {
  case "${1:-}" in
    -h|--help) show_stats_help; return 0 ;;
    -i|--interactive) interactive_menu; return 0 ;;
    cpu)  prime_header "SYSTEM VITALS" "📊" "${CYBER_PURPLE}"; show_cpu_stats ;;
    mem|memory) prime_header "SYSTEM VITALS" "📊" "${CYBER_PURPLE}"; show_mem_stats ;;
    disk) prime_header "SYSTEM VITALS" "📊" "${CYBER_PURPLE}"; show_disk_stats ;;
    net|network) prime_header "SYSTEM VITALS" "📊" "${CYBER_PURPLE}"; show_network_stats ;;
    sys|system) prime_header "SYSTEM VITALS" "📊" "${CYBER_PURPLE}"; show_system_stats ;;
    top)  prime_header "SYSTEM VITALS" "📊" "${CYBER_PURPLE}"; show_top_processes ;;
    --all|"")
      prime_header "SYSTEM VITALS" "📊" "${CYBER_PURPLE}"
      show_cpu_stats; show_mem_stats; show_disk_stats; show_network_stats; show_system_stats; show_top_processes
      ;;
    *)
      prime_err "Opção desconhecida: $1"; show_stats_help; return 1 ;;
  esac
}
