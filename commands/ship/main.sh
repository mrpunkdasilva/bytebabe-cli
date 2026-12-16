#!/bin/bash

BASE_DIR="${BASE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "${BASE_DIR}/lib/core/colors.sh"
source "${BASE_DIR}/lib/core/helpers.sh"
source "${BASE_DIR}/lib/core/project.sh"

# ---------------------------------------------------------------------------
# Estado da execução (preenchido pelo main; nada acontece no source)
# ---------------------------------------------------------------------------

_ship_reset_state() {
    _SHIP_HELP=0
    _SHIP_NO_CHECKS=0
    _SHIP_NO_SECRET_SCAN=0
    _SHIP_OUT=".bytebabe/ship/pr.md"
    _SHIP_BASE=""
    _SHIP_DO_COMMIT=0
    _SHIP_DO_PUSH=0
    _SHIP_DO_PR=0
    _SHIP_DRAFT=0
    _SHIP_YES=0
    _SHIP_DRY_RUN=0
    _SHIP_JSON=0
    _SHIP_MANUAL_CHECKS=()
    _SHIP_CHANGED=()
    _SHIP_FINDINGS=()
    _SHIP_CHECK_RESULTS=()
    _SHIP_ERRORS=0
    _SHIP_WARNINGS=0
}

_ship_err() {
    echo -e "${CYBER_RED}✘ $*${RESET}" >&2
}

_ship_warn() {
    echo -e "${CYBER_YELLOW}⚠ $*${RESET}" >&2
}

_ship_info() {
    if (( ${_SHIP_JSON:-0} )); then
        echo -e "${CYBER_CYAN}ℹ $*${RESET}" >&2
    else
        echo -e "${CYBER_CYAN}ℹ $*${RESET}"
    fi
}

_ship_ok() {
    if (( ${_SHIP_JSON:-0} )); then
        echo -e "${CYBER_GREEN}✔ $*${RESET}" >&2
    else
        echo -e "${CYBER_GREEN}✔ $*${RESET}"
    fi
}

ship_header() {
    local out="/dev/stdout"
    (( ${_SHIP_JSON:-0} )) && out="/dev/stderr"
    {
        echo -e "${CYBER_PINK}"
        echo '╔══════════════════════════════════════════════╗'
        echo '║            ⚡ BYTEBABE SHIP ⚡               ║'
        echo '╚══════════════════════════════════════════════╝'
        echo -e "${RESET}"
    } >"$out"
}

ship_help() {
    echo -e "${CYBER_YELLOW}Uso:${RESET}"
    echo -e "  bytebabe ship ${CYBER_GRAY}[opções]${RESET}"
    echo ""
    echo -e "${CYBER_YELLOW}O que faz:${RESET}"
    echo -e "  Prepara o pacote de entrega: detecta o projeto, varre segredos, roda"
    echo -e "  checks, gera um draft de PR e, se pedido, faz commit/push/PR."
    echo ""
    echo -e "${CYBER_YELLOW}Opções:${RESET}"
    echo -e "  ${CYBER_GREEN}--check <nome:comando>${RESET}  Adiciona um check manual (repetível)"
    echo -e "  ${CYBER_GREEN}--no-checks${RESET}            Não executa nenhum check"
    echo -e "  ${CYBER_GREEN}--no-secret-scan${RESET}       Pula a varredura de segredos e arquivos sensíveis"
    echo -e "  ${CYBER_GREEN}--out <arquivo>${RESET}        Draft Markdown (padrão: .bytebabe/ship/pr.md)"
    echo -e "  ${CYBER_GREEN}--base <branch>${RESET}        Branch base (padrão: detecção automática)"
    echo -e "  ${CYBER_GREEN}--commit${RESET}               Faz commit de todas as alterações após scan/checks"
    echo -e "  ${CYBER_GREEN}--push${RESET}                 Faz push da branch atual"
    echo -e "  ${CYBER_GREEN}--pr${RESET}                   Cria PR (implica push); github ou azure"
    echo -e "  ${CYBER_GREEN}--draft${RESET}                PR como rascunho"
    echo -e "  ${CYBER_GREEN}--yes${RESET}                  Não pede confirmação"
    echo -e "  ${CYBER_GREEN}--dry-run${RESET}              Só mostra o que faria; não roda checks nem ações"
    echo -e "  ${CYBER_GREEN}--json${RESET}                 Resumo final em JSON (requer jq)"
    echo -e "  ${CYBER_GREEN}-h, --help${RESET}             Mostra esta ajuda"
    echo ""
    echo -e "${CYBER_YELLOW}Segurança:${RESET}"
    echo -e "  Procura chaves privadas, tokens (AWS/GitHub/Slack/OpenAI/Google) e"
    echo -e "  literais de password/token no diff e em arquivos untracked."
    echo -e "  Segredo provável, conflito ou check falho encerram com código ${CYBER_RED}1${RESET}."
    echo -e "  Arquivos esquecidos (como .env) geram apenas aviso."
    echo ""
    echo -e "${CYBER_YELLOW}Exemplos:${RESET}"
    echo -e "  ${CYBER_CYAN}bytebabe ship${RESET}                              ${CYBER_GRAY}# relatório + draft${RESET}"
    echo -e "  ${CYBER_CYAN}bytebabe ship --dry-run${RESET}                    ${CYBER_GRAY}# só inspeciona${RESET}"
    echo -e "  ${CYBER_CYAN}bytebabe ship --check \"smoke:npm run smoke\"${RESET}"
    echo -e "  ${CYBER_CYAN}bytebabe ship --commit --push --pr --draft --yes${RESET}"
    echo -e "  ${CYBER_CYAN}bytebabe ship --pr --base main --out /tmp/pr.md --json${RESET}"
    echo ""
    echo -e "${CYBER_GRAY}Saída padrão: .bytebabe/ship/pr.md (permissão 600).${RESET}"
}

# ---------------------------------------------------------------------------
# Parsing
# ---------------------------------------------------------------------------

_ship_parse_check() {
    local val="$1" name cmd

    if [[ "$val" != *:* ]]; then
        _ship_err "--check inválido (use nome:comando): $val"
        return 1
    fi

    name="${val%%:*}"
    cmd="${val#*:}"

    if [[ -z "$name" || -z "$cmd" ]]; then
        _ship_err "--check inválido (use nome:comando): $val"
        return 1
    fi

    _SHIP_MANUAL_CHECKS+=("${name}"$'\t'"${cmd}")
}

ship_parse_args() {
    local val

    while (( $# > 0 )); do
        case "$1" in
            -h|--help)
                _SHIP_HELP=1
                shift
                ;;
            --check)
                if (( $# < 2 )); then
                    _ship_err "--check exige <nome:comando>"
                    return 1
                fi
                val="$2"
                shift 2
                _ship_parse_check "$val" || return 1
                ;;
            --check=*)
                val="${1#*=}"
                shift
                _ship_parse_check "$val" || return 1
                ;;
            --out)
                if (( $# < 2 )); then
                    _ship_err "--out exige um caminho"
                    return 1
                fi
                _SHIP_OUT="$2"
                shift 2
                if [[ -z "$_SHIP_OUT" ]]; then
                    _ship_err "--out não pode ser vazio"
                    return 1
                fi
                ;;
            --out=*)
                _SHIP_OUT="${1#*=}"
                shift
                if [[ -z "$_SHIP_OUT" ]]; then
                    _ship_err "--out não pode ser vazio"
                    return 1
                fi
                ;;
            --base)
                if (( $# < 2 )); then
                    _ship_err "--base exige uma branch"
                    return 1
                fi
                _SHIP_BASE="$2"
                shift 2
                if [[ -z "$_SHIP_BASE" ]]; then
                    _ship_err "--base não pode ser vazio"
                    return 1
                fi
                ;;
            --base=*)
                _SHIP_BASE="${1#*=}"
                shift
                if [[ -z "$_SHIP_BASE" ]]; then
                    _ship_err "--base não pode ser vazio"
                    return 1
                fi
                ;;
            --no-checks)
                _SHIP_NO_CHECKS=1
                shift
                ;;
            --no-secret-scan)
                _SHIP_NO_SECRET_SCAN=1
                shift
                ;;
            --commit)
                _SHIP_DO_COMMIT=1
                shift
                ;;
            --push)
                _SHIP_DO_PUSH=1
                shift
                ;;
            --pr)
                _SHIP_DO_PR=1
                _SHIP_DO_PUSH=1
                shift
                ;;
            --draft)
                _SHIP_DRAFT=1
                shift
                ;;
            --yes)
                _SHIP_YES=1
                shift
                ;;
            --dry-run)
                _SHIP_DRY_RUN=1
                shift
                ;;
            --json)
                _SHIP_JSON=1
                shift
                ;;
            --*)
                _ship_err "Opção desconhecida: $1"
                return 1
                ;;
            *)
                _ship_err "Argumento inesperado: $1"
                return 1
                ;;
        esac
    done
    return 0
}

# ---------------------------------------------------------------------------
# Título sugerido
# ---------------------------------------------------------------------------

ship_title_from_branch() {
    local branch="$1" type="" rest="" first
    branch="${branch#refs/heads/}"

    if [[ "$branch" == */* ]]; then
        type="${branch%%/*}"
        rest="${branch#*/}"
    else
        rest="$branch"
    fi

    case "$type" in
        feat|feature|fix|bugfix|hotfix|chore|docs|refactor|test|tests|perf|build|ci|release) ;;
        *)
            type=""
            rest="$branch"
            ;;
    esac

    rest="${rest//[-_]/ }"
    rest="${rest//\// }"
    rest="${rest//  / }"
    rest="${rest#"${rest%%[![:space:]]*}"}"
    rest="${rest%"${rest##*[![:space:]]}"}"

    if [[ -z "$rest" ]]; then
        rest="alterações pendentes"
    else
        first="$(printf '%s' "${rest:0:1}" | tr '[:lower:]' '[:upper:]')"
        rest="${first}${rest:1}"
    fi

    if [[ -n "$type" ]]; then
        first="$(printf '%s' "${type:0:1}" | tr '[:lower:]' '[:upper:]')"
        printf '%s: %s\n' "${first}${type:1}" "$rest"
    else
        printf '%s\n' "$rest"
    fi
}

ship_detect_title() {
    local branch="$1" last
    last="$(bytebabe_project_last_commit_subject 2>/dev/null)" || last=""

    if [[ -n "$last" ]]; then
        case "${last,,}" in
            wip|"wip:"*|tmp|temp|test|update|updates|changes|change|commit|"initial commit"|"fixup!"*|"squash!"*|"merge branch"*|"merge remote-tracking"*)
                ;;
            *)
                printf '%s\n' "$last"
                return 0
                ;;
        esac
    fi

    ship_title_from_branch "$branch"
}

# ---------------------------------------------------------------------------
# Achados e utilitários de arquivo
# ---------------------------------------------------------------------------

_ship_add_finding() {
    local status="$1" type="$2" file="$3" detail="${4:-}"
    local key entry existing

    key="${status}"$'\t'"${type}"$'\t'"${file}"
    for existing in "${_SHIP_FINDINGS[@]}"; do
        [[ "$existing" == "$key"$'\t'* ]] && return 0
    done

    entry="${key}"$'\t'"${detail}"
    _SHIP_FINDINGS+=("$entry")

    if [[ "$status" == "erro" ]]; then
        _SHIP_ERRORS=$(( _SHIP_ERRORS + 1 ))
    else
        _SHIP_WARNINGS=$(( _SHIP_WARNINGS + 1 ))
    fi
}

_ship_file_size() {
    local file="$1" size
    size="$(stat -c '%s' -- "$file" 2>/dev/null)" || size=""
    if [[ -z "$size" ]]; then
        size="$(wc -c <"$file" 2>/dev/null | tr -d '[:space:]')"
    fi
    printf '%s\n' "${size:-0}"
}

_ship_sensitive_reason() {
    local path="$1" base
    base="${path##*/}"

    case "$base" in
        .env.example|.env.sample|.env.template)
            return 1
            ;;
        .env|.env.*)
            printf 'arquivo de ambiente\n'
            return 0
            ;;
        *.pem)
            printf 'chave PEM\n'
            return 0
            ;;
        *.key)
            printf 'chave privada\n'
            return 0
            ;;
        *.p12)
            printf 'certificado P12\n'
            return 0
            ;;
        id_rsa)
            printf 'chave SSH\n'
            return 0
            ;;
        *.sqlite)
            printf 'banco SQLite\n'
            return 0
            ;;
        *.db)
            printf 'banco de dados\n'
            return 0
            ;;
        *.log)
            printf 'arquivo de log\n'
            return 0
            ;;
        .DS_Store)
            printf 'lixo do macOS\n'
            return 0
            ;;
    esac

    case "$path" in
        node_modules/*|*/node_modules/*)
            printf 'diretório node_modules\n'
            return 0
            ;;
        dist/*|*/dist/*)
            printf 'diretório dist\n'
            return 0
            ;;
        coverage/*|*/coverage/*)
            printf 'diretório coverage\n'
            return 0
            ;;
    esac

    return 1
}

_ship_scan_file() {
    local path="$1" input="$2" i label pattern

    [[ -s "$input" ]] || return 0

    for i in "${!_SHIP_SECRET_LABELS[@]}"; do
        label="${_SHIP_SECRET_LABELS[$i]}"
        pattern="${_SHIP_SECRET_PATTERNS[$i]}"
        if grep -I -qE -- "$pattern" "$input" 2>/dev/null; then
            _ship_add_finding "erro" "$label" "$path" "valor mascarado"
        fi
    done
}

# ---------------------------------------------------------------------------
# Varredura de segredos e arquivos sensíveis
# ---------------------------------------------------------------------------

ship_secret_scan() {
    local root f tmp size reason check_out

    root="$(bytebabe_project_root)" || return 1

    _SHIP_SECRET_LABELS=(
        "chave privada PEM/OpenSSH"
        "AWS access key"
        "GitHub token"
        "GitHub PAT"
        "Slack token"
        "OpenAI key"
        "Google API key"
        "password literal"
        "token literal"
    )
    _SHIP_SECRET_PATTERNS=(
        '-----BEGIN ([A-Z0-9 ]+ )?PRIVATE KEY-----'
        'AKIA[0-9A-Z]{16}'
        'ghp_[A-Za-z0-9]{36}'
        'github_pat_[A-Za-z0-9_]+'
        'xox[baprs]-[A-Za-z0-9-]+'
        'sk-[A-Za-z0-9]{20,}'
        'AIza[0-9A-Za-z_-]{35}'
        "password[[:space:]]*[:=][[:space:]]*['\"][^'\"]+"
        "token[[:space:]]*[:=][[:space:]]*['\"][^'\"]+"
    )

    check_out="$( { git -C "$root" diff --check 2>&1; git -C "$root" diff --cached --check 2>&1; } )"
    if [[ -n "$check_out" ]]; then
        if [[ "$check_out" == *"conflict marker"* || "$check_out" == *"<<<<<<<"* ]]; then
            _ship_add_finding "erro" "conflito" "-" "marcador de conflito no diff"
        else
            _ship_add_finding "aviso" "whitespace" "-" "git diff --check reportou problemas"
        fi
    fi

    for f in "${_SHIP_CHANGED[@]}"; do
        [[ -n "$f" ]] || continue
        case "$f" in
            .git/*|*/.git/*) continue ;;
        esac

        size="$(_ship_file_size "$root/$f")"

        if reason="$(_ship_sensitive_reason "$f")"; then
            _ship_add_finding "aviso" "arquivo esquecido" "$f" "$reason"
        fi
        if (( size > 5242880 )); then
            _ship_add_finding "aviso" "arquivo grande" "$f" "$size bytes (>5MB)"
        fi
        if (( size > 2097152 )); then
            continue
        fi

        if git -C "$root" ls-files --error-unmatch -- "$f" >/dev/null 2>&1; then
            tmp="$(mktemp "${TMPDIR:-/tmp}/bytebabe-ship-secret.XXXXXX")" || return 1
            {
                git -C "$root" diff --unified=0 -- "$f" 2>/dev/null
                git -C "$root" diff --cached --unified=0 -- "$f" 2>/dev/null
            } | grep '^+' | grep -v '^+++' >"$tmp" 2>/dev/null || true
            _ship_scan_file "$f" "$tmp"
            if grep -Iq '^<<<<<<<' "$tmp" 2>/dev/null; then
                _ship_add_finding "erro" "conflito" "$f" "marcador de conflito adicionado"
            fi
            rm -f "$tmp"
        elif [[ -f "$root/$f" ]]; then
            _ship_scan_file "$f" "$root/$f"
            if grep -Iq '^<<<<<<<' "$root/$f" 2>/dev/null; then
                _ship_add_finding "erro" "conflito" "$f" "marcador de conflito no arquivo"
            fi
        fi
    done

    while IFS= read -r f; do
        [[ -n "$f" ]] || continue
        case "$f" in
            .git/*|*/.git/*) continue ;;
        esac
        if reason="$(_ship_sensitive_reason "$f")"; then
            _ship_add_finding "aviso" "arquivo esquecido" "$f" "$reason (rastreado)"
        fi
    done < <(git -C "$root" ls-files 2>/dev/null)

    while IFS= read -r f; do
        [[ -n "$f" ]] || continue
        if reason="$(_ship_sensitive_reason "$f")"; then
            _ship_add_finding "aviso" "arquivo esquecido" "$f" "$reason (ignorado)"
        fi
    done < <(git -C "$root" ls-files --others --ignored --exclude-standard -- \
        '.env' '.env.*' '*.pem' '*.key' '*.p12' 'id_rsa' '*.sqlite' '*.db' '*.log' '.DS_Store' 2>/dev/null)

    return 0
}

# ---------------------------------------------------------------------------
# Checks
# ---------------------------------------------------------------------------

ship_run_checks() {
    local -a checks=()
    local -a tokens=()
    local line name cmd first tmp rc start end note

    while IFS= read -r line; do
        [[ -n "$line" ]] && checks+=("$line")
    done < <(bytebabe_project_checks 2>/dev/null)

    if (( ${#_SHIP_MANUAL_CHECKS[@]} > 0 )); then
        checks+=("${_SHIP_MANUAL_CHECKS[@]}")
    fi

    if (( _SHIP_NO_CHECKS )); then
        _ship_info "Checks desativados (--no-checks)."
        return 0
    fi

    if (( ${#checks[@]} == 0 )); then
        _ship_info "Nenhum check detectado."
        return 0
    fi

    if (( _SHIP_DRY_RUN )); then
        if (( _SHIP_JSON )); then
            echo -e "${CYBER_YELLOW}Checks detectados (dry-run, não executados):${RESET}" >&2
        else
            echo -e "${CYBER_YELLOW}Checks detectados (dry-run, não executados):${RESET}"
        fi
        for line in "${checks[@]}"; do
            name="${line%%$'\t'*}"
            cmd="${line#*$'\t'}"
            if (( _SHIP_JSON )); then
                printf '  - %s: %s\n' "$name" "$cmd" >&2
            else
                printf '  - %s: %s\n' "$name" "$cmd"
            fi
            _SHIP_CHECK_RESULTS+=("nao-executado"$'\t'"${name}"$'\t'"${cmd}"$'\t'"dry-run")
        done
        return 0
    fi

    _ship_info "Executando checks..."
    for line in "${checks[@]}"; do
        name="${line%%$'\t'*}"
        cmd="${line#*$'\t'}"

        if [[ -z "$name" || -z "$cmd" ]]; then
            continue
        fi

        tokens=()
        read -ra tokens <<< "$cmd"
        first="${tokens[0]:-}"

        if [[ "$first" != "./gradlew" ]]; then
            if [[ -z "$first" ]] || ! command -v "$first" >/dev/null 2>&1; then
                _ship_warn "Check '$name' pulado: comando '$first' não encontrado."
                _SHIP_CHECK_RESULTS+=("pulado"$'\t'"${name}"$'\t'"${cmd}"$'\t'"comando ausente")
                continue
            fi
        fi

        tmp="$(mktemp "${TMPDIR:-/tmp}/bytebabe-ship-check.XXXXXX")" || {
            _ship_err "Não foi possível criar arquivo temporário para o check '$name'."
            return 1
        }

        start="$(date +%s)"
        if command -v timeout >/dev/null 2>&1; then
            timeout 600 bash -c "$cmd" >"$tmp" 2>&1
        else
            bash -c "$cmd" >"$tmp" 2>&1
        fi
        rc=$?
        end="$(date +%s)"

        if (( rc == 0 )); then
            note="$(( end - start ))s"
            _ship_ok "Check '$name' passou (${note})."
            _SHIP_CHECK_RESULTS+=("ok"$'\t'"${name}"$'\t'"${cmd}"$'\t'"${note}")
        else
            if (( rc == 124 )); then
                note="timeout"
            else
                note="exit ${rc}"
            fi
            _ship_err "Check '$name' falhou (${note})."
            if [[ -s "$tmp" ]]; then
                echo -e "${CYBER_GRAY}--- saída (até 40 linhas) ---${RESET}" >&2
                sed -n '1,40p' "$tmp" | while IFS= read -r line; do
                    printf '  %s\n' "$line" >&2
                done
                echo -e "${CYBER_GRAY}-----------------------------${RESET}" >&2
            fi
            _SHIP_CHECK_RESULTS+=("falhou"$'\t'"${name}"$'\t'"${cmd}"$'\t'"${note}")
            _SHIP_ERRORS=$(( _SHIP_ERRORS + 1 ))
        fi

        rm -f "$tmp"
    done
    return 0
}

# ---------------------------------------------------------------------------
# Draft Markdown
# ---------------------------------------------------------------------------

ship_write_draft() {
    local title="$1" branch="$2" base="$3" provider="$4" out="$5"
    local dir diffstat commits f status type file detail c st name cmd note
    local -a risks=()
    local has_test=0

    dir="$(dirname "$out")"
    mkdir -p -- "$dir" || {
        _ship_err "Não foi possível criar o diretório do draft: $dir"
        return 1
    }

    diffstat="$( { git diff --stat 2>/dev/null; git diff --cached --stat 2>/dev/null; } )"
    [[ -n "$diffstat" ]] || diffstat="Sem alterações de diff."

    commits="$(bytebabe_project_commits_since "$base" 2>/dev/null)"
    [[ -n "$commits" ]] || commits="Nenhum commit desde ${base}."

    for c in "${_SHIP_CHECK_RESULTS[@]}"; do
        name="${c#*$'\t'}"
        name="${name%%$'\t'*}"
        [[ "$name" == *test* ]] && has_test=1
    done

    if (( _SHIP_ERRORS > 0 )); then
        risks+=("Existem erros no relatório; corrija antes de publicar.")
    fi
    if (( has_test == 0 )); then
        risks+=("Nenhum check de teste detectado; valide manualmente.")
    fi
    if (( _SHIP_DO_COMMIT )); then
        risks+=("git add -A incluirá todos os arquivos alterados, inclusive novos.")
    fi
    if (( ${#risks[@]} == 0 )); then
        risks+=("Nenhum risco adicional detectado.")
    fi

    {
        printf '# %s\n\n' "$title"
        printf -- '- **Branch:** `%s`\n' "${branch:-detached}"
        printf -- '- **Base:** `%s`\n' "$base"
        printf -- '- **Provider:** `%s`\n' "$provider"
        printf -- '- **Gerado em:** %s\n\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"

        printf '## Resumo do diff\n\n'
        printf '```text\n%s\n```\n\n' "$diffstat"

        printf '## Arquivos alterados\n\n'
        if (( ${#_SHIP_CHANGED[@]} == 0 )); then
            printf '_Nenhum arquivo alterado._\n\n'
        else
            for f in "${_SHIP_CHANGED[@]}"; do
                printf -- '- `%s`\n' "$f"
            done
            printf '\n'
        fi

        printf '## Commits desde a base\n\n%s\n\n' "$commits"

        printf '## Checks\n\n'
        if (( ${#_SHIP_CHECK_RESULTS[@]} == 0 )); then
            printf '_Nenhum check executado._\n\n'
        else
            for c in "${_SHIP_CHECK_RESULTS[@]}"; do
                IFS=$'\t' read -r st name cmd note <<< "$c"
                printf -- '- **%s** `%s` — %s%s\n' "$name" "$cmd" "$st" "${note:+ ($note)}"
            done
            printf '\n'
        fi

        printf '## Achados de segurança\n\n'
        if (( ${#_SHIP_FINDINGS[@]} == 0 )); then
            printf '_Nenhum achado de segurança._\n\n'
        else
            for f in "${_SHIP_FINDINGS[@]}"; do
                IFS=$'\t' read -r status type file detail <<< "$f"
                printf -- '- **%s**: %s em `%s`%s\n' "$status" "$type" "$file" "${detail:+ — $detail}"
            done
            printf '\n'
        fi

        printf '## Riscos\n\n'
        for f in "${risks[@]}"; do
            printf -- '- %s\n' "$f"
        done

        printf '\n## Checklist\n\n'
        printf -- '- [ ] Revisar o diff completo\n'
        printf -- '- [ ] Rodar os testes localmente\n'
        printf -- '- [ ] Confirmar que não há segredos\n'
        printf -- '- [ ] Atualizar documentação/spec se necessário\n'
    } >"$out" || {
        _ship_err "Não foi possível escrever o draft: $out"
        return 1
    }

    chmod 600 "$out" 2>/dev/null || true
}

# ---------------------------------------------------------------------------
# Resumo no terminal e JSON
# ---------------------------------------------------------------------------

ship_print_summary() {
    local title="$1" branch="$2" base="$3" provider="$4" out="$5"
    local f c status type file detail st name cmd note color icon

    echo ""
    echo -e "${CYBER_CYAN}━━━ RESUMO SHIP ━━━${RESET}"
    echo -e "${CYBER_GRAY}Título:${RESET} ${CYBER_WHITE}${title}${RESET}"
    echo -e "${CYBER_GRAY}Branch/Base:${RESET} ${branch:-detached} → ${base}"
    echo -e "${CYBER_GRAY}Provider:${RESET} ${provider}"
    echo -e "${CYBER_GRAY}Draft:${RESET} ${out}"
    echo -e "${CYBER_GRAY}Arquivos alterados:${RESET} ${#_SHIP_CHANGED[@]}"

    if (( ${#_SHIP_FINDINGS[@]} > 0 )); then
        echo -e "${CYBER_YELLOW}Achados:${RESET}"
        for f in "${_SHIP_FINDINGS[@]}"; do
            IFS=$'\t' read -r status type file detail <<< "$f"
            if [[ "$status" == "erro" ]]; then
                color="$CYBER_RED"
                icon="✘"
            else
                color="$CYBER_YELLOW"
                icon="⚠"
            fi
            printf '  %b%s%b %s: %s (%s)\n' "$color" "$icon" "$RESET" "$type" "$file" "$detail"
        done
    else
        echo -e "${CYBER_GREEN}✔ Nenhum achado de segurança.${RESET}"
    fi

    if (( ${#_SHIP_CHECK_RESULTS[@]} > 0 )); then
        echo -e "${CYBER_YELLOW}Checks:${RESET}"
        for c in "${_SHIP_CHECK_RESULTS[@]}"; do
            IFS=$'\t' read -r st name cmd note <<< "$c"
            case "$st" in
                ok)
                    color="$CYBER_GREEN"
                    icon="✔"
                    ;;
                falhou)
                    color="$CYBER_RED"
                    icon="✘"
                    ;;
                pulado)
                    color="$CYBER_YELLOW"
                    icon="⚠"
                    ;;
                *)
                    color="$CYBER_GRAY"
                    icon="•"
                    ;;
            esac
            printf '  %b%s%b %s — %s%s\n' "$color" "$icon" "$RESET" "$name" "$st" "${note:+ ($note)}"
        done
    fi

    if (( _SHIP_ERRORS > 0 )); then
        echo -e "${CYBER_RED}Status: erros encontrados (${_SHIP_ERRORS}).${RESET}"
    elif (( _SHIP_WARNINGS > 0 )); then
        echo -e "${CYBER_YELLOW}Status: ok com ${_SHIP_WARNINGS} aviso(s).${RESET}"
    else
        echo -e "${CYBER_GREEN}Status: ok.${RESET}"
    fi
}

ship_json_summary() {
    local title="$1" branch="$2" base="$3" provider="$4" out="$5"
    local changed_json findings_json checks_json ok

    if ! command -v jq >/dev/null 2>&1; then
        _ship_err "--json exige jq, mas jq não foi encontrado."
        return 1
    fi

    changed_json="$(printf '%s\n' "${_SHIP_CHANGED[@]}" | jq -R -s 'split("\n") | map(select(length > 0))')"
    findings_json="$(printf '%s\n' "${_SHIP_FINDINGS[@]}" | jq -R -s '
        split("\n") | map(select(length > 0))
        | map(split("\t") | {status: .[0], type: .[1], file: .[2], detail: (.[3] // "")})')"
    checks_json="$(printf '%s\n' "${_SHIP_CHECK_RESULTS[@]}" | jq -R -s '
        split("\n") | map(select(length > 0))
        | map(split("\t") | {status: .[0], name: .[1], command: .[2], note: (.[3] // "")})')"

    ok=false
    (( _SHIP_ERRORS == 0 )) && ok=true

    jq -n \
        --arg title "$title" \
        --arg branch "$branch" \
        --arg base "$base" \
        --arg provider "$provider" \
        --arg out "$out" \
        --argjson changed "$changed_json" \
        --argjson findings "$findings_json" \
        --argjson checks "$checks_json" \
        --argjson errors "$_SHIP_ERRORS" \
        --argjson warnings "$_SHIP_WARNINGS" \
        --argjson ok "$ok" \
        '{ok: $ok, title: $title, branch: $branch, base: $base, provider: $provider,
          out: $out, errors: $errors, warnings: $warnings,
          changed_files: $changed, findings: $findings, checks: $checks}'
}

# ---------------------------------------------------------------------------
# Ações git/PR
# ---------------------------------------------------------------------------

_ship_print_action() {
    if (( ${_SHIP_JSON:-0} )); then
        printf "$@" >&2
    else
        printf "$@"
    fi
}

_ship_print_azure_pr_cmd() {
    local title="$1" branch="$2" base="$3" out="$4"
    local org="" project="" repo=""

    if [[ -f "${BASE_DIR}/lib/azure/config.sh" ]]; then
        source "${BASE_DIR}/lib/azure/config.sh"
        source "${BASE_DIR}/lib/azure/helpers.sh"
        org="$(_az_config_get organization 2>/dev/null)"
        project="$(_az_config_get project 2>/dev/null)"
        repo="$(_az_config_get repository 2>/dev/null)"
    fi

    _ship_print_action '  az repos pr create --detect false --organization %q --project %q --repository %q --source-branch %q --target-branch %q --title %q --description "$(cat %q)"' \
        "${org:-<organization>}" "${project:-<project>}" "${repo:-<repository>}" \
        "$branch" "$base" "$title" "$out"
    if (( _SHIP_DRAFT )); then
        _ship_print_action ' --draft true'
    fi
    _ship_print_action '\n'
}

ship_pr_azure() {
    local title="$1" branch="$2" base="$3" out="$4"
    local org project repo

    if ! command -v az >/dev/null 2>&1; then
        _ship_err "az não encontrado; instale o Azure CLI."
        return 1
    fi

    source "${BASE_DIR}/lib/azure/config.sh" || return 1
    source "${BASE_DIR}/lib/azure/helpers.sh" || return 1

    org="$(_az_config_get organization 2>/dev/null)"
    project="$(_az_config_get project 2>/dev/null)"
    repo="$(_az_config_get repository 2>/dev/null)"

    if [[ -z "$org" || -z "$project" || -z "$repo" ]]; then
        _ship_err "Config Azure ausente (organization/project/repository)."
        _ship_info "Rode 'bytebabe azure setup' ou 'bytebabe azure config' e tente de novo."
        return 1
    fi

    local -a args=(
        az repos pr create
        --detect false
        --organization "$org"
        --project "$project"
        --repository "$repo"
        --source-branch "$branch"
        --target-branch "$base"
        --title "$title"
        --description "$(cat "$out")"
    )
    (( _SHIP_DRAFT )) && args+=(--draft true)

    "${args[@]}" || {
        _ship_err "az repos pr create falhou."
        return 1
    }
}

ship_actions() {
    local title="$1" branch="$2" base="$3" provider="$4" out="$5"
    local answer upstream
    local -a args=()

    if ! (( _SHIP_DO_COMMIT || _SHIP_DO_PUSH || _SHIP_DO_PR )); then
        return 0
    fi

    if (( _SHIP_ERRORS > 0 )); then
        _ship_warn "Ações não executadas: o relatório contém erros."
        return 0
    fi

    if (( _SHIP_DRY_RUN )); then
        _ship_info "Dry-run: nenhuma ação será executada."
        if (( _SHIP_DO_COMMIT )); then
            _ship_print_action '  git add -A\n'
            _ship_print_action '  git commit -m %q\n' "$title"
        fi
        if (( _SHIP_DO_PUSH )); then
            if [[ -n "$branch" ]]; then
                _ship_print_action '  git push (se houver upstream) ou git push -u origin %q\n' "$branch"
            else
                _ship_print_action '  # push ignorado: branch indefinida\n'
            fi
        fi
        if (( _SHIP_DO_PR )); then
            case "$provider" in
                github)
                    _ship_print_action '  gh pr create --title %q --base %q --body-file %q' \
                        "$title" "$base" "$out"
                    (( _SHIP_DRAFT )) && _ship_print_action ' --draft'
                    _ship_print_action '\n'
                    ;;
                azure)
                    _ship_print_azure_pr_cmd "$title" "$branch" "$base" "$out"
                    ;;
                *)
                    _ship_print_action '  # PR ignorado: provider %q não suportado\n' "$provider"
                    ;;
            esac
        fi
        return 0
    fi

    if (( ! _SHIP_YES )); then
        if [[ ! -t 0 ]]; then
            _ship_err "Sem --yes e stdin não é um terminal; confirmação impossível."
            return 1
        fi
        read -r -p "Executar commit/push/PR? [s/N] " answer || return 130
        case "${answer,,}" in
            s|sim|y|yes) ;;
            *)
                _ship_warn "Operação cancelada."
                return 130
                ;;
        esac
    fi

    if (( _SHIP_DO_COMMIT )); then
        git add -A || {
            _ship_err "git add -A falhou."
            return 1
        }
        if git diff --cached --quiet; then
            _ship_warn "Nenhuma alteração staged após git add -A; commit ignorado."
        else
            git commit -m "$title" || {
                _ship_err "git commit falhou."
                return 1
            }
        fi
    fi

    if (( _SHIP_DO_PUSH )); then
        if [[ -z "$branch" ]]; then
            _ship_err "Branch atual indefinida; push impossível."
            return 1
        fi
        upstream="$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null)" || upstream=""
        if [[ -n "$upstream" ]]; then
            git push || {
                _ship_err "git push falhou."
                return 1
            }
        else
            git push -u origin "$branch" || {
                _ship_err "git push -u origin $branch falhou."
                return 1
            }
        fi
    fi

    if (( _SHIP_DO_PR )); then
        case "$provider" in
            github)
                if ! command -v gh >/dev/null 2>&1; then
                    _ship_err "gh não encontrado; instale o GitHub CLI para criar PR."
                    return 1
                fi
                args=(gh pr create --title "$title" --base "$base" --body-file "$out")
                (( _SHIP_DRAFT )) && args+=(--draft)
                "${args[@]}" || {
                    _ship_err "gh pr create falhou."
                    return 1
                }
                ;;
            azure)
                ship_pr_azure "$title" "$branch" "$base" "$out" || return 1
                ;;
            *)
                _ship_err "Provider '$provider' não suportado para PR."
                return 1
                ;;
        esac
    fi

    return 0
}

# ---------------------------------------------------------------------------
# Entrypoint
# ---------------------------------------------------------------------------

main() {
    local argc=$#
    local root branch base provider title actions_rc

    _ship_reset_state
    ship_parse_args "$@" || return 1

    if (( _SHIP_HELP )); then
        ship_header
        ship_help
        return 0
    fi

    if (( argc == 0 )); then
        ship_header
        ship_help
        return 0
    fi

    if (( _SHIP_JSON )) && ! command -v jq >/dev/null 2>&1; then
        _ship_err "--json exige jq, mas jq não foi encontrado."
        return 1
    fi

    if ! bytebabe_project_is_git; then
        _ship_err "O diretório atual não é um repositório Git."
        _ship_info "Rode 'git init' ou execute dentro de um repositório."
        return 1
    fi

    root="$(bytebabe_project_root)" || {
        _ship_err "Não foi possível determinar a raiz Git."
        return 1
    }
    cd "$root" || {
        _ship_err "Falha ao entrar em $root."
        return 1
    }

    branch="$(bytebabe_project_branch 2>/dev/null)" || branch=""
    base="${_SHIP_BASE:-}"
    if [[ -z "$base" ]]; then
        base="$(bytebabe_project_base_branch 2>/dev/null)" || base="main"
    fi
    provider="$(bytebabe_project_provider 2>/dev/null)" || provider="none"
    title="$(ship_detect_title "$branch")"

    if (( _SHIP_DO_PR )) && [[ -z "$branch" ]]; then
        _ship_err "PR exige uma branch atual (HEAD destacado detectado)."
        return 1
    fi

    ship_header
    _ship_info "Repo: $root"
    _ship_info "Branch: ${branch:-detached}  •  Base: $base  •  Provider: $provider"
    _ship_info "Título sugerido: $title"

    mapfile -t _SHIP_CHANGED < <(bytebabe_project_changed_files 2>/dev/null)
    _ship_info "Arquivos alterados: ${#_SHIP_CHANGED[@]}"

    if (( ! _SHIP_NO_SECRET_SCAN )); then
        _ship_info "Varrendo segredos e arquivos sensíveis..."
        ship_secret_scan || return 1
    else
        _ship_info "Varredura de segredos desativada (--no-secret-scan)."
    fi

    ship_run_checks || return 1

    ship_write_draft "$title" "$branch" "$base" "$provider" "$_SHIP_OUT" || return 1

    if (( _SHIP_JSON )); then
        ship_json_summary "$title" "$branch" "$base" "$provider" "$_SHIP_OUT" || return 1
    else
        ship_print_summary "$title" "$branch" "$base" "$provider" "$_SHIP_OUT"
    fi

    ship_actions "$title" "$branch" "$base" "$provider" "$_SHIP_OUT"
    actions_rc=$?
    if (( actions_rc != 0 )); then
        return "$actions_rc"
    fi

    if (( _SHIP_ERRORS > 0 )); then
        return 1
    fi
    return 0
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
