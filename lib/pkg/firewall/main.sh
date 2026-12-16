#!/bin/bash
# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

# Import modules
source "$BASE_DIR/lib/pkg/firewall/profiles.sh"
source "$BASE_DIR/lib/pkg/firewall/ui.sh"
source "$BASE_DIR/lib/pkg/firewall/advanced.sh"

# Universal firewall detection and installation
detect_and_install_firewall() {
    prime_header "FIREWALL • DETECÇÃO" "🛡️" "${CYBER_PURPLE}"
    prime_step "Detectando sistema e firewall..."
    
    # Detect OS
    if [[ -f /etc/os-release ]]; then
        . /etc/os-release
        OS=$NAME
        VER=$VERSION_ID
    else
        OS=$(uname -s)
        VER=$(uname -r)
    fi
    
    prime_section "Sistema"
    prime_label "OS:" "$OS $VER"
    
    local firewall_installed=false
    local firewall_type=""
    
    prime_section "Scan de firewalls"
    if command -v ufw &> /dev/null; then
        firewall_installed=true; firewall_type="ufw"; prime_ok "UFW detectado."
    elif command -v firewall-cmd &> /dev/null; then
        firewall_installed=true; firewall_type="firewalld"; prime_ok "firewalld detectado."
    elif command -v iptables &> /dev/null; then
        firewall_installed=true; firewall_type="iptables"; prime_ok "iptables detectado."
    elif command -v nft &> /dev/null; then
        firewall_installed=true; firewall_type="nftables"; prime_ok "nftables detectado."
    fi
    
    if [[ "$firewall_installed" == false ]]; then
        prime_warn "Nenhum firewall detectado."
        prime_confirm "Instalar um firewall apropriado agora?" "Y" || { prime_err "Firewall necessário para continuar."; return 1; }
        case $OS in
            *"Fedora"*|*"Red Hat"*|*"CentOS"*|*"Rocky"*|*"AlmaLinux"*)
                prime_step "Selecionando firewalld (RHEL/Fedora)."; install_firewalld; firewall_type="firewalld" ;;
            *"Ubuntu"*|*"Debian"*|*"Linux Mint"*)
                prime_step "Selecionando UFW (Debian/Ubuntu)."; install_ufw; firewall_type="ufw" ;;
            *"Arch"*|*"Manjaro"*)
                prime_step "Selecionando UFW (Arch)."; install_ufw; firewall_type="ufw" ;;
            *"openSUSE"*|*"SUSE"*)
                prime_step "Selecionando firewalld (SUSE)."; install_firewalld; firewall_type="firewalld" ;;
            *)
                prime_step "Selecionando UFW (padrão)."; install_ufw; firewall_type="ufw" ;;
        esac
    fi
    
    export FIREWALL_TYPE=$firewall_type
    prime_ok "Firewall ativo: ${firewall_type}"
}

install_ufw() {
    prime_section "Instalando UFW"
    if command -v apt &> /dev/null; then
        sudo apt update && sudo apt install -y ufw
    elif command -v dnf &> /dev/null; then
        sudo dnf install -y ufw
    elif command -v yum &> /dev/null; then
        sudo yum install -y ufw
    elif command -v pacman &> /dev/null; then
        sudo pacman -S --noconfirm ufw
    elif command -v zypper &> /dev/null; then
        sudo zypper install -y ufw
    else
        prime_err "Nenhum gerenciador de pacotes suportado para instalar UFW."
        return 1
    fi
    
    if command -v ufw &> /dev/null; then
        prime_ok "UFW instalado."
        sudo ufw --force enable
        prime_ok "UFW habilitado."
    else
        prime_err "Falha ao instalar UFW."
        return 1
    fi
}

install_firewalld() {
    prime_section "Instalando firewalld"
    if command -v dnf &> /dev/null; then
        sudo dnf install -y firewalld
    elif command -v yum &> /dev/null; then
        sudo yum install -y firewalld
    elif command -v zypper &> /dev/null; then
        sudo zypper install -y firewalld
    else
        prime_err "Nenhum gerenciador de pacotes suportado para instalar firewalld."
        return 1
    fi
    
    if command -v firewall-cmd &> /dev/null; then
        prime_ok "firewalld instalado."
        sudo systemctl enable firewalld
        sudo systemctl start firewalld
        prime_ok "firewalld habilitado e iniciado."
    else
        prime_err "Falha ao instalar firewalld."
        return 1
    fi
}

# Universal firewall status check
check_firewall_status() {
    prime_header "FIREWALL • STATUS" "🛡️" "${CYBER_PURPLE}"
    if [[ -z "$FIREWALL_TYPE" ]]; then
        detect_and_install_firewall || return 1
    fi
    
    case $FIREWALL_TYPE in
        "ufw")
            prime_section "UFW"
            if sudo ufw status verbose; then
                prime_ok "UFW ativo."
            else
                prime_warn "UFW inativo."
            fi
            ;;
        "firewalld")
            prime_section "firewalld"
            if sudo firewall-cmd --state 2>/dev/null; then
                prime_ok "firewalld em execução."
                local active_zone services ports interfaces
                active_zone=$(sudo firewall-cmd --get-active-zones | head -n1 | cut -d' ' -f1)
                prime_label "Zona ativa:" "${active_zone:-?}"
                services=$(sudo firewall-cmd --list-services 2>/dev/null)
                ports=$(sudo firewall-cmd --list-ports 2>/dev/null)
                interfaces=$(sudo firewall-cmd --list-interfaces 2>/dev/null)

                prime_section "Serviços habilitados"
                if [[ -n "$services" ]]; then
                  echo "$services" | tr ' ' '\n' | while read -r s; do [[ -n "$s" ]] && echo -e "  ${CYBER_GREEN}•${RESET} $s"; done
                else
                  prime_warn "Nenhum serviço habilitado."
                fi

                prime_section "Portas abertas"
                if [[ -n "$ports" ]]; then
                  echo "$ports" | tr ' ' '\n' | while read -r p; do [[ -n "$p" ]] && echo -e "  ${CYBER_CYAN}•${RESET} $p"; done
                else
                  prime_warn "Nenhuma porta aberta."
                fi

                prime_section "Interfaces"
                if [[ -n "$interfaces" ]]; then
                  echo "$interfaces" | tr ' ' '\n' | while read -r i; do [[ -n "$i" ]] && echo -e "  ${CYBER_BLUE}•${RESET} $i"; done
                fi

                prime_section "Resumo"
                prime_label "Serviços:" "$(echo "$services" | wc -w)"
                prime_label "Portas:" "$(echo "$ports" | wc -w)"
                prime_label "Interfaces:" "$(echo "$interfaces" | wc -w)"
                if echo "$services" | grep -q "ssh"; then prime_ok "SSH habilitado."; else prime_warn "SSH não habilitado (risco de perder acesso remoto)."; fi
            else
                prime_warn "firewalld não está em execução."
            fi
            ;;
        "iptables")
            prime_section "iptables"
            sudo iptables -L -n -v | head -n 60
            ;;
        "nftables")
            prime_section "nftables"
            sudo nft list ruleset | head -n 80
            ;;
        *)
            prime_err "Tipo de firewall desconhecido: $FIREWALL_TYPE"
            return 1
            ;;
    esac
}

enable_firewall() {
    prime_header "FIREWALL • HABILITAR" "🛡️" "${CYBER_PURPLE}"
    [[ -z "$FIREWALL_TYPE" ]] && { detect_and_install_firewall || return 1; }
    case $FIREWALL_TYPE in
        "ufw") sudo ufw --force enable && prime_ok "UFW habilitado." ;;
        "firewalld") sudo systemctl enable --now firewalld && prime_ok "firewalld habilitado." ;;
        *) prime_warn "Habilitação automática não suportada para $FIREWALL_TYPE."; return 1 ;;
    esac
}

disable_firewall() {
    prime_header "FIREWALL • DESABILITAR" "🛡️" "${CYBER_RED}"
    [[ -z "$FIREWALL_TYPE" ]] && { detect_and_install_firewall || return 1; }
    prime_warn "Desabilitar o firewall expõe o sistema."
    prime_confirm "Confirmar desativação?" "N" || { prime_info "Cancelado."; return 0; }
    case $FIREWALL_TYPE in
        "ufw") sudo ufw disable && prime_ok "UFW desabilitado." ;;
        "firewalld") sudo systemctl disable --now firewalld && prime_ok "firewalld desabilitado." ;;
        *) prime_warn "Desabilitação automática não suportada para $FIREWALL_TYPE."; return 1 ;;
    esac
}

list_rules() {
    prime_header "FIREWALL • REGRAS" "🛡️" "${CYBER_PURPLE}"
    [[ -z "$FIREWALL_TYPE" ]] && { detect_and_install_firewall || return 1; }
    case $FIREWALL_TYPE in
        "ufw") sudo ufw status numbered ;;
        "firewalld") sudo firewall-cmd --list-all ;;
        "iptables") sudo iptables -S ;;
        "nftables") sudo nft list ruleset ;;
        *) prime_err "Tipo desconhecido: $FIREWALL_TYPE"; return 1 ;;
    esac
}

add_rule() {
    prime_header "FIREWALL • NOVA REGRA" "🛡️" "${CYBER_PURPLE}"
    [[ -z "$FIREWALL_TYPE" ]] && { detect_and_install_firewall || return 1; }
    local port proto action
    prime_prompt port "Porta" "22"
    prime_prompt proto "Protocolo (tcp/udp)" "tcp"
    prime_prompt action "Ação (allow/deny)" "allow"
    case $FIREWALL_TYPE in
        "ufw") sudo ufw "$action" "$port/$proto" && prime_ok "Regra aplicada (ufw)." ;;
        "firewalld")
            if [[ "$action" == "allow" ]]; then
              sudo firewall-cmd --permanent --add-port="$port/$proto" && sudo firewall-cmd --reload && prime_ok "Porta liberada (firewalld)."
            else
              sudo firewall-cmd --permanent --remove-port="$port/$proto" && sudo firewall-cmd --reload && prime_ok "Porta removida (firewalld)."
            fi
            ;;
        *) prime_warn "Adição interativa não suportada para $FIREWALL_TYPE."; return 1 ;;
    esac
}

remove_rule() {
    prime_header "FIREWALL • REMOVER REGRA" "🛡️" "${CYBER_PURPLE}"
    [[ -z "$FIREWALL_TYPE" ]] && { detect_and_install_firewall || return 1; }
    case $FIREWALL_TYPE in
        "ufw")
            sudo ufw status numbered
            local num
            prime_prompt num "Número da regra para remover"
            [[ -z "$num" ]] && { prime_err "Número inválido."; return 1; }
            prime_confirm "Remover regra ${num}?" "N" || { prime_info "Cancelado."; return 0; }
            echo "y" | sudo ufw delete "$num" && prime_ok "Regra removida."
            ;;
        "firewalld")
            local port proto
            prime_prompt port "Porta a remover" "80"
            prime_prompt proto "Protocolo" "tcp"
            sudo firewall-cmd --permanent --remove-port="$port/$proto" && sudo firewall-cmd --reload && prime_ok "Regra removida."
            ;;
        *) prime_warn "Remoção interativa não suportada para $FIREWALL_TYPE."; return 1 ;;
    esac
}

reset_firewall() {
    prime_header "FIREWALL • RESET" "☠️" "${CYBER_RED}"
    [[ -z "$FIREWALL_TYPE" ]] && { detect_and_install_firewall || return 1; }
    prime_warn "Isso vai resetar as regras do firewall."
    prime_confirm "Confirmar reset?" "N" || { prime_info "Cancelado."; return 0; }
    case $FIREWALL_TYPE in
        "ufw") sudo ufw --force reset && prime_ok "UFW resetado." ;;
        "firewalld") sudo firewall-cmd --complete-reload && prime_ok "firewalld recarregado." ;;
        *) prime_warn "Reset não suportado para $FIREWALL_TYPE."; return 1 ;;
    esac
}

show_firewall_help() {
  prime_header "NETWORK FIREWALL" "🛡️" "${CYBER_PURPLE}"
  prime_usage "firewall" "<comando>"
  echo
  prime_section "COMANDOS"
  echo -e "  ${CYBER_GREEN}status${RESET}     Mostra status e regras"
  echo -e "  ${CYBER_GREEN}enable${RESET}     Habilita o firewall"
  echo -e "  ${CYBER_GREEN}disable${RESET}    Desabilita o firewall"
  echo -e "  ${CYBER_GREEN}list${RESET}       Lista regras"
  echo -e "  ${CYBER_GREEN}add${RESET}        Adiciona regra (interativo)"
  echo -e "  ${CYBER_GREEN}remove${RESET}     Remove regra (interativo)"
  echo -e "  ${CYBER_GREEN}reset${RESET}      Reseta regras"
  echo -e "  ${CYBER_GREEN}install${RESET}    Detecta/instala firewall"
  echo -e "  ${CYBER_GREEN}setup${RESET}      Abre menu interativo"
  prime_examples "firewall status" "firewall add" "firewall setup"
}

# Main firewall function
run_firewall() {
    local action="$1"
    case $action in
        "status") check_firewall_status ;;
        "enable") enable_firewall ;;
        "disable") disable_firewall ;;
        "list") list_rules ;;
        "add") add_rule ;;
        "remove") remove_rule ;;
        "reset") reset_firewall ;;
        "install") detect_and_install_firewall ;;
        "setup")
            while true; do
                prime_header "FIREWALL CONTROL PANEL" "🛡️" "${CYBER_PURPLE}"
                show_firewall_menu
                local choice
                prime_prompt choice "Escolha [0-10]"
                case $choice in
                    1) detect_and_install_firewall ;;
                    2) check_firewall_status ;;
                    3) enable_firewall ;;
                    4) disable_firewall ;;
                    5) list_rules ;;
                    6) add_rule ;;
                    7) remove_rule ;;
                    8) reset_firewall ;;
                    9)
                        show_setup_profiles
                        local p; prime_prompt p "Perfil [0-3]"
                        case $p in
                          1) setup_developer_profile ;;
                          2) setup_devops_profile ;;
                          3) setup_security_profile ;;
                          0) ;;
                          *) prime_warn "Opção inválida." ;;
                        esac
                        ;;
                    10)
                        show_advanced_menu
                        local a; prime_prompt a "Opção [0-6]"
                        case $a in
                          1) configure_rate_limiting ;;
                          2) setup_port_forwarding ;;
                          3) manage_logging_levels ;;
                          4) block_ip_ranges ;;
                          5) backup_restore_rules ;;
                          6) view_active_connections ;;
                          0) ;;
                          *) prime_warn "Opção inválida." ;;
                        esac
                        ;;
                    0) return 0 ;;
                    *) prime_warn "Opção inválida." ;;
                esac
                echo
                read -r -p "$(echo -e "${CYBER_GRAY}Enter para continuar...${RESET}")" _
            done
            ;;
        "-h"|"--help"|"help"|"") show_firewall_help ;;
        *)
            prime_err "Ação de firewall inválida: $action"
            show_firewall_help
            return 1
            ;;
    esac
}
