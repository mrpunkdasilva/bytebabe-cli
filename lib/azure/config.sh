_AZ_USER_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/bytebabe/azure.json"
_AZ_CONFIG_TARGET_ORG=""
_AZ_CONFIG_TARGET_REPO=""

_az_config_load() {
    local current

    [[ -f "$_AZ_USER_CONFIG" ]] || { printf '{}'; return 0; }
    current="$(cat "$_AZ_USER_CONFIG" 2>/dev/null)" || { printf '{}'; return 0; }
    jq -e . >/dev/null 2>&1 <<<"$current" || { printf '{}'; return 0; }
    printf '%s' "$current"
}

_az_config_write() {
    local filter=$1
    shift
    local dir
    local tmp
    local current

    dir="$(dirname "$_AZ_USER_CONFIG")"
    mkdir -p "$dir" || return 1
    current="$(_az_config_load)"
    tmp="$(mktemp "${TMPDIR:-/tmp}/bytebabe-azure.XXXXXX")" || return 1
    (
        umask 077
        jq "$@" "$filter" <<<"$current" >"$tmp"
    ) || {
        rm -f "$tmp"
        return 1
    }
    mv "$tmp" "$_AZ_USER_CONFIG" || return 1
    chmod 600 "$_AZ_USER_CONFIG"
}

_az_config_org_name() {
    local value=$1 rest
    case "$value" in
        https://dev.azure.com/*|http://dev.azure.com/*)
            rest=${value#*://dev.azure.com/}
            echo "${rest%%/*}"
            ;;
        https://*|http://*)
            rest=${value#*://}
            echo "${rest%%/*}"
            ;;
        *) echo "$value" ;;
    esac
}

_az_config_get() {
    local key="$1"
    local current

    current="$(_az_config_load)"
    case "$key" in
        organization)
            jq -r --arg org "$_AZ_CONFIG_TARGET_ORG" '
                . as $cfg
                | ([ $cfg.organizations[]? | select(.name == (if $org != "" then $org else $cfg.activeOrganization end)) ] | first) as $active
                | if $active != null then ($active.url // ("https://dev.azure.com/" + $active.name))
                  else ($cfg.organization // "") end' <<<"$current"
            ;;
        project)
            _az_config_item_get "$key"
            ;;
        repository)
            if [ -n "$_AZ_CONFIG_TARGET_REPO" ]; then
                printf '%s' "$_AZ_CONFIG_TARGET_REPO"
            else
                _az_config_item_get "$key"
            fi
            ;;
        pr|pullRequest)
            _az_pr_current
            ;;
        activeOrganization)
            jq -r '.activeOrganization // ""' <<<"$current"
            ;;
        *)
            jq -r --arg k "$key" '.[$k] // ""' <<<"$current"
            ;;
    esac
}

_az_config_set() {
    local key="$1"
    local value="$2"
    local name

    case "$key" in
        organization)
            name=$(_az_config_org_name "$value")
            _az_config_write '
                if (.organizations | type) == "array" then
                    .activeOrganization = $name
                    | .organizations = (
                        [.organizations[] | select(.name != $name)]
                        + [(([.organizations[] | select(.name == $name)] | first) // {"name": $name})
                            | .url = $url]
                      )
                else .organization = $url end' --arg name "$name" --arg url "$value"
            ;;
        project|repository)
            _az_config_item_set "$key" "$value"
            ;;
        pr|pullRequest)
            _az_pr_use "$value"
            ;;
        *)
            _az_config_write '.[$k] = $v' --arg k "$key" --arg v "$value"
            ;;
    esac
}

_az_config_item_get() {
    local active_key=$1
    local current
    current="$(_az_config_load)"
    jq -r --arg org "$_AZ_CONFIG_TARGET_ORG" --arg active "$active_key" '
        . as $cfg
        | ([ $cfg.organizations[]? | select(.name == (if $org != "" then $org else $cfg.activeOrganization end)) ] | first) as $sel
        | if $sel != null then ($sel[$active] // "")
          else ($cfg[$active] // "") end' <<<"$current"
}

_az_config_item_set() {
    local active_key=$1
    local value=$2
    _az_config_write '
        . as $cfg
        | (if $org != "" then $org else $cfg.activeOrganization end) as $target
        | if (($cfg.organizations | type) == "array") and ($target != "") then
            .organizations |= map(
                if .name == $target then .[$active] = $value else . end)
          else .[$active] = $value end' \
        --arg org "$_AZ_CONFIG_TARGET_ORG" --arg active "$active_key" --arg value "$value"
}

_az_config_items() {
    local list_key=$1
    local current
    current="$(_az_config_load)"
    jq -r --arg org "$_AZ_CONFIG_TARGET_ORG" --arg list "$list_key" '
        . as $cfg
        | if ($cfg.organizations | type) == "array" then
            [ $cfg.organizations[]?
              | select(.name == (if $org != "" then $org else $cfg.activeOrganization end))
              | (.[$list] // [])[] ]
          else ($cfg[$list] // []) end
        | .[]' <<<"$current"
}

_az_config_item_exists() {
    local list_key=$1 wanted=$2 item
    while IFS= read -r item; do
        [ "$item" = "$wanted" ] && return 0
    done < <(_az_config_items "$list_key")
    return 1
}

_az_config_read_items() {
    local list_key=$1
    local item
    _AZ_CONFIG_ITEMS=()
    while IFS= read -r item; do
        [ -n "$item" ] && _AZ_CONFIG_ITEMS+=("$item")
    done < <(_az_config_items "$list_key")
}

_az_config_item_add() {
    local list_key=$1 active_key=$2 value=$3
    _az_config_write '
        def additem($list; $value; $current):
            (if ($current != "") and (($list | index($current)) == null) then $list + [$current] else $list end) as $seed
            | if (($seed | index($value)) == null) then $seed + [$value] else $seed end;
        . as $cfg
        | (if $org != "" then $org else $cfg.activeOrganization end) as $target
        | if ($cfg.organizations | type) == "array" then
            if ([$cfg.organizations[] | select(.name == $target)] | length) > 0 then
                .organizations |= map(
                    if .name == $target then
                        (.[$active] // "") as $current
                        | .[$list] = additem((.[$list] // []); $value; $current)
                    else . end)
            else
                .organizations += [{ "name": $target, "url": ("https://dev.azure.com/" + $target), ($list): [$value] }]
            end
          else
            (.[$active] // "") as $current
            | .[$list] = additem((.[$list] // []); $value; $current)
          end' --arg org "$_AZ_CONFIG_TARGET_ORG" --arg list "$list_key" \
        --arg active "$active_key" --arg value "$value"
}

_az_config_item_remove() {
    local list_key=$1 active_key=$2 value=$3
    _az_config_write '
        . as $cfg
        | (if $org != "" then $org else $cfg.activeOrganization end) as $target
        | if ($cfg.organizations | type) == "array" then
            .organizations |= map(
                if .name == $target then
                    .[$list] = [ (.[$list] // [])[] | select(. != $value) ]
                    | if (.[$active] // "") == $value then .[$active] = ((.[$list] // [])[0] // "") else . end
                else . end)
          else
            .[$list] = [ (.[$list] // [])[] | select(. != $value) ]
            | if (.[$active] // "") == $value then .[$active] = ((.[$list] // [])[0] // "") else . end
          end' --arg org "$_AZ_CONFIG_TARGET_ORG" --arg list "$list_key" \
        --arg active "$active_key" --arg value "$value"
}

_az_config_item_use() {
    local list_key=$1 active_key=$2 value=$3
    _az_config_write '
        def additem($list; $value):
            if (($list | index($value)) == null) then $list + [$value] else $list end;
        . as $cfg
        | (if $org != "" then $org else $cfg.activeOrganization end) as $target
        | if $org != "" then .activeOrganization = $target else . end
        | if ($cfg.organizations | type) == "array" then
            if ([$cfg.organizations[] | select(.name == $target)] | length) > 0 then
                .organizations |= map(
                    if .name == $target then
                        .[$list] = additem((.[$list] // []); $value)
                        | .[$active] = $value
                    else . end)
            else
                .organizations += [{ "name": $target, "url": ("https://dev.azure.com/" + $target),
                                     ($list): [$value], ($active): $value }]
            end
          else
            .[$list] = additem((.[$list] // []); $value)
            | .[$active] = $value
          end' --arg org "$_AZ_CONFIG_TARGET_ORG" --arg list "$list_key" \
        --arg active "$active_key" --arg value "$value"
}

_az_config_item_list() {
    local list_key=$1 active_key=$2 label=$3
    local active
    local i=0
    local mark
    local item

    active=$(_az_config_item_get "$active_key")
    _az_config_read_items "$list_key"
    if (( ${#_AZ_CONFIG_ITEMS[@]} == 0 )) && [ -n "$active" ]; then
        _AZ_CONFIG_ITEMS+=("$active")
    fi
    if (( ${#_AZ_CONFIG_ITEMS[@]} == 0 )); then
        echo -e "${CYBER_YELLOW}Nenhum ${label,,} salvo para a organização selecionada.${RESET}"
        return 0
    fi

    printf '  %b%-4s %-42s %s%b\n' "$CYBER_PURPLE" "#" "${label^^}" "ATIVO" "$RESET"
    for item in "${_AZ_CONFIG_ITEMS[@]}"; do
        i=$((i + 1))
        mark="—"
        [ "$item" = "$active" ] && mark="${CYBER_GREEN}✓${RESET}"
        printf '  %b%-4s%b %b%-42.42s%b %b%b\n' \
            "$CYBER_CYAN" "$i" "$RESET" "$CYBER_WHITE" "$item" "$RESET" "$mark" "$RESET"
    done
    echo -e "\n${CYBER_BLUE}Total: ${CYBER_GREEN}${i}${CYBER_BLUE} ${label,,}(s) salvo(s)${RESET}"
}

_az_config_item_add_cmd() {
    local list_key=$1 active_key=$2 label=$3 command=$4 value=${5:-}
    local usage="bytebabe azure config $command add <${label,,}>"

    if [ -z "$value" ]; then
        echo -e "${CYBER_RED}Especifique o ${label,,}!${RESET}"
        echo -e "Uso: $usage"
        return 2
    fi
    if _az_config_item_exists "$list_key" "$value"; then
        echo -e "${CYBER_YELLOW}${label} '$value' já está na lista.${RESET}"
        return 0
    fi
    _az_config_item_add "$list_key" "$active_key" "$value" || return 1
    echo -e "${CYBER_GREEN}${label} '$value' adicionado ao config local.${RESET}"
}

_az_config_item_remove_cmd() {
    local list_key=$1 active_key=$2 label=$3 command=$4 value=${5:-}
    local usage="bytebabe azure config $command remove <${label,,}>"

    if [ -z "$value" ]; then
        echo -e "${CYBER_RED}Especifique o ${label,,}!${RESET}"
        echo -e "Uso: $usage"
        return 2
    fi
    if ! _az_config_item_exists "$list_key" "$value"; then
        echo -e "${CYBER_YELLOW}${label} '$value' não está na lista.${RESET}"
        return 0
    fi
    _az_config_item_remove "$list_key" "$active_key" "$value" || return 1
    echo -e "${CYBER_GREEN}${label} '$value' removido do config local.${RESET}"
}

_az_config_item_use_cmd() {
    local list_key=$1 active_key=$2 label=$3 command=$4 value=${5:-}
    local usage="bytebabe azure config $command use <${label,,}>"

    if [ -z "$value" ]; then
        echo -e "${CYBER_RED}Especifique o ${label,,}!${RESET}"
        echo -e "Uso: $usage"
        return 2
    fi
    _az_config_item_use "$list_key" "$active_key" "$value" || return 1
    echo -e "${CYBER_GREEN}${label} ativo: '$value'.${RESET}"
}

_az_config_item_current_cmd() {
    local active_key=$1 label=$2
    local current
    current=$(_az_config_item_get "$active_key")
    if [ -n "$current" ]; then
        echo -e "${CYBER_GREEN}${label} ativo:${RESET} $current"
    else
        echo -e "${CYBER_YELLOW}Nenhum ${label,,} ativo na organização selecionada.${RESET}"
        return 1
    fi
}

_az_pr_repo() {
    if [ -n "$_AZ_CONFIG_TARGET_REPO" ]; then
        printf '%s' "$_AZ_CONFIG_TARGET_REPO"
    else
        _az_config_item_get repository
    fi
}

_az_pr_items() {
    local repo current
    repo=$(_az_pr_repo)
    [ -n "$repo" ] || return 0
    current=$(_az_config_load)
    jq -r --arg org "$_AZ_CONFIG_TARGET_ORG" --arg repo "$repo" '
        def entries($cfg; $target; $r):
            if ($cfg.organizations | type) == "array" then
                ([ $cfg.organizations[]?
                   | select(.name == (if $target != "" then $target else $cfg.activeOrganization end))
                   | ((.pullRequests // {})[$r] // {}) ] | first)
            else (($cfg.pullRequests // {})[$r] // {}) end;
        entries(.; $org; $repo) | (.prs // []) | .[]' <<<"$current"
}

_az_pr_current() {
    local repo current
    repo=$(_az_pr_repo)
    [ -n "$repo" ] || return 0
    current=$(_az_config_load)
    jq -r --arg org "$_AZ_CONFIG_TARGET_ORG" --arg repo "$repo" '
        def entries($cfg; $target; $r):
            if ($cfg.organizations | type) == "array" then
                ([ $cfg.organizations[]?
                   | select(.name == (if $target != "" then $target else $cfg.activeOrganization end))
                   | ((.pullRequests // {})[$r] // {}) ] | first)
            else (($cfg.pullRequests // {})[$r] // {}) end;
        entries(.; $org; $repo) | (.pr // "")' <<<"$current"
}

_az_pr_exists() {
    local wanted=$1 item
    while IFS= read -r item; do
        [ "$item" = "$wanted" ] && return 0
    done < <(_az_pr_items)
    return 1
}

_az_pr_write() {
    local filter=$1
    local repo
    shift
    repo=$(_az_pr_repo)
    if [ -z "$repo" ]; then
        echo -e "${CYBER_RED}Nenhum repositório ativo!${RESET}"
        echo -e "${CYBER_YELLOW}Defina um com: ${CYBER_GREEN}bytebabe az cfg r u <repo>${RESET}"
        return 1
    fi
    _az_config_write "$filter" --arg org "$_AZ_CONFIG_TARGET_ORG" --arg repo "$repo" "$@"
}

_az_pr_add() {
    _az_pr_write '
        def upd($e):
            ($e // {"prs": [], "pr": ""}) as $entry
            | .prs = (if (($entry.prs // []) | index($pr)) == null then (($entry.prs // []) + [$pr]) else ($entry.prs // []) end)
            | if (($entry.pr // "") == "") then .pr = $pr else . end;
        . as $cfg
        | (if $org != "" then $org else $cfg.activeOrganization end) as $target
        | if ($cfg.organizations | type) == "array" then
            if ([$cfg.organizations[] | select(.name == $target)] | length) > 0 then
                .organizations |= map(
                    if .name == $target then
                        ((.pullRequests // {}) as $all | .pullRequests = ($all | .[$repo] = ($all[$repo] | upd(.))))
                    else . end)
            else
                .organizations += [{ "name": $target, "url": ("https://dev.azure.com/" + $target),
                                     "pullRequests": { ($repo): ({"prs": [], "pr": ""} | upd(.)) } }]
            end
          else
            ((.pullRequests // {}) as $all | .pullRequests = ($all | .[$repo] = ($all[$repo] | upd(.))))
          end' --arg pr "$1"
}

_az_pr_remove() {
    _az_pr_write '
        def upd($e):
            ($e // {"prs": [], "pr": ""}) as $entry
            | .prs = [ ($entry.prs // [])[] | select(. != $pr) ]
            | if (($entry.pr // "") == $pr) then .pr = ((.prs // [])[0] // "") else . end;
        . as $cfg
        | (if $org != "" then $org else $cfg.activeOrganization end) as $target
        | if ($cfg.organizations | type) == "array" then
            .organizations |= map(
                if .name == $target then
                    ((.pullRequests // {}) as $all | .pullRequests = ($all | .[$repo] = ($all[$repo] | upd(.))))
                else . end)
          else
            ((.pullRequests // {}) as $all | .pullRequests = ($all | .[$repo] = ($all[$repo] | upd(.))))
          end' --arg pr "$1"
}

_az_pr_use() {
    _az_pr_write '
        def upd($e):
            ($e // {"prs": [], "pr": ""}) as $entry
            | .prs = (if (($entry.prs // []) | index($pr)) == null then (($entry.prs // []) + [$pr]) else ($entry.prs // []) end)
            | .pr = $pr;
        . as $cfg
        | (if $org != "" then $org else $cfg.activeOrganization end) as $target
        | if ($cfg.organizations | type) == "array" then
            if ([$cfg.organizations[] | select(.name == $target)] | length) > 0 then
                .organizations |= map(
                    if .name == $target then
                        ((.pullRequests // {}) as $all | .pullRequests = ($all | .[$repo] = ($all[$repo] | upd(.))))
                    else . end)
            else
                .organizations += [{ "name": $target, "url": ("https://dev.azure.com/" + $target),
                                     "pullRequests": { ($repo): ({"prs": [], "pr": ""} | upd(.)) } }]
            end
          else
            ((.pullRequests // {}) as $all | .pullRequests = ($all | .[$repo] = ($all[$repo] | upd(.))))
          end' --arg pr "$1"
}

_az_pr_list() {
    local repo active item i=0 mark
    local -a items=()
    repo=$(_az_pr_repo)
    if [ -z "$repo" ]; then
        echo -e "${CYBER_RED}Nenhum repositório ativo!${RESET}"
        echo -e "${CYBER_YELLOW}Defina um com: ${CYBER_GREEN}bytebabe az cfg r u <repo>${RESET}"
        return 1
    fi
    active=$(_az_pr_current)
    while IFS= read -r item; do
        [ -n "$item" ] && items+=("$item")
    done < <(_az_pr_items)
    if (( ${#items[@]} == 0 )) && [ -n "$active" ]; then
        items+=("$active")
    fi
    if (( ${#items[@]} == 0 )); then
        echo -e "${CYBER_YELLOW}Nenhum PR salvo para o repositório '$repo'.${RESET}"
        return 0
    fi
    echo -e "${CYBER_BLUE}PRs salvos${RESET} ${CYBER_GRAY}(repo: $repo)${RESET}"
    printf '  %b%-4s %-14s %s%b\n' "$CYBER_PURPLE" "#" "PR" "ATIVO" "$RESET"
    for item in "${items[@]}"; do
        i=$((i + 1))
        mark="—"
        [ "$item" = "$active" ] && mark="${CYBER_GREEN}✓${RESET}"
        printf '  %b%-4s%b %b%-14.14s%b %b%b\n' \
            "$CYBER_CYAN" "$i" "$RESET" "$CYBER_WHITE" "$item" "$RESET" "$mark" "$RESET"
    done
    echo -e "\n${CYBER_BLUE}Total: ${CYBER_GREEN}${i}${CYBER_BLUE} PR(s) salvo(s)${RESET}"
}

_az_pr_crud() {
    local sub=${1:-list}
    if (( $# > 0 )); then shift; fi
    local value=${1:-}
    local usage="bytebabe azure cfg [--repo <repo>] pr"

    case "$sub" in
        list|ls|l|listar) _az_pr_list ;;
        add|new|a|adicionar|novo)
            if [ -z "$value" ]; then
                echo -e "${CYBER_RED}Especifique o PR!${RESET}"
                echo -e "Uso: $usage add <número>"
                return 2
            fi
            if _az_pr_exists "$value"; then
                echo -e "${CYBER_YELLOW}PR '$value' já está na lista.${RESET}"
                return 0
            fi
            _az_pr_add "$value" || return 1
            echo -e "${CYBER_GREEN}PR '$value' adicionado ao config local.${RESET}"
            ;;
        remove|rm|del|d|remover|apagar)
            if [ -z "$value" ]; then
                echo -e "${CYBER_RED}Especifique o PR!${RESET}"
                echo -e "Uso: $usage remove <número>"
                return 2
            fi
            if ! _az_pr_exists "$value"; then
                echo -e "${CYBER_YELLOW}PR '$value' não está na lista.${RESET}"
                return 0
            fi
            _az_pr_remove "$value" || return 1
            echo -e "${CYBER_GREEN}PR '$value' removido do config local.${RESET}"
            ;;
        use|set|u|usar)
            if [ -z "$value" ]; then
                echo -e "${CYBER_RED}Especifique o PR!${RESET}"
                echo -e "Uso: $usage use <número>"
                return 2
            fi
            _az_pr_use "$value" || return 1
            echo -e "${CYBER_GREEN}PR ativo: '$value'.${RESET}"
            ;;
        current|atual|c|ver)
            value=$(_az_pr_current)
            if [ -n "$value" ]; then
                echo -e "${CYBER_GREEN}PR ativo:${RESET} $value"
            else
                echo -e "${CYBER_YELLOW}Nenhum PR ativo no repositório selecionado.${RESET}"
                return 1
            fi
            ;;
        help|-h|--help) az_config_help ;;
        *)
            echo -e "${CYBER_RED}Ação inválida: $sub${RESET}"
            az_config_help
            return 1
            ;;
    esac
}

az_config_pr() {
    _az_pr_crud "$@"
}

_az_config_crud() {
    local kind=$1
    local sub=${2:-list}
    if (( $# > 0 )); then shift; fi
    if (( $# > 0 )); then shift; fi

    local list_key active_key label command
    case "$kind" in
        project)
            list_key=projects; active_key=project; label=Projeto; command=project ;;
        repo)
            list_key=repositories; active_key=repository; label=Repositório; command=repo ;;
        *) return 1 ;;
    esac

    case "$sub" in
        list|ls|l|listar) _az_config_item_list "$list_key" "$active_key" "$label" ;;
        add|new|a|adicionar|novo) _az_config_item_add_cmd "$list_key" "$active_key" "$label" "$command" "$@" ;;
        remove|rm|del|d|remover|apagar) _az_config_item_remove_cmd "$list_key" "$active_key" "$label" "$command" "$@" ;;
        use|set|u|usar) _az_config_item_use_cmd "$list_key" "$active_key" "$label" "$command" "$@" ;;
        current|atual|c|ver) _az_config_item_current_cmd "$active_key" "$label" ;;
        help|-h|--help) az_config_help ;;
        *)
            echo -e "${CYBER_RED}Ação inválida: $sub${RESET}"
            az_config_help
            return 1
            ;;
    esac
}

az_config_project() {
    _az_config_crud project "$@"
}

az_config_repo() {
    _az_config_crud repo "$@"
}

az_config_help() {
    echo -e "${CYBER_CYAN}━━━ bytebabe azure config (cfg/c) ━━━${RESET}"
    echo -e "${CYBER_GRAY}CRUD local de projetos, repositórios e PRs em ${_AZ_USER_CONFIG}. Não chama o az.${RESET}"
    echo
    echo -e "${CYBER_YELLOW}Uso legível:${RESET}"
    echo -e "  bytebabe az config projeto ${CYBER_GRAY}<ação> [valor]${RESET}"
    echo -e "  bytebabe az config repositorio ${CYBER_GRAY}<ação> [valor]${RESET}"
    echo -e "  bytebabe az config pr ${CYBER_GRAY}<ação> [número]${RESET}"
    echo
    printf '  %b%-14s %b%s%b\n' "$CYBER_GREEN" "listar" "$CYBER_WHITE" "Lista os salvos e marca o ativo" "$RESET"
    printf '  %b%-14s %b%s%b\n' "$CYBER_GREEN" "adicionar" "$CYBER_WHITE" "Adiciona à lista" "$RESET"
    printf '  %b%-14s %b%s%b\n' "$CYBER_GREEN" "remover" "$CYBER_WHITE" "Remove da lista" "$RESET"
    printf '  %b%-14s %b%s%b\n' "$CYBER_GREEN" "usar" "$CYBER_WHITE" "Define o ativo, criando-o se faltar" "$RESET"
    printf '  %b%-14s %b%s%b\n' "$CYBER_GREEN" "atual/ver" "$CYBER_WHITE" "Mostra o ativo" "$RESET"
    echo
    echo -e "${CYBER_GRAY}Atalhos antigos continuam: cfg/c, p, r, l, a, d, u, c.${RESET}"
    echo
    echo -e "${CYBER_YELLOW}Exemplos:${RESET}"
    echo -e "  ${CYBER_GREEN}bytebabe az config projeto atual${RESET}"
    echo -e "  ${CYBER_GREEN}bytebabe az config projeto usar 'APPV - APP VIVO'${RESET}"
    echo -e "  ${CYBER_GREEN}bytebabe az config repositorio usar meu-repo${RESET}"
    echo -e "  ${CYBER_GREEN}bytebabe az config pr usar 368139${RESET}"
    echo -e "  ${CYBER_GREEN}bytebabe az config --org outra-org projeto listar${RESET}"
    echo -e "  ${CYBER_GREEN}bytebabe az config --repo outro-repo pr listar${RESET}"
}

az_config() {
    (
        _AZ_CONFIG_TARGET_ORG=""
        _AZ_CONFIG_TARGET_REPO=""
        while [[ "${1:-}" == "--org" || "${1:-}" == "--repo" ]]; do
            local flag=$1
            local value=${2:-}
            if [ -z "$value" ]; then
                echo -e "${CYBER_RED}Valor ausente para $flag${RESET}"
                return 2
            fi
            if [[ "$flag" == "--org" ]]; then
                _AZ_CONFIG_TARGET_ORG=$value
            else
                _AZ_CONFIG_TARGET_REPO=$value
            fi
            shift 2
        done
        local sub=${1:-help}
        if (( $# > 0 )); then shift; fi
        case "$sub" in
        project|proj|p|projeto) az_config_project "$@" ;;
        repo|repos|repository|r|repositorio) az_config_repo "$@" ;;
        pr|pull|pullrequest|pullRequest|pull-request) az_config_pr "$@" ;;
        list|ls|add|a|remove|rm|del|d|use|set|u|current|c) _az_config_crud project "$sub" "$@" ;;
            help|-h|--help) az_config_help ;;
            *)
                echo -e "${CYBER_RED}Comando inválido: $sub${RESET}"
                az_config_help
                return 1
                ;;
        esac
    )
}
