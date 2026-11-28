az_pipelines_help() {
    printf '\n%b%s%b\n' "$CYBER_PURPLE" '━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━' "$RESET"
    printf '  %b%s%b\n\n' "$CYBER_YELLOW" 'PIPELINES — VISUALIZADOR DE PIPES' "$RESET"
    printf '  %bUso:%b bytebabe azure pipelines [filtro] [opções]\n\n' "$CYBER_YELLOW" "$RESET"
    printf '  %bOpções:%b\n' "$CYBER_YELLOW" "$RESET"
    printf '    %b--org, --project%b       Sobrescrevem os ativos do azure.json\n' "$CYBER_GREEN" "$RESET"
    printf '    %b--repo%b                Usa o repositório ativo (ou --repo nome para outro)\n' "$CYBER_GREEN" "$RESET"
    printf '    %b--name, --folder%b       Filtram por nome ou pasta no Azure DevOps\n' "$CYBER_GREEN" "$RESET"
    printf '    %b--top N%b                Limita execuções em %bpipelines runs%b\n' "$CYBER_GREEN" "$RESET" "$CYBER_CYAN" "$RESET"
    printf '    %b--status, --result%b     Filtram execuções por status/resultado\n' "$CYBER_GREEN" "$RESET"
    printf '    %b-q, --query%b            Filtro livre por nome/caminho/branch\n\n' "$CYBER_GREEN" "$RESET"
    printf '  %bExemplos:%b\n' "$CYBER_YELLOW" "$RESET"
    printf '    %b$ bytebabe az pipes%b                 # projeto ativo\n' "$CYBER_CYAN" "$RESET"
    printf '    %b$ bytebabe az pipes --repo%b          # repositório ativo\n' "$CYBER_CYAN" "$RESET"
    printf '    %b$ bytebabe az pipe-repo%b             # repositório ativo\n' "$CYBER_CYAN" "$RESET"
    printf '    %b$ bytebabe az pipe-repo outro-repo%b  # outro repositório\n' "$CYBER_CYAN" "$RESET"
    printf '    %b$ bytebabe az pipes jenkins%b\n' "$CYBER_CYAN" "$RESET"
    printf '    %b$ bytebabe az runs --repo --top 20%b\n' "$CYBER_CYAN" "$RESET"
    printf '    %b$ bytebabe az run-repo%b              # runs do repositório ativo\n' "$CYBER_CYAN" "$RESET"
    printf '    %b$ bytebabe az run-repo outro-repo%b   # runs de outro repositório\n\n' "$CYBER_CYAN" "$RESET"
}

_az_pipelines_fetch() {
    local -a args=(pipelines list --detect false --output json)
    local filter="" name="" folder="" org="" project="" top="" repo=""
    local explicit_project=false

    while (( $# > 0 )); do
        case "$1" in
            --org|--organization|-o) org=${2:-}; shift 2 ;;
            --project|-p) project=${2:-}; explicit_project=true; shift 2 ;;
            --name) name=${2:-}; shift 2 ;;
            --folder|--folder-path) folder=${2:-}; shift 2 ;;
            --repo|--repository)
                if [[ -n "${2:-}" && "$2" != -* ]]; then repo=$2; shift 2; else repo="__ACTIVE__"; shift; fi
                ;;
            --top|-n) top=${2:-}; shift 2 ;;
            -q|--query) filter=${2:-}; shift 2 ;;
            -h|--help) az_pipelines_help; return 0 ;;
            -*) args+=("$1"); shift ;;
            *) if [ -z "$filter" ]; then filter=$1; else filter="$filter $1"; fi; shift ;;
        esac
    done

    [ -n "$org" ] && args+=(--organization "$org")
    [ -n "$project" ] && args+=(--project "$project")
    [ -n "$name" ] && args+=(--name "$name")
    [ -n "$folder" ] && args+=(--folder-path "$folder")
    [ -n "$top" ] && args+=(--top "$top")
    if [ "$repo" = "__ACTIVE__" ]; then
        repo=$(_az_config_get repository)
        if [ -z "$repo" ]; then
            echo -e "${CYBER_RED}Repositório ativo não configurado!${RESET}"
            echo -e "${CYBER_YELLOW}Defina com: ${CYBER_GREEN}bytebabe az repositorio usar <repo>${RESET}"
            return 1
        fi
    fi
    [ -n "$repo" ] && args+=(--repository "$repo")

    _AZ_PIPELINES_FILTER=$filter
    _AZ_PIPELINES_REPO=$repo
    _az_ctx_init "${args[@]}"
    _az_ctx_apply org-project
    args=("${_AZ_CTX_ARGS[@]}")

    if [ "$explicit_project" = false ] && [ -z "$(_az_config_get project)" ]; then
        echo -e "${CYBER_RED}Projeto não configurado!${RESET}"
        echo -e "${CYBER_YELLOW}Defina com: ${CYBER_GREEN}bytebabe az config projeto usar <projeto>${RESET}"
        return 1
    fi

    local payload err_tmp
    err_tmp=$(mktemp "${TMPDIR:-/tmp}/bytebabe-az-err.XXXXXX")
    if ! payload=$(az "${args[@]}" 2>"$err_tmp"); then
        local err_msg
        err_msg=$(cat "$err_tmp")
        rm -f "$err_tmp"
        echo -e "${CYBER_RED}Falha ao listar pipelines!${RESET}"
        _az_guidance "$err_msg"
        return 1
    fi
    rm -f "$err_tmp"

    _AZ_PIPELINES_PAYLOAD=$payload
}

az_pipelines() {
    check_az_cli || return 1
    _az_pipelines_fetch "$@" || return 1
    [ -n "${_AZ_PIPELINES_PAYLOAD:-}" ] || { az_pipelines_help; return 0; }

    local rows
    rows=$(printf '%s' "${_AZ_PIPELINES_PAYLOAD}" | jq -r --arg filter "$_AZ_PIPELINES_FILTER" '
        (if type == "object" then (.value // .) else . end)
        | map(select(
            ($filter == "") or
            (((.name // "") + " " + (.path // "")) | ascii_downcase | contains($filter | ascii_downcase))))
        | sort_by(.name)
        | .[]
        | [ (.id | tostring),
            (.name // "-"),
            (.path // "-"),
            ((.queue.status // .queueStatus // "-") | ascii_downcase),
            ((.latestCompletedBuild.result // .latestBuild.result // "-") | ascii_downcase),
            (((.latestCompletedBuild.finishTime // .latestBuild.finishTime // "")[0:16]) | gsub("T"; " ")) ]
        | @tsv' 2>/dev/null)

    if [ -z "$rows" ]; then
        echo -e "${CYBER_YELLOW}Nenhum pipeline encontrado${_AZ_PIPELINES_FILTER:+ para '$_AZ_PIPELINES_FILTER'}.${RESET}"
        return 0
    fi

    echo -e "${CYBER_BLUE}PIPELINES de ${CYBER_CYAN}$(_az_config_get project)${_AZ_PIPELINES_REPO:+ / ${CYBER_CYAN}$_AZ_PIPELINES_REPO}${RESET}\n"
    local table
    table=$(printf 'ID\tNOME\tCAMINHO\tFILA\tÚLTIMO\tFINALIZADO\n%s\n' "$rows" | _az_print_tsv_table list)
    if command -v less >/dev/null 2>&1 && [ -t 1 ]; then
        printf '%s\n' "$table" | less -FRX
    else
        printf '%s\n' "$table"
    fi
    echo -e "\n${CYBER_BLUE}Total: ${CYBER_GREEN}$(printf '%s\n' "$rows" | wc -l)${CYBER_BLUE} pipeline(s)${RESET}"
}

_az_pipeline_runs_fetch() {
    local -a args=(pipelines runs list --detect false --output json)
    local filter="" pipeline="" top="20" status="" result="" branch="" org="" project="" repo=""
    local explicit_project=false

    while (( $# > 0 )); do
        case "$1" in
            --org|--organization|-o) org=${2:-}; shift 2 ;;
            --project|-p) project=${2:-}; explicit_project=true; shift 2 ;;
            --pipeline|--pipeline-id) pipeline=${2:-}; shift 2 ;;
            --repo|--repository)
                if [[ -n "${2:-}" && "$2" != -* ]]; then repo=$2; shift 2; else repo="__ACTIVE__"; shift; fi
                ;;
            --top|-n) top=${2:-}; shift 2 ;;
            --status) status=${2:-}; shift 2 ;;
            --result) result=${2:-}; shift 2 ;;
            --branch|--source-branch) branch=${2:-}; shift 2 ;;
            -q|--query) filter=${2:-}; shift 2 ;;
            -h|--help) az_pipelines_help; return 0 ;;
            -*) args+=("$1"); shift ;;
            *) if [ -z "$pipeline" ]; then pipeline=$1; elif [ -z "$filter" ]; then filter=$1; else filter="$filter $1"; fi; shift ;;
        esac
    done

    [ -n "$org" ] && args+=(--organization "$org")
    [ -n "$project" ] && args+=(--project "$project")
    [ -n "$top" ] && args+=(--top "$top")
    [ -n "$status" ] && args+=(--status "$status")
    [ -n "$result" ] && args+=(--result "$result")
    [ -n "$branch" ] && args+=(--source-branch "$branch")

    if [ "$explicit_project" = false ] && [ -z "$(_az_config_get project)" ]; then
        echo -e "${CYBER_RED}Projeto não configurado!${RESET}"
        echo -e "${CYBER_YELLOW}Defina com: ${CYBER_GREEN}bytebabe az config projeto usar <projeto>${RESET}"
        return 1
    fi

    if [ "$repo" = "__ACTIVE__" ]; then
        repo=$(_az_config_get repository)
        if [ -z "$repo" ]; then
            echo -e "${CYBER_RED}Repositório ativo não configurado!${RESET}"
            echo -e "${CYBER_YELLOW}Defina com: ${CYBER_GREEN}bytebabe az repositorio usar <repo>${RESET}"
            return 1
        fi
    fi
    if [ -n "$repo" ]; then
        local lookup_org=${org:-$(_az_config_get organization)}
        local lookup_project=${project:-$(_az_config_get project)}
        local -a lookup=(pipelines list --detect false --output tsv --query '[].id'
            --organization "$lookup_org" --project "$lookup_project" --repository "$repo")
        local ids id
        ids=$(az "${lookup[@]}" 2>/dev/null | tr '\n' ' ')
        ids=${ids//  / }
        if [ -z "${ids// /}" ]; then
            echo -e "${CYBER_YELLOW}Nenhum pipeline encontrado para o repositório '$repo'.${RESET}"
            return 0
        fi
        local -a id_array=()
        for id in $ids; do id_array+=("$id"); done
        args+=(--pipeline-ids "${id_array[@]}")
    fi

    _AZ_RUNS_FILTER=$filter
    _AZ_RUNS_PIPELINE=$pipeline
    _AZ_RUNS_REPO=$repo
    _az_ctx_init "${args[@]}"
    _az_ctx_apply org-project
    args=("${_AZ_CTX_ARGS[@]}")

    local payload err_tmp
    err_tmp=$(mktemp "${TMPDIR:-/tmp}/bytebabe-az-err.XXXXXX")
    if ! payload=$(az "${args[@]}" 2>"$err_tmp"); then
        local err_msg
        err_msg=$(cat "$err_tmp")
        rm -f "$err_tmp"
        echo -e "${CYBER_RED}Falha ao listar execuções de pipelines!${RESET}"
        _az_guidance "$err_msg"
        return 1
    fi
    rm -f "$err_tmp"

    _AZ_RUNS_PAYLOAD=$payload
}

az_pipeline_runs() {
    check_az_cli || return 1
    _az_pipeline_runs_fetch "$@" || return 1
    [ -n "${_AZ_RUNS_PAYLOAD:-}" ] || { az_pipelines_help; return 0; }

    local rows
    rows=$(printf '%s' "${_AZ_RUNS_PAYLOAD}" | jq -r \
        --arg filter "$_AZ_RUNS_FILTER" --arg pipeline "$_AZ_RUNS_PIPELINE" '
        def statuslabel:
            if . == "succeeded" then "OK"
            elif . == "failed" then "FALHOU"
            elif . == "canceled" then "CANCELADO"
            elif . == "inProgress" then "RODANDO"
            elif . == "notStarted" then "AGUARDANDO"
            else (. // "-") end;
        (if type == "object" then (.value // .) else . end)
        | map(select(
            ($pipeline == "") or
            ((.definition.id | tostring) == $pipeline) or
            (((.definition.name // "") | ascii_downcase | contains($pipeline | ascii_downcase)))))
        | map(select(
            ($filter == "") or
            (((.buildNumber // "") + " " + (.definition.name // "") + " " + (.sourceBranch // "") + " " + (.requestedFor.displayName // "")) | ascii_downcase | contains($filter | ascii_downcase))))
        | sort_by(.queueTime) | reverse
        | .[]
        | [ (.id | tostring),
            (.buildNumber // "-"),
            (.definition.name // "-"),
            ((.result // .status) | statuslabel),
            ((.sourceBranch // "-") | sub("^refs/heads/"; "") | sub("^refs/pull/"; "PR ")),
            (((.finishTime // .queueTime // "")[0:16]) | gsub("T"; " ")),
            (.requestedFor.displayName // "-") ]
        | @tsv' 2>/dev/null)

    if [ -z "$rows" ]; then
        echo -e "${CYBER_YELLOW}Nenhuma execução encontrada${_AZ_RUNS_PIPELINE:+ para '$_AZ_RUNS_PIPELINE'}.${RESET}"
        return 0
    fi

    echo -e "${CYBER_BLUE}EXECUÇÕES de ${CYBER_CYAN}$(_az_config_get project)${_AZ_RUNS_REPO:+ / ${CYBER_CYAN}$_AZ_RUNS_REPO}${RESET}\n"
    local table
    table=$(printf 'ID\tBUILD\tPIPELINE\tRESULTADO\tBRANCH\tFINALIZADO\tSOLICITADO POR\n%s\n' "$rows" | _az_print_tsv_table list)
    if command -v less >/dev/null 2>&1 && [ -t 1 ]; then
        printf '%s\n' "$table" | less -FRX
    else
        printf '%s\n' "$table"
    fi
    echo -e "\n${CYBER_BLUE}Total: ${CYBER_GREEN}$(printf '%s\n' "$rows" | wc -l)${CYBER_BLUE} execução(ões)${RESET}"
}
