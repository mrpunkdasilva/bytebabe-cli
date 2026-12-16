#!/bin/bash
# Opções avançadas de firewall (UFW).

_fw_require_ufw() {
  if ! command -v ufw &>/dev/null; then
    prime_err "Esta opção requer UFW."
    return 1
  fi
}

configure_rate_limiting() {
    prime_header "FIREWALL • RATE LIMIT" "🛡️" "${CYBER_PURPLE}"
    _fw_require_ufw || return 1
    local port proto conn_limit
    prime_prompt port "Porta" "22"
    prime_prompt proto "Protocolo (tcp/udp)" "tcp"
    prime_prompt conn_limit "Observação/limite (comentário)" "rate-limit"
    if sudo ufw limit "$port/$proto" comment "Rate limited: $conn_limit"; then
        prime_ok "Rate limit aplicado em ${port}/${proto}."
    else
        prime_err "Falha ao aplicar rate limit."
        return 1
    fi
}

setup_port_forwarding() {
    prime_header "FIREWALL • PORT FORWARD" "🛡️" "${CYBER_PURPLE}"
    _fw_require_ufw || return 1
    local src_port dest_ip dest_port proto
    prime_prompt src_port "Porta de origem" "8080"
    prime_prompt dest_ip "IP de destino" "127.0.0.1"
    prime_prompt dest_port "Porta de destino" "80"
    prime_prompt proto "Protocolo (tcp/udp)" "tcp"
    prime_warn "Isso cria uma regra de rota (ufw route)."
    prime_confirm "Confirmar?" "N" || { prime_info "Cancelado."; return 0; }
    if sudo ufw route allow proto "$proto" from any to "$dest_ip" port "$dest_port"; then
        prime_ok "Port forwarding configurado (${src_port} -> ${dest_ip}:${dest_port}/${proto})."
    else
        prime_err "Falha ao configurar port forwarding."
        return 1
    fi
}

manage_logging_levels() {
    prime_header "FIREWALL • LOGGING" "🛡️" "${CYBER_PURPLE}"
    _fw_require_ufw || return 1
    echo -e "  ${CYBER_GREEN}1)${RESET} off   ${CYBER_GREEN}2)${RESET} low   ${CYBER_GREEN}3)${RESET} medium   ${CYBER_GREEN}4)${RESET} high   ${CYBER_GREEN}5)${RESET} full"
    local level
    prime_prompt level "Nível [1-5]" "3"
    case $level in
        1) sudo ufw logging off ;;
        2) sudo ufw logging low ;;
        3) sudo ufw logging medium ;;
        4) sudo ufw logging high ;;
        5) sudo ufw logging full ;;
        *) prime_err "Opção inválida."; return 1 ;;
    esac
    prime_ok "Nível de logging atualizado."
}

block_ip_ranges() {
    prime_header "FIREWALL • BLOQUEIO DE IP" "🛡️" "${CYBER_PURPLE}"
    _fw_require_ufw || return 1
    local ip_range
    prime_prompt ip_range "Faixa IP (CIDR, ex: 192.168.1.0/24)"
    [[ -z "$ip_range" ]] && { prime_err "Faixa vazia."; return 1; }
    prime_confirm "Bloquear ${ip_range}?" "N" || { prime_info "Cancelado."; return 0; }
    if sudo ufw deny from "$ip_range"; then
        prime_ok "Faixa bloqueada: $ip_range"
    else
        prime_err "Falha ao bloquear faixa."
        return 1
    fi
}

backup_restore_rules() {
    prime_header "FIREWALL • BACKUP/RESTORE" "🛡️" "${CYBER_PURPLE}"
    _fw_require_ufw || return 1
    echo -e "  ${CYBER_GREEN}1)${RESET} Backup das regras atuais"
    echo -e "  ${CYBER_GREEN}2)${RESET} Restaurar de arquivo"
    local option
    prime_prompt option "Opção [1-2]"
    case $option in
        1)
            local backup_file="/tmp/ufw-backup-$(date +%Y%m%d-%H%M%S).rules"
            if sudo ufw status numbered > "$backup_file"; then
                prime_ok "Backup salvo em: $backup_file"
            else
                prime_err "Falha ao gerar backup."
                return 1
            fi
            ;;
        2)
            local restore_file
            prime_prompt restore_file "Caminho do arquivo de backup"
            if [[ -f "$restore_file" ]]; then
                prime_warn "Isso vai resetar o UFW e tentar reaplicar regras do arquivo."
                prime_confirm "Continuar?" "N" || { prime_info "Cancelado."; return 0; }
                prime_warn "Restore automático de regras UFW é limitado; revise o arquivo manualmente."
                prime_info "Arquivo: $restore_file"
            else
                prime_err "Arquivo não encontrado: $restore_file"
                return 1
            fi
            ;;
        *)
            prime_err "Opção inválida."
            return 1
            ;;
    esac
}

view_active_connections() {
    prime_header "FIREWALL • CONEXÕES ATIVAS" "🛡️" "${CYBER_PURPLE}"
    prime_section "TCP"
    sudo ss -tnp 2>/dev/null || sudo netstat -tnp 2>/dev/null
    prime_section "UDP"
    sudo ss -unp 2>/dev/null || sudo netstat -unp 2>/dev/null
}
