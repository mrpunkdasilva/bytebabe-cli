#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_network_help() {
  prime_header "NETWORK COMMANDS" "🌐" "${CYBER_CYAN}"
  prime_usage "network" "[--help]"
  echo
  echo -e "${CYBER_GRAY}Abre o menu interativo de diagnóstico de rede.${RESET}"
  prime_section "RECURSOS"
  echo -e "  ${CYBER_GREEN}•${RESET} Interfaces e IPs"
  echo -e "  ${CYBER_GREEN}•${RESET} Teste de conectividade"
  echo -e "  ${CYBER_GREEN}•${RESET} Scan de portas"
  echo -e "  ${CYBER_GREEN}•${RESET} Diagnóstico DNS"
  echo -e "  ${CYBER_GREEN}•${RESET} Monitor de banda (iftop)"
  echo -e "  ${CYBER_GREEN}•${RESET} Status de VPN"
  prime_examples "network" "net"
}

_pause() { read -n 1 -s -r -p "$(echo -e "\n${CYBER_GRAY}Pressione qualquer tecla para continuar...${RESET}")"; echo; }

show_network_interfaces() {
  prime_header "NETWORK • INTERFACES" "🌐" "${CYBER_CYAN}"
  printf "  ${CYBER_BLUE}%-16s %-10s %-22s %-18s${RESET}\n" "INTERFACE" "STATUS" "IP" "MAC"
  prime_divider

  local interfaces intf
  interfaces=$(ip -o link show 2>/dev/null | awk -F': ' '!/^[0-9]+: (lo|virbr|docker|br-|veth)/ {print $2}' | sort)
  for intf in lo docker0 $interfaces; do
    [[ -e "/sys/class/net/$intf" ]] || continue
    local state status ip_addr mac display_name
    state=$(cat "/sys/class/net/$intf/operstate" 2>/dev/null || echo "unknown")
    case "$state" in up) status="${CYBER_GREEN}UP${RESET}" ;; down) status="${CYBER_RED}DOWN${RESET}" ;; *) status="${CYBER_YELLOW}?${RESET}" ;; esac
    ip_addr=$(ip -o -4 addr show dev "$intf" 2>/dev/null | awk '{print $4}' | head -n1)
    [[ -z "$ip_addr" ]] && ip_addr="sem IP"
    mac=$(cat "/sys/class/net/$intf/address" 2>/dev/null || echo "-")
    display_name="${intf:0:15}"
    printf "  ${CYBER_CYAN}%-16s${RESET} %-19b %-22s ${CYBER_GRAY}%-18s${RESET}\n" "$display_name" "$status" "$ip_addr" "$mac"
  done
  _pause
}

run_connection_test() {
  prime_header "NETWORK • CONECTIVIDADE" "📶" "${CYBER_CYAN}"
  local targets=("Google DNS:8.8.8.8" "Cloudflare:1.1.1.1" "Gateway:$(ip route | awk '/default/ {print $3; exit}')")
  local t name target
  for t in "${targets[@]}"; do
    name="${t%%:*}"; target="${t#*:}"
    [[ -z "$target" ]] && continue
    printf "  ${CYBER_BLUE}%-16s${RESET} " "$name"
    if ping -c 1 -W 1 "$target" &>/dev/null; then
      echo -e "${CYBER_GREEN}✔ alcançável${RESET} ${CYBER_GRAY}($target)${RESET}"
    else
      echo -e "${CYBER_RED}✖ sem resposta${RESET} ${CYBER_GRAY}($target)${RESET}"
    fi
  done
  printf "  ${CYBER_BLUE}%-16s${RESET} " "Internet"
  if curl -Is --max-time 4 https://google.com 2>/dev/null | head -n 1 | grep -q "200\|301\|302"; then
    echo -e "${CYBER_GREEN}✔ conectado${RESET}"
  else
    echo -e "${CYBER_RED}✖ sem conexão${RESET}"
  fi
  _pause
}

run_port_scan() {
  prime_header "NETWORK • PORT SCAN" "🚦" "${CYBER_CYAN}"
  local target port_range start_port end_port
  prime_prompt target "Alvo (IP/host)" "127.0.0.1"
  prime_prompt port_range "Faixa de portas (ex: 1-100)" "1-100"
  start_port=${port_range%-*}
  end_port=${port_range#*-}
  if ! [[ "$start_port" =~ ^[0-9]+$ && "$end_port" =~ ^[0-9]+$ ]]; then
    prime_err "Faixa inválida."
    _pause; return 1
  fi
  prime_step "Escaneando ${target} portas ${start_port}-${end_port}..."
  local port found=0
  for ((port=start_port; port<=end_port; port++)); do
    (echo >/dev/tcp/"$target"/"$port") &>/dev/null && {
      printf "  ${CYBER_GREEN}✔ %-6s${RESET} aberta\n" "$port"
      found=1
    }
  done
  (( found == 0 )) && prime_warn "Nenhuma porta aberta encontrada na faixa."
  _pause
}

run_dns_diagnostics() {
  prime_header "NETWORK • DNS" "📡" "${CYBER_CYAN}"
  prime_section "Servidores DNS"
  awk '/^nameserver/ {print "  " $2}' /etc/resolv.conf 2>/dev/null || prime_warn "resolv.conf não encontrado."
  prime_section "Resolução"
  local domain
  for domain in google.com github.com cloudflare.com; do
    printf "  ${CYBER_BLUE}%-20s${RESET} " "$domain"
    if getent hosts "$domain" &>/dev/null; then
      echo -e "${CYBER_GREEN}✔ resolve${RESET}"
    else
      echo -e "${CYBER_RED}✖ falhou${RESET}"
    fi
  done
  _pause
}

run_bandwidth_monitor() {
  prime_header "NETWORK • BANDA" "📊" "${CYBER_CYAN}"
  if ! command -v iftop &>/dev/null; then
    prime_warn "iftop não instalado."
    if prime_confirm "Instalar iftop agora?" "Y"; then
      if command -v apt &>/dev/null; then sudo apt install -y iftop
      elif command -v dnf &>/dev/null; then sudo dnf install -y iftop
      elif command -v pacman &>/dev/null; then sudo pacman -S --noconfirm iftop
      else prime_err "Instale o iftop manualmente."; _pause; return 1; fi
    else
      _pause; return 0
    fi
  fi
  prime_info "Saia do iftop com 'q'."
  sudo iftop -P
}

check_vpn_status() {
  prime_header "NETWORK • VPN" "🔒" "${CYBER_CYAN}"
  local found=0
  if command -v nmcli &>/dev/null; then
    local vpn
    vpn=$(nmcli -t -f NAME,TYPE,STATE con show --active 2>/dev/null | grep ':vpn:' || true)
    if [[ -n "$vpn" ]]; then
      prime_ok "VPN ativa (NetworkManager):"
      echo "$vpn" | sed 's/^/  /'
      found=1
    fi
  fi
  if ip tuntap show 2>/dev/null | grep -q .; then
    prime_info "Interfaces tun/tap:"
    ip -o link show | awk -F': ' '/tun|tap/ {print "  " $2}'
    found=1
  fi
  if command -v wg &>/dev/null && sudo wg show 2>/dev/null | grep -q .; then
    prime_ok "WireGuard ativo:"
    sudo wg show 2>/dev/null | sed 's/^/  /'
    found=1
  fi
  (( found == 0 )) && prime_warn "Nenhuma VPN detectada."
  _pause
}

run_network() {
  case "${1:-}" in -h|--help) show_network_help; return 0 ;; esac

  while true; do
    prime_header "NETWORK COMMANDS" "🌐" "${CYBER_CYAN}"
    echo -e "  ${CYBER_GREEN}1)${RESET} Interfaces"
    echo -e "  ${CYBER_GREEN}2)${RESET} Teste de conectividade"
    echo -e "  ${CYBER_GREEN}3)${RESET} Scan de portas"
    echo -e "  ${CYBER_GREEN}4)${RESET} Diagnóstico DNS"
    echo -e "  ${CYBER_GREEN}5)${RESET} Monitor de banda (iftop)"
    echo -e "  ${CYBER_GREEN}6)${RESET} Status de VPN"
    echo -e "  ${CYBER_RED}0)${RESET} Voltar"
    echo
    local choice
    prime_prompt choice "Escolha [0-6]"
    case "$choice" in
      1) show_network_interfaces ;;
      2) run_connection_test ;;
      3) run_port_scan ;;
      4) run_dns_diagnostics ;;
      5) run_bandwidth_monitor ;;
      6) check_vpn_status ;;
      0|q|Q) return 0 ;;
      *) prime_warn "Opção inválida." ;;
    esac
  done
}
