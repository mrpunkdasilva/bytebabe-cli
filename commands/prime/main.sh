#!/bin/bash

# Prime — package/sistema (source-safe, chamado via bin/bytebabe -> run_command)

# shellcheck source=/dev/null
source "${BASE_DIR}/lib/pkg/_common.sh"

show_prime_help() {
  prime_header "PRIME • PACKAGE UNIVERSAL" "📦" "${CYBER_CYAN}"
  echo -e "${CYBER_BLUE}USO:${RESET}"
  echo -e "  prime ${CYBER_GREEN}<comando>${RESET} [opções]"
  echo
  prime_section "COMANDOS"
  echo -e "  ${CYBER_GREEN}install, in, i${RESET}      Instala pacotes (apt/dnf/pacman/flatpak)"
  echo -e "  ${CYBER_GREEN}upgrade, up${RESET}         Atualiza sistema e pacotes (nativo+flatpak+snap)"
  echo -e "  ${CYBER_GREEN}remove, rm, purge${RESET}   Remove/purga pacotes"
  echo -e "  ${CYBER_GREEN}search${RESET}              Busca pacotes (nativo + flathub)"
  echo -e "  ${CYBER_GREEN}seek, grep${RESET}          Busca texto dentro de arquivos (com destaque)"
  echo -e "  ${CYBER_GREEN}outdated${RESET}            Lista atualizações pendentes (nativo/flatpak/snap)"
  echo -e "  ${CYBER_GREEN}why${RESET}                 Explica por que um pacote está instalado"
  echo -e "  ${CYBER_GREEN}health${RESET}              Diagnóstico de saúde do gerenciador de pacotes"
  echo -e "  ${CYBER_GREEN}snapshot${RESET}            Exporta/importa manifesto de pacotes"
  echo -e "  ${CYBER_GREEN}scan${RESET}                Auditoria e varredura de sistema/segurança"
  echo -e "  ${CYBER_GREEN}firewall, fw${RESET}        Detecta e gerencia firewall"
  echo -e "  ${CYBER_GREEN}quarantine, q${RESET}       Isola/analisa arquivos suspeitos"
  echo -e "  ${CYBER_GREEN}clean${RESET}               Limpa caches e resíduos (com --dry-run)"
  echo -e "  ${CYBER_GREEN}backup${RESET}              Cria/restaura backups (.tar.gz)"
  echo -e "  ${CYBER_GREEN}network, net${RESET}        Diagnóstico de rede"
  echo -e "  ${CYBER_GREEN}log${RESET}                 Logs do sistema/serviços"
  echo -e "  ${CYBER_GREEN}service, svc${RESET}        Controle de serviços systemd"
  echo -e "  ${CYBER_GREEN}list, ls${RESET}            Lista pacotes/serviços instalados"
  echo -e "  ${CYBER_GREEN}info${RESET}                Informações de um pacote"
  echo -e "  ${CYBER_GREEN}stats${RESET}               Estatísticas/vitais do sistema"
  echo -e "  ${CYBER_GREEN}sysinfo, sys${RESET}        Informações gerais do sistema"
  echo -e "  ${CYBER_GREEN}neo${RESET}                 Modo Matrix (easter egg)"
  echo
  prime_examples "install docker" "upgrade" "scan system --report" "firewall status" "stats --all"
  echo
  echo -e "${CYBER_GRAY}Use ${CYBER_CYAN}prime <comando> --help${CYBER_GRAY} para ajuda detalhada.${RESET}"
}

main() {
  case "${1:-}" in
    upgrade|up)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/upgrade/main.sh"
      run_upgrade "$@"
      ;;

    install|in|i)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/install/main.sh"
      run_install "$@"
      ;;

    remove|rm|purge)
      local _cmd="$1"; shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/remove/main.sh"
      if [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
        show_remove_help
      elif [[ "$_cmd" == "purge" ]]; then
        run_remove --purge "$@"
      else
        run_remove "$@"
      fi
      ;;

    search|find)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/search/main.sh"
      run_search "$@"
      ;;

    seek|grep|g)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/grep/main.sh"
      run_grep "$@"
      ;;

    outdated|out)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/outdated/main.sh"
      run_outdated "$@"
      ;;

    why)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/why/main.sh"
      run_why "$@"
      ;;

    health|doctor-pkg)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/health/main.sh"
      run_health "$@"
      ;;

    snapshot|snap)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/snapshot/main.sh"
      run_snapshot "$@"
      ;;

    scan)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/scan/main.sh"
      run_scan "$@"
      ;;

    firewall|fw)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/firewall/main.sh"
      run_firewall "$@"
      ;;

    quarantine|q)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/quarantine/main.sh"
      run_quarantine "$@"
      ;;

    clean)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/clean/main.sh"
      run_clean "$@"
      ;;

    backup)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/backup/main.sh"
      run_backup "$@"
      ;;

    network|net)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/network/main.sh"
      run_network "$@"
      ;;

    log)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/log/main.sh"
      run_log "$@"
      ;;

    service|svc)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/service/main.sh"
      if [[ $# -eq 0 ]]; then
        interactive_mode
      else
        direct_mode "$@"
      fi
      ;;

    list|ls)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/list/main.sh"
      run_list "$@"
      ;;

    info)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/info/main.sh"
      run_info "$@"
      ;;

    stats)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/stats/main.sh"
      run_stats "$@"
      ;;

    sysinfo|sys)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/sysinfo/main.sh"
      run_sysinfo "$@"
      ;;

    neo)
      shift
      # shellcheck source=/dev/null
      source "$BASE_DIR/lib/pkg/neo/main.sh"
      run_neo_mode "$@"
      ;;

    help|--help|-h|"")
      show_prime_help
      ;;

    *)
      prime_err "Comando prime desconhecido: $1"
      echo -e "${CYBER_GRAY}Use ${CYBER_CYAN}prime help${CYBER_GRAY} para ver os comandos.${RESET}"
      return 1
      ;;
  esac
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  main "$@"
fi
