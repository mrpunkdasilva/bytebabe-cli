#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

# Configurações
SCAN_LOG_DIR="/var/log/bytebabe/scans"
SCAN_REPORT_DIR="/var/log/bytebabe/reports"
DEEP_SCAN=false
GENERATE_REPORT=false

setup_scan_environment() {
  mkdir -p "$SCAN_LOG_DIR" "$SCAN_REPORT_DIR" 2>/dev/null \
    || sudo mkdir -p "$SCAN_LOG_DIR" "$SCAN_REPORT_DIR"
}

generate_scan_report() {
  local scan_type="$1"
  local timestamp report_file
  timestamp=$(date '+%Y%m%d_%H%M%S')
  report_file="${SCAN_REPORT_DIR}/${scan_type}_scan_${timestamp}.report"
  {
    echo "═══════════════════════════════════════════"
    echo "ByteBabe Security Scan Report"
    echo "═══════════════════════════════════════════"
    echo "Scan Type: $scan_type"
    echo "Date: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "System: $(uname -a)"
    echo "═══════════════════════════════════════════"
    echo
    cat "$SCAN_LOG_DIR/temp_${scan_type}.log" 2>/dev/null
  } > "$report_file" 2>/dev/null || sudo tee "$report_file" >/dev/null < <(cat <<EOF2
═══════════════════════════════════════════
ByteBabe Security Scan Report
Scan Type: $scan_type
Date: $(date '+%Y-%m-%d %H:%M:%S')
System: $(uname -a)
═══════════════════════════════════════════

$(cat "$SCAN_LOG_DIR/temp_${scan_type}.log" 2>/dev/null)
EOF2
)
  prime_ok "Relatório gerado: ${report_file}"
}

show_scan_help() {
  prime_header "THREAT ASSESSMENT SCAN" "🔍" "${CYBER_YELLOW}"
  prime_usage "scan" "<comando> [opções]"
  echo
  prime_section "COMANDOS"
  echo -e "  ${CYBER_GREEN}system${RESET}     Varredura completa do sistema"
  echo -e "  ${CYBER_GREEN}security${RESET}   Análise de segurança"
  echo -e "  ${CYBER_GREEN}ports${RESET}      Escaneamento de portas"
  echo -e "  ${CYBER_GREEN}malware${RESET}    Detecção de malware"
  echo -e "  ${CYBER_GREEN}updates${RESET}    Atualizações disponíveis"
  echo -e "  ${CYBER_GREEN}network${RESET}    Análise de rede"
  echo -e "  ${CYBER_GREEN}firewall${RESET}   Análise de firewall"
  echo -e "  ${CYBER_GREEN}services${RESET}   Serviços em execução"
  echo
  prime_section "OPÇÕES"
  echo -e "  ${CYBER_YELLOW}--deep${RESET}     Varredura profunda"
  echo -e "  ${CYBER_YELLOW}--report${RESET}   Gera relatório em ${SCAN_REPORT_DIR}"
  echo -e "  ${CYBER_YELLOW}-h, --help${RESET} Mostra esta ajuda"
  prime_examples "scan system --report" "scan security --deep" "scan ports"
}

_scan_header() {
  local title="$1" icon="${2:-🔍}" color="${3:-$CYBER_BLUE}"
  prime_header "$title" "$icon" "$color"
  prime_info "Log: ${SCAN_LOG_DIR}/temp_${SCAN_TYPE}.log"
  echo
}

run_system_scan() {
  local log_file="$SCAN_LOG_DIR/temp_system.log"
  SCAN_TYPE="system"; _scan_header "SYSTEM SCAN" "🖥️" "$CYBER_BLUE"
  {
    echo "=== CPU ==="; lscpu 2>/dev/null | grep -E "Model name|Architecture|CPU\(s\)|Thread|Core"
    echo; echo "=== Memória ==="; free -h; echo; vmstat 1 3 2>/dev/null
    echo; echo "=== Disco ==="; df -h | grep -vE "tmpfs|udev"
    echo; echo "=== I/O ==="; iostat -x 1 3 2>/dev/null || prime_warn "iostat não instalado (pacote sysstat)."
    echo; echo "=== Carga ==="; uptime
    if [[ "$DEEP_SCAN" == true ]]; then
      echo; echo "=== SMART (discos) ==="
      for disk in $(lsblk -dn -o NAME 2>/dev/null); do
        echo "--- /dev/$disk ---"; sudo smartctl -H "/dev/$disk" 2>/dev/null || echo "smartctl indisponível"
      done
      echo; echo "=== Logs (erros recentes) ==="; sudo journalctl --no-pager -p err..alert -n 50 2>/dev/null
    fi
  } | tee "$log_file"
  [[ "$GENERATE_REPORT" == true ]] && generate_scan_report "system"
  prime_ok "Scan de sistema concluído."
}

run_security_scan() {
  local log_file="$SCAN_LOG_DIR/temp_security.log"
  SCAN_TYPE="security"; _scan_header "SECURITY ANALYSIS" "🛡️" "$CYBER_RED"
  {
    echo "=== Falhas de login (últimas 10) ==="
    sudo grep "Failed password" /var/log/auth.log 2>/dev/null | tail -n 10 || echo "Sem auth.log ou sem falhas."
    echo; echo "=== Sessões ativas ==="; who
    echo; echo "=== Arquivos SUID ==="; sudo find / -type f -perm -4000 2>/dev/null | head -n 40
    echo; echo "=== Rootkit (rkhunter) ==="
    if command -v rkhunter &>/dev/null; then sudo rkhunter --check --skip-keypress 2>/dev/null; else echo "rkhunter não instalado."; fi
    if [[ "$DEEP_SCAN" == true ]]; then
      echo; echo "=== Integridade (AIDE) ==="
      if command -v aide &>/dev/null; then sudo aide --check 2>/dev/null; else echo "AIDE não instalado."; fi
      echo; echo "=== Auditoria (lynis) ==="
      if command -v lynis &>/dev/null; then sudo lynis audit system --quick 2>/dev/null; else echo "lynis não instalado."; fi
    fi
  } | tee "$log_file"
  [[ "$GENERATE_REPORT" == true ]] && generate_scan_report "security"
  prime_ok "Scan de segurança concluído."
}

run_port_scan() {
  local log_file="$SCAN_LOG_DIR/temp_ports.log"
  SCAN_TYPE="ports"; _scan_header "PORT SCAN" "🚪" "$CYBER_PURPLE"
  {
    echo "=== Portas abertas (local) ==="; sudo ss -tulnp 2>/dev/null || sudo netstat -tuln 2>/dev/null
    echo; echo "=== Conexões ativas ==="; sudo ss -tupn 2>/dev/null || sudo netstat -tupn 2>/dev/null
    if command -v nmap &>/dev/null; then
      local target
      prime_prompt target "Alvo (default: localhost)" "localhost"
      echo; echo "=== Nmap (${target}) ==="
      if [[ "$DEEP_SCAN" == true ]]; then sudo nmap -sS -sV -O "$target"
      else sudo nmap -sS -sV "$target"; fi
    else
      echo; echo "nmap não instalado (use: prime install nmap)."
    fi
  } | tee "$log_file"
  [[ "$GENERATE_REPORT" == true ]] && generate_scan_report "ports"
  prime_ok "Scan de portas concluído."
}

run_malware_scan() {
  local log_file="$SCAN_LOG_DIR/temp_malware.log"
  SCAN_TYPE="malware"; _scan_header "MALWARE SCAN" "☣️" "$CYBER_RED"
  {
    if command -v clamscan &>/dev/null; then
      echo "=== Atualizando definições ==="; sudo freshclam 2>/dev/null || true
      echo; echo "=== ClamAV ==="
      if [[ "$DEEP_SCAN" == true ]]; then sudo clamscan --recursive --infected --detect-pua=yes /home
      else sudo clamscan --recursive --infected /home; fi
    else
      echo "ClamAV não instalado (use: prime install clamav)."
    fi
    echo; echo "=== Processos suspeitos (heurística simples) ==="
    ps aux | head -n 1; ps aux | grep -iE "xmrig|minerd|cryptominer" | grep -v grep || echo "Nenhum processo suspeito óbvio."
    echo; echo "=== Conexões estabelecidas ==="; sudo ss -tupn state established 2>/dev/null | head -n 30
  } | tee "$log_file"
  [[ "$GENERATE_REPORT" == true ]] && generate_scan_report "malware"
  prime_ok "Scan de malware concluído."
}

run_updates_scan() {
  local log_file="$SCAN_LOG_DIR/temp_updates.log"
  SCAN_TYPE="updates"; _scan_header "UPDATES SCAN" "🔄" "$CYBER_GREEN"
  {
    if command -v apt &>/dev/null; then
      echo "=== Atualizações APT ==="; sudo apt update 2>/dev/null; apt list --upgradable 2>/dev/null
      echo; echo "=== Security (dry-run) ==="; sudo unattended-upgrade --dry-run 2>/dev/null || echo "unattended-upgrades não instalado."
      if [[ "$DEEP_SCAN" == true ]]; then echo; echo "=== Integridade de pacotes ==="; sudo debsums -c 2>/dev/null || echo "debsums não instalado."; fi
    elif command -v dnf &>/dev/null; then
      echo "=== Atualizações DNF ==="; dnf check-update 2>/dev/null || true
    elif command -v pacman &>/dev/null; then
      echo "=== Atualizações pacman ==="; checkupdates 2>/dev/null || sudo pacman -Qu 2>/dev/null || echo "Sem atualizações / checkupdates ausente."
    else
      echo "Gerenciador de pacotes não suportado para este scan."
    fi
  } | tee "$log_file"
  [[ "$GENERATE_REPORT" == true ]] && generate_scan_report "updates"
  prime_ok "Scan de atualizações concluído."
}

run_network_scan() {
  local log_file="$SCAN_LOG_DIR/temp_network.log"
  SCAN_TYPE="network"; _scan_header "NETWORK SCAN" "🌐" "$CYBER_CYAN"
  {
    echo "=== Interfaces ==="; ip addr show
    echo; echo "=== Rotas ==="; ip route
    echo; echo "=== DNS ==="; cat /etc/resolv.conf 2>/dev/null
    echo; echo "=== Estatísticas (ss -s) ==="; ss -s 2>/dev/null
    if [[ "$DEEP_SCAN" == true ]]; then
      echo; echo "=== Detalhe de interfaces ==="
      for iface in $(ip -o link show | awk -F': ' '{print $2}'); do
        echo "--- $iface ---"; ethtool "$iface" 2>/dev/null | head -n 15 || true
      done
    fi
  } | tee "$log_file"
  [[ "$GENERATE_REPORT" == true ]] && generate_scan_report "network"
  prime_ok "Scan de rede concluído."
}

run_firewall_scan() {
  local log_file="$SCAN_LOG_DIR/temp_firewall.log"
  SCAN_TYPE="firewall"; _scan_header "FIREWALL SCAN" "🔥" "$CYBER_RED"
  {
    echo "=== UFW ==="; sudo ufw status verbose 2>/dev/null || echo "UFW não disponível."
    echo; echo "=== iptables (filter) ==="; sudo iptables -L -v -n 2>/dev/null || echo "iptables não disponível."
    if [[ "$DEEP_SCAN" == true ]]; then
      echo; echo "=== iptables (nat) ==="; sudo iptables -t nat -L -v -n 2>/dev/null || true
    fi
    echo; echo "=== firewalld ==="; sudo firewall-cmd --list-all 2>/dev/null || echo "firewalld não disponível."
  } | tee "$log_file"
  [[ "$GENERATE_REPORT" == true ]] && generate_scan_report "firewall"
  prime_ok "Scan de firewall concluído."
}

run_services_scan() {
  local log_file="$SCAN_LOG_DIR/temp_services.log"
  SCAN_TYPE="services"; _scan_header "SERVICES SCAN" "🛠️" "$CYBER_GREEN"
  {
    echo "=== Serviços em execução ==="; systemctl list-units --type=service --state=running --no-pager 2>/dev/null
    echo; echo "=== Serviços com falha ==="; systemctl --failed --no-pager 2>/dev/null
    if [[ "$DEEP_SCAN" == true ]]; then
      echo; echo "=== Portas escutando por serviço ==="; sudo ss -tulpn 2>/dev/null | head -n 40
    fi
  } | tee "$log_file"
  [[ "$GENERATE_REPORT" == true ]] && generate_scan_report "services"
  prime_ok "Scan de serviços concluído."
}

run_scan() {
  if [[ $# -eq 0 ]]; then
    show_scan_help
    return 0
  fi

  local scan_type="$1"; shift
  # parse options
  DEEP_SCAN=false; GENERATE_REPORT=false
  local args=()
  while [[ $# -gt 0 ]]; do
    case "$1" in
      --deep) DEEP_SCAN=true; shift ;;
      --report) GENERATE_REPORT=true; shift ;;
      --quick) DEEP_SCAN=false; shift ;;
      -h|--help) show_scan_help; return 0 ;;
      *) args+=("$1"); shift ;;
    esac
  done

  setup_scan_environment

  case "$scan_type" in
    system)   run_system_scan "${args[@]}" ;;
    security) run_security_scan "${args[@]}" ;;
    ports)    run_port_scan "${args[@]}" ;;
    malware)  run_malware_scan "${args[@]}" ;;
    updates)  run_updates_scan "${args[@]}" ;;
    network)  run_network_scan "${args[@]}" ;;
    firewall) run_firewall_scan "${args[@]}" ;;
    services) run_services_scan "${args[@]}" ;;
    -h|--help) show_scan_help ;;
    *)
      prime_err "Tipo de scan inválido: $scan_type"
      show_scan_help
      return 1
      ;;
  esac
}
