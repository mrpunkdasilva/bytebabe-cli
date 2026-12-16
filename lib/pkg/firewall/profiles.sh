#!/bin/bash
# Perfis de firewall (UFW). Requerem UFW; avisam quando indisponível.

_require_ufw() {
  if ! command -v ufw &>/dev/null; then
    prime_err "Perfis rápidos atualmente suportam UFW. Instale/ative UFW (prime firewall install)."
    return 1
  fi
}

setup_developer_profile() {
    prime_header "FIREWALL • PERFIL DEV" "🛡️" "${CYBER_CYAN}"
    _require_ufw || return 1
    prime_warn "Isso vai resetar regras e aplicar o perfil Desenvolvedor."
    prime_confirm "Continuar?" "N" || { prime_info "Cancelado."; return 0; }
    _setup_base_config
    _setup_dev_ports
    _setup_db_ports
    _setup_api_ports
    _setup_git_services
    sudo ufw --force enable
    prime_ok "Perfil Desenvolvedor aplicado."
}

_setup_base_config() {
    prime_step "Aplicando base (deny incoming / allow outgoing)..."
    sudo ufw --force reset
    sudo ufw default deny incoming
    sudo ufw default allow outgoing
    sudo ufw allow 22/tcp comment 'SSH'
}

_setup_dev_ports() {
    prime_step "Portas de desenvolvimento web..."
    sudo ufw allow 80/tcp comment 'HTTP'
    sudo ufw allow 443/tcp comment 'HTTPS'
    sudo ufw allow 3000:3999/tcp comment 'Dev web (React/Node)'
    sudo ufw allow 8000:8999/tcp comment 'Dev web (Django/Spring)'
    sudo ufw allow 4200/tcp comment 'Angular'
    sudo ufw allow 5173/tcp comment 'Vite'
}

_setup_db_ports() {
    prime_step "Portas de bancos de dados..."
    sudo ufw allow 5432/tcp comment 'PostgreSQL'
    sudo ufw allow 3306/tcp comment 'MySQL'
    sudo ufw allow 27017/tcp comment 'MongoDB'
    sudo ufw allow 6379/tcp comment 'Redis'
    sudo ufw allow 11211/tcp comment 'Memcached'
}

_setup_api_ports() {
    prime_step "Portas de APIs..."
    sudo ufw allow 9000:9999/tcp comment 'APIs'
    sudo ufw allow 4000:4999/tcp comment 'GraphQL/outros'
}

_setup_git_services() {
    prime_step "Git/SSH..."
    sudo ufw allow 22/tcp comment 'SSH'
    sudo ufw allow 9418/tcp comment 'Git protocol'
}

setup_devops_profile() {
    prime_header "FIREWALL • PERFIL DEVOPS" "🛡️" "${CYBER_BLUE}"
    _require_ufw || return 1
    prime_warn "Isso vai resetar regras e aplicar o perfil DevOps."
    prime_confirm "Continuar?" "N" || { prime_info "Cancelado."; return 0; }
    _setup_base_config
    _setup_container_ports
    _setup_orchestration_ports
    _setup_ci_cd_ports
    _setup_monitoring_ports
    sudo ufw --force enable
    prime_ok "Perfil DevOps aplicado."
}

_setup_container_ports() {
    prime_step "Containers (Docker)..."
    sudo ufw allow 2375/tcp comment 'Docker'
    sudo ufw allow 2376/tcp comment 'Docker TLS'
    sudo ufw allow 2377/tcp comment 'Docker Swarm'
    sudo ufw allow 5000/tcp comment 'Docker Registry'
    sudo ufw allow 5001/tcp comment 'Registry UI'
}

_setup_orchestration_ports() {
    prime_step "Orquestração (K8s/Istio)..."
    sudo ufw allow 6443/tcp comment 'K8s API'
    sudo ufw allow 10250:10252/tcp comment 'Kubelet'
    sudo ufw allow 8443/tcp comment 'K8s Dashboard'
    sudo ufw allow 15000:15004/tcp comment 'Istio'
    sudo ufw allow 9080/tcp comment 'Service mesh'
}

_setup_ci_cd_ports() {
    prime_step "CI/CD..."
    sudo ufw allow 8080/tcp comment 'Jenkins'
    sudo ufw allow 8081/tcp comment 'Nexus'
    sudo ufw allow 9000/tcp comment 'SonarQube'
    sudo ufw allow 8200/tcp comment 'Vault'
}

_setup_monitoring_ports() {
    prime_step "Monitoramento..."
    sudo ufw allow 9090/tcp comment 'Prometheus'
    sudo ufw allow 9093/tcp comment 'Alertmanager'
    sudo ufw allow 9100/tcp comment 'Node Exporter'
    sudo ufw allow 3000/tcp comment 'Grafana'
    sudo ufw allow 5601/tcp comment 'Kibana'
    sudo ufw allow 9200/tcp comment 'Elasticsearch'
}

setup_security_profile() {
    prime_header "FIREWALL • PERFIL SEGURANÇA" "🛡️" "${CYBER_RED}"
    _require_ufw || return 1
    prime_warn "Isso vai resetar regras e aplicar política restrita (deny outgoing por padrão)."
    prime_confirm "Continuar?" "N" || { prime_info "Cancelado."; return 0; }
    _setup_enhanced_security
    _setup_security_tools_ports
    _setup_monitoring_security
    _setup_vpn_ports
    sudo ufw --force enable
    prime_ok "Perfil Segurança aplicado."
}

_setup_enhanced_security() {
    prime_step "Base restrita + logging full..."
    sudo ufw --force reset
    sudo ufw logging full
    sudo ufw default deny incoming
    sudo ufw default deny outgoing
    sudo ufw allow out 53/udp comment 'DNS'
    sudo ufw allow out 80/tcp comment 'HTTP out'
    sudo ufw allow out 443/tcp comment 'HTTPS out'
    sudo ufw limit 22/tcp comment 'SSH rate-limit'
}

_setup_security_tools_ports() {
    prime_step "Ferramentas de segurança..."
    sudo ufw allow 8834/tcp comment 'Nessus'
    sudo ufw allow 9392/tcp comment 'OpenVAS'
    sudo ufw allow 1514/tcp comment 'OSSEC'
    sudo ufw allow 1515/tcp comment 'OSSEC Auth'
    sudo ufw allow 8000/tcp comment 'Burp Suite'
    sudo ufw allow 8080/tcp comment 'OWASP ZAP'
}

_setup_monitoring_security() {
    prime_step "Monitoramento de segurança..."
    sudo ufw allow 514/tcp comment 'Syslog TCP'
    sudo ufw allow 514/udp comment 'Syslog UDP'
    sudo ufw allow 5044/tcp comment 'Logstash'
    sudo ufw allow 5140/tcp comment 'Logstash'
    sudo ufw allow 9200/tcp comment 'Elasticsearch'
    sudo ufw allow 5601/tcp comment 'Kibana'
}

_setup_vpn_ports() {
    prime_step "VPN..."
    sudo ufw allow 1194/udp comment 'OpenVPN'
    sudo ufw allow 500/udp comment 'IKEv2'
    sudo ufw allow 4500/udp comment 'IKEv2 NAT'
}
