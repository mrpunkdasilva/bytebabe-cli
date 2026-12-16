#!/bin/bash

source "${BASE_DIR}/lib/core/colors.sh"
source "${BASE_DIR}/lib/core/helpers.sh"

_WHIM_CLIENT="${BASE_DIR}/mcp/src/whim-client.js"

show_whim_header() {
    echo -e "${CYBER_PINK}"
    echo '╔══════════════════════════════════════════════╗'
    echo '║          ⚡ BYTEBABE WHIM ⚡                 ║'
    echo '╚══════════════════════════════════════════════╝'
    echo -e "${RESET}"
    cyber_divider
}

whim_usage() {
    echo -e "${CYBER_CYAN}Uso: bytebabe whim <comando>${RESET}"
    echo ""
    echo -e "${CYBER_YELLOW}Comandos:${RESET}"
    echo -e "${CYBER_GREEN}  status${RESET}              Verifica Node, jq, token e board ativo"
    echo -e "${CYBER_GREEN}  use <url|id>${RESET}        Define o board ativo e baixa o mapa"
    echo -e "${CYBER_GREEN}  list [--section X]${RESET}  Lista pendentes (check vermelho)"
    echo -e "${CYBER_GREEN}       [--all]${RESET}        Inclui eventos já marcados como ok"
    echo -e "${CYBER_GREEN}       [--refresh]${RESET}    Ignora o cache local"
    echo -e "${CYBER_GREEN}  show <n|id>${RESET}         Detalha um pendente da lista ou um id"
    echo -e "${CYBER_GREEN}  prompt [--out PATH]${RESET} Gera um único Markdown e copia para a área de transferência"
    echo -e "${CYBER_GREEN}       [--refresh]${RESET}    Baixa o board antes de gerar"
    echo ""
    echo -e "${CYBER_GRAY}╰┈➤ Pendente = ícone de check vermelho associado ao evento mais próximo na mesma seção.${RESET}"
    echo -e "${CYBER_GRAY}╰┈➤ Config: $(_whim_config_path)${RESET}"
    echo -e "${CYBER_GRAY}╰┈➤ Saída padrão: .bytebabe/whim/taqueamentos.md${RESET}"
}

_whim_config_path() {
    printf '%s/bytebabe/whim.json' "${XDG_CONFIG_HOME:-$HOME/.config}"
}

_whim_cache_dir() {
    printf '%s/bytebabe/whim' "${XDG_CACHE_HOME:-$HOME/.cache}"
}

_whim_cache_path() {
    printf '%s/%s.json' "$(_whim_cache_dir)" "$1"
}

_whim_config_get() {
    local key="$1"
    local file
    file="$(_whim_config_path)"
    [[ -f "$file" ]] || return 0
    jq -r --arg k "$key" '.[$k] // ""' "$file" 2>/dev/null
}

_whim_config_set() {
    local id="$1" url="$2" title="$3"
    local file dir tmp now
    file="$(_whim_config_path)"
    dir="$(dirname "$file")"
    now="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
    mkdir -p "$dir" || return 1
    tmp="$(mktemp "${TMPDIR:-/tmp}/bytebabe-whim.XXXXXX")" || return 1
    jq -n --arg id "$id" --arg url "$url" --arg title "$title" --arg now "$now" \
        '{boardId: $id, url: $url, title: $title, updatedAt: $now}' >"$tmp" || {
        rm -f "$tmp"
        return 1
    }
    mv "$tmp" "$file" || {
        rm -f "$tmp"
        return 1
    }
    chmod 600 "$file"
}

_whim_require() {
    local missing=0
    local major

    if command -v node >/dev/null 2>&1; then
        major="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null)"
        if (( ${major:-0} < 18 )); then
            echo -e "${CYBER_RED}✘ Node.js 18+ necessário (atual: $(node --version 2>/dev/null))${RESET}"
            missing=1
        fi
    else
        echo -e "${CYBER_RED}✘ Node.js ausente${RESET}"
        missing=1
    fi

    if ! command -v jq >/dev/null 2>&1; then
        echo -e "${CYBER_RED}✘ jq ausente${RESET}"
        missing=1
    fi

    if [[ ! -f "$_WHIM_CLIENT" ]]; then
        echo -e "${CYBER_RED}✘ Client ausente: ${_WHIM_CLIENT}${RESET}"
        missing=1
    fi

    if [[ ! -d "${BASE_DIR}/mcp/node_modules/@modelcontextprotocol/sdk" ]]; then
        echo -e "${CYBER_RED}✘ Dependências MCP ausentes${RESET}"
        echo -e "${CYBER_GRAY}╰┈➤ Rode: cd ${BASE_DIR}/mcp && npm install${RESET}"
        missing=1
    fi

    return "$missing"
}

_whim_auth_source() {
    if [[ -n "${WHIM_ACCESS_TOKEN:-}" ]]; then
        printf 'env:WHIM_ACCESS_TOKEN'
        return 0
    fi
    local file="${WHIM_AUTH_FILE:-$HOME/.local/share/opencode/mcp-auth.json}"
    if [[ -f "$file" ]] && jq -e '(.whimsical.tokens.accessToken // "") | length > 0' "$file" >/dev/null 2>&1; then
        printf 'file:%s' "$file"
        return 0
    fi
    return 1
}

_whim_current_id() {
    local id
    id="$(_whim_config_get boardId)"
    if [[ -z "$id" ]]; then
        echo -e "${CYBER_RED}Nenhum board configurado.${RESET}" >&2
        echo -e "${CYBER_GRAY}Use: bytebabe whim use <url|id>${RESET}" >&2
        return 1
    fi
    printf '%s' "$id"
}

_whim_fetch_to_cache() {
    local id="$1"
    local cache
    cache="$(_whim_cache_path "$id")"
    mkdir -p "$(_whim_cache_dir)" || return 1
    node "$_WHIM_CLIENT" fetch --url "$id" --out "$cache" >/dev/null || return 1
    chmod 600 "$cache"
}

_whim_ensure_cache() {
    local id="$1" refresh="$2"
    local cache
    cache="$(_whim_cache_path "$id")"
    if [[ "$refresh" == "1" || ! -s "$cache" ]]; then
        echo -e "${CYBER_GRAY}Consultando Whimsical...${RESET}" >&2
        _whim_fetch_to_cache "$id" || return 1
    fi
    printf '%s' "$cache"
}

_whim_copy_file() {
    local file="$1"
    if command -v wl-copy >/dev/null 2>&1 && wl-copy <"$file"; then return 0; fi
    if command -v xclip >/dev/null 2>&1 && xclip -selection clipboard <"$file"; then return 0; fi
    if command -v xsel >/dev/null 2>&1 && xsel --clipboard --input <"$file"; then return 0; fi
    if command -v pbcopy >/dev/null 2>&1 && pbcopy <"$file"; then return 0; fi
    if command -v clip.exe >/dev/null 2>&1 && clip.exe <"$file"; then return 0; fi
    return 1
}

_whim_summary() {
    local cache="$1"
    local title events pending unmatched
    title="$(jq -r '.title // ""' "$cache")"
    events="$(jq -r '.events | length' "$cache")"
    pending="$(jq -r '.pending | length' "$cache")"
    unmatched="$(jq -r '.unmatched | length' "$cache")"
    echo -e "${CYBER_CYAN}${title}${RESET}"
    echo -e "${CYBER_GRAY}Eventos: ${CYBER_WHITE}${events}${CYBER_GRAY} · Pendentes: ${CYBER_RED}${pending}${CYBER_GRAY} · Sem evento: ${CYBER_YELLOW}${unmatched}${RESET}"
}

_whim_status() {
    local client_ok="ausente" node_ok="ausente" jq_ok="ausente"
    local deps_ok="ausente" auth cache id url title updated

    command -v node >/dev/null 2>&1 && node_ok="$(node --version 2>/dev/null)"
    command -v jq >/dev/null 2>&1 && jq_ok="$(jq --version 2>/dev/null)"
    [[ -f "$_WHIM_CLIENT" ]] && client_ok="ok"
    [[ -d "${BASE_DIR}/mcp/node_modules/@modelcontextprotocol/sdk" ]] && deps_ok="ok"

    echo -e "${CYBER_YELLOW}Dependências${RESET}"
    echo -e "  ${CYBER_GRAY}Node.js:${RESET} ${node_ok}"
    echo -e "  ${CYBER_GRAY}jq:${RESET} ${jq_ok}"
    echo -e "  ${CYBER_GRAY}Client:${RESET} ${client_ok}"
    echo -e "  ${CYBER_GRAY}SDK MCP:${RESET} ${deps_ok}"

    echo ""
    echo -e "${CYBER_YELLOW}Autenticação${RESET}"
    if auth="$(_whim_auth_source)"; then
        echo -e "  ${CYBER_GREEN}✔${RESET} ${auth}"
    else
        echo -e "  ${CYBER_RED}✘ Token ausente${RESET}"
        echo -e "  ${CYBER_GRAY}Defina WHIM_ACCESS_TOKEN ou conecte o MCP \"whimsical\" no opencode.${RESET}"
    fi

    echo ""
    echo -e "${CYBER_YELLOW}Board ativo${RESET}"
    id="$(_whim_config_get boardId)"
    if [[ -z "$id" ]]; then
        echo -e "  ${CYBER_YELLOW}Nenhum. Use: bytebabe whim use <url|id>${RESET}"
        return 0
    fi
    url="$(_whim_config_get url)"
    title="$(_whim_config_get title)"
    updated="$(_whim_config_get updatedAt)"
    echo -e "  ${CYBER_GREEN}${title:-$id}${RESET}"
    echo -e "  ${CYBER_GRAY}id:${RESET} ${id}"
    echo -e "  ${CYBER_GRAY}url:${RESET} ${url}"
    echo -e "  ${CYBER_GRAY}atualizado:${RESET} ${updated}"
    cache="$(_whim_cache_path "$id")"
    if [[ -s "$cache" ]]; then
        echo -e "  ${CYBER_GRAY}cache:${RESET} ${cache}"
        _whim_summary "$cache"
    else
        echo -e "  ${CYBER_GRAY}cache:${RESET} vazio (o próximo comando baixa o board)"
    fi
}

_whim_use() {
    local input="$1"
    local id cache title

    if [[ -z "$input" ]]; then
        echo -e "${CYBER_RED}Informe a URL ou o ID do board.${RESET}"
        echo -e "${CYBER_GRAY}Uso: bytebabe whim use <url|id>${RESET}"
        return 2
    fi

    _whim_require || return 1
    id="$(node "$_WHIM_CLIENT" id --url "$input")" || return 2
    echo -e "${CYBER_GRAY}Consultando board ${CYBER_CYAN}${id}${CYBER_GRAY}...${RESET}"
    _whim_fetch_to_cache "$id" || return 1
    cache="$(_whim_cache_path "$id")"
    title="$(jq -r '.title // ""' "$cache")"
    _whim_config_set "$id" "$input" "$title" || return 1
    _whim_summary "$cache"
    echo -e "${CYBER_GREEN}✔ Board ativo salvo em $(_whim_config_path)${RESET}"
}

_whim_list() {
    local section="" show_all=0 refresh=0
    while (( $# > 0 )); do
        case "$1" in
            --section)
                section="${2:-}"
                [[ -z "$section" ]] && { echo -e "${CYBER_RED}--section exige um texto${RESET}"; return 2; }
                shift 2
                ;;
            --section=*)
                section="${1#*=}"
                shift
                ;;
            --all)
                show_all=1
                shift
                ;;
            --refresh)
                refresh=1
                shift
                ;;
            *)
                echo -e "${CYBER_RED}Opção inválida: $1${RESET}"
                return 2
                ;;
        esac
    done

    _whim_require || return 1
    local id cache
    id="$(_whim_current_id)" || return 1
    cache="$(_whim_ensure_cache "$id" "$refresh")" || return 1
    _whim_summary "$cache"
    echo ""

    echo -e "${CYBER_YELLOW}Seções${RESET}"
    jq -r '.sections[] | [.pending, .total, .title] | @tsv' "$cache" |
        while IFS=$'\t' read -r pending total title; do
            printf '  %b%3s%b/%-3s  %s\n' "$CYBER_RED" "$pending" "$RESET" "$total" "$title"
        done
    echo ""

    if (( show_all == 1 )); then
        echo -e "${CYBER_YELLOW}Todos os eventos${RESET}"
        jq -r --arg s "$section" '
            (.pending | map(.id) | to_entries | map({key: .value, value: (.key + 1)}) | from_entries) as $index
            | .events[]
            | select($s == "" or (.section | ascii_downcase | contains($s | ascii_downcase)))
            | [ ($index[.id] // "-"), (if .pending then "PENDENTE" else "ok" end), .section, .name, .id ]
            | @tsv' "$cache" |
            while IFS=$'\t' read -r n status sec name id; do
                if [[ "$status" == "PENDENTE" ]]; then
                    printf '  %b%3s%b  %b%-8s%b  %s\n' "$CYBER_PINK" "$n" "$RESET" "$CYBER_RED" "$status" "$RESET" "$name"
                else
                    printf '  %b%3s%b  %b%-8s%b  %s\n' "$CYBER_GRAY" "$n" "$RESET" "$CYBER_GREEN" "$status" "$RESET" "$name"
                fi
            done
    else
        echo -e "${CYBER_YELLOW}Pendentes (check vermelho)${RESET}"
        jq -r --arg s "$section" '
            .pending | to_entries[]
            | select($s == "" or (.value.section | ascii_downcase | contains($s | ascii_downcase)))
            | [ (.key + 1), .value.section, .value.name, .value.id ]
            | @tsv' "$cache" |
            while IFS=$'\t' read -r n sec name id; do
                printf '  %b%3s%b  %b%-34s%b  %s\n' "$CYBER_PINK" "$n" "$RESET" "$CYBER_GRAY" "$sec" "$RESET" "$name"
            done
        echo ""
        echo -e "${CYBER_GRAY}Detalhe: bytebabe whim show <n>${RESET}"
    fi
}

_whim_show() {
    local selector=""
    local refresh=0 event name section id pending n
    while (( $# > 0 )); do
        case "$1" in
            --refresh)
                refresh=1
                shift
                ;;
            --*)
                echo -e "${CYBER_RED}Opção inválida: $1${RESET}"
                return 2
                ;;
            *)
                selector="$1"
                shift
                ;;
        esac
    done

    if [[ -z "$selector" ]]; then
        echo -e "${CYBER_RED}Informe o número do pendente ou o id do evento.${RESET}"
        return 2
    fi

    _whim_require || return 1
    local board_id cache
    board_id="$(_whim_current_id)" || return 1
    cache="$(_whim_ensure_cache "$board_id" "$refresh")" || return 1

    if [[ "$selector" =~ ^[0-9]+$ ]]; then
        n=$((10#$selector))
        if (( n < 1 )); then
            echo -e "${CYBER_RED}Índice inválido: ${selector}${RESET}"
            echo -e "${CYBER_GRAY}Use bytebabe whim list para ver os índices.${RESET}"
            return 2
        fi
        event="$(jq -c --argjson n "$n" '.pending[$n - 1] // empty' "$cache")"
    else
        event="$(jq -c --arg id "$selector" '[.events[], (.outsideEvents // [])[]] | map(select(.id == $id)) | first // empty' "$cache")"
    fi

    if [[ -z "$event" ]]; then
        echo -e "${CYBER_RED}Evento não encontrado: ${selector}${RESET}"
        echo -e "${CYBER_GRAY}Use bytebabe whim list para ver os índices.${RESET}"
        return 1
    fi

    name="$(jq -r '.name // .id' <<<"$event")"
    section="$(jq -r '.section // "Fora das seções"' <<<"$event")"
    id="$(jq -r '.id' <<<"$event")"
    pending="$(jq -r 'if .pending then "PENDENTE" else "ok" end' <<<"$event")"

    echo -e "${CYBER_CYAN}${name}${RESET}"
    echo -e "${CYBER_GRAY}Seção:${RESET} ${section}"
    echo -e "${CYBER_GRAY}Status:${RESET} ${pending}"
    echo -e "${CYBER_GRAY}ID:${RESET} ${id}"
    echo ""
    jq -r '.fields | to_entries[] | [.key, .value] | @tsv' <<<"$event" |
        while IFS=$'\t' read -r key value; do
            printf '  %b%-28s%b %s\n' "$CYBER_CYAN" "${key}:" "$RESET" "$value"
        done
    if [[ "$pending" == "PENDENTE" ]]; then
        echo ""
        echo -e "${CYBER_RED}Checks:${RESET} $(jq -r '.checkIds | join(", ")' <<<"$event")"
        echo -e "${CYBER_GRAY}Distância:${RESET} $(jq -r '.checkDistance' <<<"$event")px"
    fi
}

_whim_prompt() {
    local out=".bytebabe/whim/taqueamentos.md" refresh=0
    while (( $# > 0 )); do
        case "$1" in
            --out)
                out="${2:-}"
                [[ -z "$out" ]] && { echo -e "${CYBER_RED}--out exige um caminho${RESET}"; return 2; }
                shift 2
                ;;
            --out=*)
                out="${1#*=}"
                shift
                ;;
            --refresh)
                refresh=1
                shift
                ;;
            *)
                echo -e "${CYBER_RED}Opção inválida: $1${RESET}"
                return 2
                ;;
        esac
    done

    _whim_require || return 1
    local id cache bytes
    id="$(_whim_current_id)" || return 1
    cache="$(_whim_ensure_cache "$id" "$refresh")" || return 1

    mkdir -p "$(dirname "$out")" || return 1
    node "$_WHIM_CLIENT" render --input "$cache" --out "$out" >/dev/null || return 1
    chmod 600 "$out" 2>/dev/null

    bytes="$(wc -c <"$out" | tr -d ' ')"
    _whim_summary "$cache"
    echo -e "${CYBER_GREEN}✔ Markdown: ${out} (${bytes} bytes)${RESET}"
    if _whim_copy_file "$out"; then
        echo -e "${CYBER_GREEN}✔ Copiado para a área de transferência.${RESET}"
    else
        echo -e "${CYBER_YELLOW}⚠ Nenhuma ferramenta de clipboard encontrada (wl-copy/xclip/xsel/pbcopy).${RESET}"
        echo -e "${CYBER_GRAY}Abra o arquivo e copie manualmente.${RESET}"
    fi
}

main() {
    local action="${1:-help}"
    [[ $# -gt 0 ]] && shift

    case "$action" in
        status)
            show_whim_header
            _whim_status
            ;;
        use|set)
            show_whim_header
            _whim_use "$@"
            ;;
        list|ls)
            show_whim_header
            _whim_list "$@"
            ;;
        show)
            show_whim_header
            _whim_show "$@"
            ;;
        prompt|export|md)
            show_whim_header
            _whim_prompt "$@"
            ;;
        help|-h|--help)
            show_whim_header
            whim_usage
            ;;
        *)
            show_whim_header
            whim_usage
            echo -e "${CYBER_RED}✘ Ação desconhecida: ${action}${RESET}"
            return 1
            ;;
    esac
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
