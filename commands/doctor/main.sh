#!/bin/bash

BASE_DIR="${BASE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)}"
source "${BASE_DIR}/lib/core/colors.sh"
source "${BASE_DIR}/lib/core/helpers.sh"
source "${BASE_DIR}/lib/core/project.sh"

# Diagnóstico do ambiente ByteBabe. Este arquivo apenas declara funções e
# constantes: não imprime, não pede input e não altera nada durante o source.

CHECK_IDS=()
CHECK_GROUPS=()
CHECK_STATUS=()
CHECK_MSG=()
CHECK_HINT=()

DOCTOR_OK=0
DOCTOR_WARN=0
DOCTOR_FAIL=0
DOCTOR_FIXED=0
DOCTOR_SKIPPED=0

DOCTOR_FIX=0
DOCTOR_JSON=0
DOCTOR_VERBOSE=0
DOCTOR_ONLY=()

_doctor_reset() {
    CHECK_IDS=()
    CHECK_GROUPS=()
    CHECK_STATUS=()
    CHECK_MSG=()
    CHECK_HINT=()
    DOCTOR_OK=0
    DOCTOR_WARN=0
    DOCTOR_FAIL=0
    DOCTOR_FIXED=0
    DOCTOR_SKIPPED=0
}

_doctor_add_check() {
    local id="$1" group="$2" status="$3" message="$4" hint="${5:-}"

    CHECK_IDS+=("$id")
    CHECK_GROUPS+=("$group")
    CHECK_STATUS+=("$status")
    CHECK_MSG+=("$message")
    CHECK_HINT+=("$hint")

    case "$status" in
        ok) DOCTOR_OK=$((DOCTOR_OK + 1)) ;;
        warn) DOCTOR_WARN=$((DOCTOR_WARN + 1)) ;;
        fail) DOCTOR_FAIL=$((DOCTOR_FAIL + 1)) ;;
        fixed) DOCTOR_FIXED=$((DOCTOR_FIXED + 1)) ;;
        skipped) DOCTOR_SKIPPED=$((DOCTOR_SKIPPED + 1)) ;;
    esac
}

_doctor_is_valid_group() {
    case "$1" in
        sistema|cli|git|projeto|docker|auth|portas|mcp) return 0 ;;
        *) return 1 ;;
    esac
}

_doctor_group_enabled() {
    local group="$1" selected
    (( ${#DOCTOR_ONLY[@]} == 0 )) && return 0
    for selected in "${DOCTOR_ONLY[@]}"; do
        [[ "$selected" == "$group" ]] && return 0
    done
    return 1
}

_doctor_mode() {
    stat -c '%a' "$1" 2>/dev/null || stat -f '%Lp' "$1" 2>/dev/null
}

_doctor_file_size() {
    stat -c '%s' "$1" 2>/dev/null || stat -f '%z' "$1" 2>/dev/null || printf '0'
}

_doctor_node_major() {
    local major
    command -v node >/dev/null 2>&1 || return 1
    major="$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null)" || return 1
    [[ "$major" =~ ^[0-9]+$ ]] || return 1
    printf '%s' "$major"
}

_doctor_try() {
    local timeout_secs="$1"
    shift
    if command -v timeout >/dev/null 2>&1; then
        timeout "$timeout_secs" "$@"
    else
        "$@"
    fi
}

_doctor_sanitize_url() {
    local url="$1"
    if [[ "$url" =~ ^([^:]+://)([^@/]+@)(.*)$ ]]; then
        printf '%s%s' "${BASH_REMATCH[1]}" "${BASH_REMATCH[3]}"
    else
        printf '%s' "$url"
    fi
}

_doctor_check_dir() {
    local dir="$1" id="$2" label="$3"
    local mode

    if [[ -d "$dir" ]]; then
        mode="$(_doctor_mode "$dir")"
        if [[ "$mode" == "700" ]]; then
            _doctor_add_check "$id" "cli" "ok" "${label} com modo 700"
            return 0
        fi
        if (( DOCTOR_FIX )); then
            if chmod 700 "$dir" 2>/dev/null; then
                _doctor_add_check "$id" "cli" "fixed" "${label} ajustado para modo 700 (era ${mode:-?})"
            else
                _doctor_add_check "$id" "cli" "fail" "${label} com modo ${mode:-?}; correção falhou" "Ajuste manualmente: chmod 700 $dir"
            fi
            return 0
        fi
        _doctor_add_check "$id" "cli" "warn" "${label} com modo ${mode:-?} (esperado 700)" "Rode com --fix ou: chmod 700 $dir"
        return 0
    fi

    if (( DOCTOR_FIX )); then
        if mkdir -p "$dir" 2>/dev/null && chmod 700 "$dir" 2>/dev/null; then
            _doctor_add_check "$id" "cli" "fixed" "${label} criado com modo 700"
        else
            _doctor_add_check "$id" "cli" "fail" "${label} ausente e não foi possível criar" "Crie manualmente: mkdir -p $dir && chmod 700 $dir"
        fi
        return 0
    fi
    _doctor_add_check "$id" "cli" "warn" "${label} ausente" "Rode com --fix ou: mkdir -p $dir && chmod 700 $dir"
}

_doctor_check_secret_file() {
    local file="$1" id="$2" label="$3" security="${4:-0}"
    local mode

    if [[ ! -f "$file" ]]; then
        _doctor_add_check "$id" "cli" "skipped" "${label} ausente"
        return 0
    fi

    mode="$(_doctor_mode "$file")"
    if [[ "$mode" == "600" ]]; then
        _doctor_add_check "$id" "cli" "ok" "${label} com modo 600"
        return 0
    fi

    if (( DOCTOR_FIX )); then
        if chmod 600 "$file" 2>/dev/null; then
            _doctor_add_check "$id" "cli" "fixed" "${label} ajustado para modo 600 (era ${mode:-?})"
        else
            _doctor_add_check "$id" "cli" "fail" "${label} com modo ${mode:-?}; correção falhou" "Ajuste manualmente: chmod 600 $file"
        fi
        return 0
    fi

    if (( security )); then
        _doctor_add_check "$id" "cli" "fail" "${label} com modo ${mode:-?} (esperado 600)" "Rode com --fix ou: chmod 600 $file"
    else
        _doctor_add_check "$id" "cli" "warn" "${label} com modo ${mode:-?} (esperado 600)" "Rode com --fix ou: chmod 600 $file"
    fi
}

doctor_check_sistema() {
    local -a missing=()
    local cmd major

    if (( BASH_VERSINFO[0] >= 5 )); then
        _doctor_add_check "sistema.bash" "sistema" "ok" "Bash ${BASH_VERSION%%(*}"
    else
        _doctor_add_check "sistema.bash" "sistema" "fail" "Bash ${BASH_VERSION%%(*} (mínimo 5)" "Instale Bash 5 ou superior"
    fi

    for cmd in git jq curl; do
        command -v "$cmd" >/dev/null 2>&1 || missing+=("$cmd")
    done
    if (( ${#missing[@]} == 0 )); then
        _doctor_add_check "sistema.comandos" "sistema" "ok" "Comandos essenciais presentes (git, jq, curl)"
    else
        _doctor_add_check "sistema.comandos" "sistema" "fail" "Comandos ausentes: ${missing[*]}" "Instale: ${missing[*]}"
    fi

    if command -v timeout >/dev/null 2>&1; then
        _doctor_add_check "sistema.timeout" "sistema" "ok" "timeout disponível"
    else
        _doctor_add_check "sistema.timeout" "sistema" "warn" "timeout ausente" "Instale coreutils para limitar comandos externos"
    fi

    if command -v node >/dev/null 2>&1; then
        major="$(_doctor_node_major || true)"
        if [[ -z "$major" ]]; then
            _doctor_add_check "sistema.node" "sistema" "warn" "Node.js presente, mas versão não pôde ser lida" "Verifique: node --version"
        elif (( major >= 18 )); then
            _doctor_add_check "sistema.node" "sistema" "ok" "Node.js $(node --version 2>/dev/null)"
        elif [[ -f "$BASE_DIR/mcp/src/index.js" || -f "$BASE_DIR/mcp/src/catalog.js" ]]; then
            _doctor_add_check "sistema.node" "sistema" "fail" "Node.js $(node --version 2>/dev/null) abaixo de 18 (MCP exige 18+)" "Atualize Node.js para 18 ou superior"
        else
            _doctor_add_check "sistema.node" "sistema" "warn" "Node.js $(node --version 2>/dev/null) abaixo de 18" "Atualize Node.js para 18 ou superior"
        fi
    else
        _doctor_add_check "sistema.node" "sistema" "warn" "Node.js ausente" "Instale Node.js 18+ para recursos Node/MCP"
    fi

    if command -v npm >/dev/null 2>&1; then
        _doctor_add_check "sistema.npm" "sistema" "ok" "npm $(npm --version 2>/dev/null)"
    else
        _doctor_add_check "sistema.npm" "sistema" "warn" "npm ausente" "Instale npm junto com Node.js"
    fi
}

doctor_check_cli() {
    local config_dir cache_dir
    config_dir="${XDG_CONFIG_HOME:-$HOME/.config}/bytebabe"
    cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/bytebabe"

    if [[ -f "$BASE_DIR/bin/bytebabe" ]]; then
        if [[ -x "$BASE_DIR/bin/bytebabe" ]]; then
            _doctor_add_check "cli.binario" "cli" "ok" "bin/bytebabe presente e executável"
        else
            _doctor_add_check "cli.binario" "cli" "fail" "bin/bytebabe sem permissão de execução" "Rode: chmod +x $BASE_DIR/bin/bytebabe"
        fi
    else
        _doctor_add_check "cli.binario" "cli" "fail" "bin/bytebabe ausente" "Reinstale o ByteBabe"
    fi

    if [[ -d "$BASE_DIR/lib/core" ]]; then
        _doctor_add_check "cli.lib_core" "cli" "ok" "lib/core presente"
    else
        _doctor_add_check "cli.lib_core" "cli" "fail" "lib/core ausente" "Reinstale o ByteBabe"
    fi

    _doctor_check_dir "$config_dir" "cli.config_dir" "Diretório de config"
    _doctor_check_dir "$cache_dir" "cli.cache_dir" "Diretório de cache"

    _doctor_check_secret_file "$config_dir/azure.json" "cli.azure_json" "azure.json" 1
    _doctor_check_secret_file "$config_dir/whim.json" "cli.whim_json" "whim.json" 1

    if [[ -d "$config_dir" ]]; then
        local -a bad_files=()
        local file base mode
        while IFS= read -r -d '' file; do
            base="$(basename "$file")"
            case "$base" in
                azure.json|whim.json) continue ;;
            esac
            mode="$(_doctor_mode "$file")"
            [[ "$mode" == "600" ]] || bad_files+=("$base")
        done < <(find "$config_dir" -maxdepth 1 -type f -print0 2>/dev/null)

        if (( ${#bad_files[@]} == 0 )); then
            _doctor_add_check "cli.config_files" "cli" "ok" "Demais arquivos de config com modo seguro (600)"
        elif (( DOCTOR_FIX )); then
            local -a failed=()
            for base in "${bad_files[@]}"; do
                chmod 600 "$config_dir/$base" 2>/dev/null || failed+=("$base")
            done
            if (( ${#failed[@]} == 0 )); then
                _doctor_add_check "cli.config_files" "cli" "fixed" "${#bad_files[@]} arquivo(s) de config ajustado(s) para 600"
            else
                _doctor_add_check "cli.config_files" "cli" "fail" "Falha ao ajustar: ${failed[*]}" "Ajuste manualmente com chmod 600 em $config_dir"
            fi
        else
            _doctor_add_check "cli.config_files" "cli" "warn" "Arquivos de config com modo inseguro: ${bad_files[*]}" "Rode com --fix ou: chmod 600 $config_dir/<arquivo>"
        fi

        local -a temp_files=()
        while IFS= read -r -d '' file; do
            temp_files+=("$(basename "$file")")
        done < <(find "$config_dir" -maxdepth 1 -type f \( -name '*.tmp' -o -name '*.lock' -o -name '*.swp' -o -name '.*.swp' \) -print0 2>/dev/null)

        if (( ${#temp_files[@]} == 0 )); then
            _doctor_add_check "cli.temp_files" "cli" "ok" "Nenhum arquivo temporário/lock obsoleto na config"
        else
            _doctor_add_check "cli.temp_files" "cli" "warn" "Temporários/locks obsoletos: ${temp_files[*]}" "Revise e remova manualmente em $config_dir"
        fi
    else
        _doctor_add_check "cli.config_files" "cli" "skipped" "Diretório de config ausente"
        _doctor_add_check "cli.temp_files" "cli" "skipped" "Diretório de config ausente"
    fi
}

_doctor_gitignore_has() {
    local file="$1" pattern="$2"
    grep -Eq -- "$pattern" "$file" 2>/dev/null
}

doctor_check_git() {
    local root name email url branch status conflicts base gitignore
    local -a missing=()

    if ! bytebabe_project_is_git; then
        _doctor_add_check "git.repo" "git" "skipped" "Diretório atual não é um repositório Git"
        return 0
    fi

    root="$(bytebabe_project_root)"
    _doctor_add_check "git.repo" "git" "ok" "Repositório Git detectado"

    name="$(git -C "$root" config --get user.name 2>/dev/null)"
    email="$(git -C "$root" config --get user.email 2>/dev/null)"
    [[ -n "$name" ]] || missing+=("user.name")
    [[ -n "$email" ]] || missing+=("user.email")
    if (( ${#missing[@]} == 0 )); then
        _doctor_add_check "git.identity" "git" "ok" "Identidade configurada (${name} <${email}>)"
    else
        _doctor_add_check "git.identity" "git" "fail" "Git sem ${missing[*]}" "Configure com git config --global ${missing[0]} <valor>"
    fi

    if url="$(bytebabe_project_remote_url 2>/dev/null)"; then
        _doctor_add_check "git.remote" "git" "ok" "Remote origin: $(_doctor_sanitize_url "$url")"
    else
        _doctor_add_check "git.remote" "git" "warn" "Remote origin ausente" "Rode: git remote add origin <url>"
    fi

    branch="$(bytebabe_project_branch 2>/dev/null)"
    if [[ -z "$branch" ]]; then
        _doctor_add_check "git.branch" "git" "warn" "HEAD destacado (detached HEAD)" "Rode: git checkout <branch>"
    else
        _doctor_add_check "git.branch" "git" "ok" "Branch atual: $branch"
    fi

    if bytebabe_project_is_dirty; then
        _doctor_add_check "git.status" "git" "warn" "Working tree com alterações não commitadas" "Revise com git status antes de commitar"
    else
        _doctor_add_check "git.status" "git" "ok" "Working tree limpo"
    fi

    status="$(bytebabe_project_status 2>/dev/null)"
    conflicts=0
    while IFS= read -r line; do
        [[ -n "$line" ]] || continue
        case "${line:0:2}" in
            UU|AA|DD|AU|UA|DU|UD) conflicts=$((conflicts + 1)) ;;
        esac
    done <<<"$status"
    if (( conflicts > 0 )); then
        _doctor_add_check "git.conflitos" "git" "fail" "$conflicts arquivo(s) com conflito não resolvido" "Resolva os conflitos e rode git add"
    else
        _doctor_add_check "git.conflitos" "git" "ok" "Nenhum conflito não resolvido"
    fi

    if base="$(bytebabe_project_base_branch 2>/dev/null)" && [[ -n "$base" ]]; then
        _doctor_add_check "git.base" "git" "ok" "Branch base detectada: $base"
    else
        _doctor_add_check "git.base" "git" "warn" "Branch base não detectável" "Defina origin/HEAD ou crie main/master/develop"
    fi

    gitignore="$root/.gitignore"
    if [[ ! -f "$gitignore" ]]; then
        _doctor_add_check "git.gitignore" "git" "warn" ".gitignore ausente" "Crie um .gitignore no repositório"
    else
        local -a uncovered=()
        _doctor_gitignore_has "$gitignore" '(^|/)\.env($|[[:space:]])' || uncovered+=(".env")
        if [[ -f "$root/package.json" ]]; then
            _doctor_gitignore_has "$gitignore" '(^|/)node_modules/?([[:space:]]|$)' || uncovered+=("node_modules/")
            _doctor_gitignore_has "$gitignore" '(^|/)dist/?([[:space:]]|$)' || uncovered+=("dist/")
            _doctor_gitignore_has "$gitignore" '(^|/)coverage/?([[:space:]]|$)' || uncovered+=("coverage/")
        fi
        if (( ${#uncovered[@]} == 0 )); then
            _doctor_add_check "git.gitignore" "git" "ok" ".gitignore cobre os padrões esperados"
        else
            _doctor_add_check "git.gitignore" "git" "warn" ".gitignore não cobre: ${uncovered[*]}" "Adicione os padrões ao .gitignore"
        fi
    fi
}

doctor_check_projeto() {
    local root stack pm lock checks compose
    root="$(bytebabe_project_base)"

    stack="$(bytebabe_project_stack)"
    if [[ "$stack" == "unknown" ]]; then
        _doctor_add_check "projeto.stack" "projeto" "warn" "Stack não detectada" "Adicione um manifesto (package.json, pyproject.toml, go.mod...)"
    else
        _doctor_add_check "projeto.stack" "projeto" "ok" "Stack detectada: $stack"
    fi

    if [[ -f "$root/package.json" ]]; then
        pm="$(bytebabe_project_node_pm "$root")"
        case "$pm" in
            npm) lock="package-lock.json" ;;
            pnpm) lock="pnpm-lock.yaml" ;;
            yarn) lock="yarn.lock" ;;
            bun) lock="bun.lock" ;;
            *) lock="package-lock.json" ;;
        esac
        if [[ -f "$root/$lock" ]]; then
            _doctor_add_check "projeto.lockfile" "projeto" "ok" "Package manager $pm com lockfile ($lock)"
        else
            _doctor_add_check "projeto.lockfile" "projeto" "warn" "package.json sem lockfile ($lock)" "Rode: $pm install para gerar o lockfile"
        fi
    else
        _doctor_add_check "projeto.lockfile" "projeto" "skipped" "package.json ausente"
    fi

    checks="$(bytebabe_project_checks 2>/dev/null)"
    if [[ -n "$checks" ]]; then
        local -a labels=()
        local line
        while IFS= read -r line; do
            [[ -n "$line" ]] && labels+=("${line%%$'\t'*}")
        done <<<"$checks"
        _doctor_add_check "projeto.scripts" "projeto" "ok" "Scripts de verificação: ${labels[*]}"
    else
        _doctor_add_check "projeto.scripts" "projeto" "warn" "Nenhum script de lint/test/build detectado" "Adicione scripts ao package.json ou testes ao projeto"
    fi

    if [[ -f "$root/package.json" ]]; then
        if [[ -d "$root/node_modules" ]]; then
            _doctor_add_check "projeto.node_modules" "projeto" "ok" "node_modules presente"
        else
            _doctor_add_check "projeto.node_modules" "projeto" "warn" "node_modules ausente" "Rode: $(bytebabe_project_node_pm "$root") install"
        fi
    else
        _doctor_add_check "projeto.node_modules" "projeto" "skipped" "package.json ausente"
    fi

    local gitignore="$root/.gitignore"
    if [[ -f "$root/.env" ]]; then
        if [[ -f "$gitignore" ]] && _doctor_gitignore_has "$gitignore" '(^|/)\.env($|[[:space:]])'; then
            _doctor_add_check "projeto.env_gitignore" "projeto" "ok" ".env presente e ignorado pelo Git"
        else
            _doctor_add_check "projeto.env_gitignore" "projeto" "fail" ".env presente sem cobertura no .gitignore" "Adicione .env ao .gitignore e remova do índice se rastreado"
        fi
    else
        _doctor_add_check "projeto.env_gitignore" "projeto" "skipped" ".env ausente"
    fi

    if [[ -f "$root/.env.example" ]]; then
        _doctor_add_check "projeto.env_example" "projeto" "ok" ".env.example presente"
    elif [[ -f "$root/.env" ]]; then
        _doctor_add_check "projeto.env_example" "projeto" "warn" ".env.example ausente" "Crie um .env.example sem segredos"
    else
        _doctor_add_check "projeto.env_example" "projeto" "skipped" ".env ausente"
    fi

    compose=""
    for candidate in docker-compose.yml docker-compose.yaml compose.yaml compose.yml; do
        if [[ -f "$root/$candidate" ]]; then
            compose="$candidate"
            break
        fi
    done
    if [[ -n "$compose" ]]; then
        _doctor_add_check "projeto.compose" "projeto" "ok" "Compose detectado: $compose"
    else
        _doctor_add_check "projeto.compose" "projeto" "skipped" "Nenhum docker-compose/compose encontrado"
    fi

    if bytebabe_project_is_git; then
        local -a big=()
        local file size
        while IFS= read -r -d '' file; do
            size="$(_doctor_file_size "$root/$file")"
            if [[ "$size" =~ ^[0-9]+$ ]] && (( size > 5242880 )); then
                big+=("$file")
            fi
        done < <(git -C "$root" ls-files -z 2>/dev/null)

        if (( ${#big[@]} == 0 )); then
            _doctor_add_check "projeto.arquivos_grandes" "projeto" "ok" "Nenhum arquivo rastreado acima de 5MB"
        else
            local sample
            sample="$(printf '%s, ' "${big[@]:0:5}")"
            sample="${sample%, }"
            _doctor_add_check "projeto.arquivos_grandes" "projeto" "warn" "${#big[@]} arquivo(s) rastreado(s) acima de 5MB: $sample" "Considere Git LFS ou remover do índice"
        fi
    else
        _doctor_add_check "projeto.arquivos_grandes" "projeto" "skipped" "Fora de um repositório Git"
    fi
}

doctor_check_docker() {
    if ! command -v docker >/dev/null 2>&1; then
        _doctor_add_check "docker.cli" "docker" "skipped" "Docker não instalado"
        return 0
    fi

    _doctor_add_check "docker.cli" "docker" "ok" "Docker CLI presente"

    if _doctor_try 5 docker info >/dev/null 2>&1; then
        _doctor_add_check "docker.daemon" "docker" "ok" "Daemon do Docker respondendo"
    else
        _doctor_add_check "docker.daemon" "docker" "warn" "Daemon do Docker não responde" "Inicie o Docker e verifique suas permissões"
    fi

    if _doctor_try 5 docker compose version >/dev/null 2>&1; then
        _doctor_add_check "docker.compose" "docker" "ok" "docker compose disponível"
    else
        _doctor_add_check "docker.compose" "docker" "warn" "docker compose indisponível" "Instale o plugin Docker Compose v2"
    fi
}

doctor_check_auth() {
    local provider
    provider="$(bytebabe_project_provider 2>/dev/null || printf 'none')"

    if command -v gh >/dev/null 2>&1; then
        if _doctor_try 10 gh auth status >/dev/null 2>&1; then
            _doctor_add_check "auth.gh" "auth" "ok" "GitHub CLI autenticado"
        else
            _doctor_add_check "auth.gh" "auth" "warn" "GitHub CLI não autenticado" "Rode: gh auth login"
        fi
    elif [[ "$provider" == "github" ]]; then
        _doctor_add_check "auth.gh" "auth" "warn" "CLI gh ausente para repositório GitHub" "Instale o GitHub CLI e rode gh auth login"
    else
        _doctor_add_check "auth.gh" "auth" "skipped" "GitHub CLI não instalado"
    fi

    if command -v az >/dev/null 2>&1; then
        if _doctor_try 15 az account show >/dev/null 2>&1; then
            _doctor_add_check "auth.az" "auth" "ok" "Azure CLI com sessão ativa"
        else
            _doctor_add_check "auth.az" "auth" "warn" "Azure CLI sem sessão ativa" "Rode: az login"
        fi

        if _doctor_try 15 az extension show --name azure-devops >/dev/null 2>&1; then
            _doctor_add_check "auth.az_devops" "auth" "ok" "Extensão azure-devops instalada"
        else
            _doctor_add_check "auth.az_devops" "auth" "warn" "Extensão azure-devops ausente" "Rode: az extension add --name azure-devops"
        fi
    else
        if [[ "$provider" == "azure" ]]; then
            _doctor_add_check "auth.az" "auth" "warn" "CLI az ausente para repositório Azure" "Instale o Azure CLI (bytebabe azure install)"
        else
            _doctor_add_check "auth.az" "auth" "skipped" "Azure CLI não instalado"
        fi
        _doctor_add_check "auth.az_devops" "auth" "skipped" "Azure CLI não instalado"
    fi
}

_doctor_port_owner() {
    local port="$1" line name pid

    if command -v ss >/dev/null 2>&1; then
        line="$(ss -ltnp 2>/dev/null | awk -v p=":${port}" 'NR > 1 && $4 ~ (p "$") { print; exit }')"
        if [[ -n "$line" ]]; then
            name="$(grep -o '"[^"]*"' <<<"$line" | head -n1 | tr -d '"')"
            pid="$(grep -o 'pid=[0-9]*' <<<"$line" | head -n1)"
            if [[ -n "$name" && -n "$pid" ]]; then
                printf '%s (%s)' "$name" "$pid"
            elif [[ -n "$name" ]]; then
                printf '%s' "$name"
            else
                printf 'processo desconhecido'
            fi
        fi
        return 0
    fi

    if command -v lsof >/dev/null 2>&1; then
        line="$(lsof -nP -iTCP:"${port}" -sTCP:LISTEN 2>/dev/null | sed -n '2p')"
        if [[ -n "$line" ]]; then
            name="$(awk '{ print $1 }' <<<"$line")"
            pid="$(awk '{ print $2 }' <<<"$line")"
            printf '%s (pid=%s)' "$name" "$pid"
        fi
    fi
}

doctor_check_portas() {
    local port owner

    if ! command -v ss >/dev/null 2>&1 && ! command -v lsof >/dev/null 2>&1; then
        _doctor_add_check "portas.ferramenta" "portas" "skipped" "Nem ss nem lsof disponíveis"
        return 0
    fi

    for port in 3000 5173 8000 8080 5432 6379; do
        owner="$(_doctor_port_owner "$port")"
        if [[ -n "$owner" ]]; then
            _doctor_add_check "portas.${port}" "portas" "warn" "Porta ${port} em uso por ${owner}" "Confirme se é o serviço esperado"
        else
            _doctor_add_check "portas.${port}" "portas" "ok" "Porta ${port} livre"
        fi
    done
}

doctor_check_mcp() {
    local sdk catalog major mcp_files=0

    sdk="$BASE_DIR/mcp/node_modules/@modelcontextprotocol/sdk"
    catalog="$BASE_DIR/mcp/src/catalog.js"

    if [[ -d "$sdk" ]]; then
        _doctor_add_check "mcp.sdk" "mcp" "ok" "SDK MCP presente"
    else
        _doctor_add_check "mcp.sdk" "mcp" "warn" "SDK MCP ausente" "Rode: cd $BASE_DIR/mcp && npm install"
    fi

    if [[ -f "$catalog" ]]; then
        _doctor_add_check "mcp.catalog" "mcp" "ok" "mcp/src/catalog.js presente"
    else
        _doctor_add_check "mcp.catalog" "mcp" "warn" "mcp/src/catalog.js ausente" "Restaure o arquivo do repositório"
    fi

    [[ -f "$BASE_DIR/mcp/src/index.js" || -f "$catalog" ]] && mcp_files=1

    if (( ! mcp_files )); then
        _doctor_add_check "mcp.node" "mcp" "skipped" "Arquivos MCP não encontrados"
        return 0
    fi

    if command -v node >/dev/null 2>&1; then
        major="$(_doctor_node_major || true)"
        if [[ -z "$major" ]]; then
            _doctor_add_check "mcp.node" "mcp" "fail" "Node.js presente, mas versão ilegível; MCP exige 18+" "Verifique: node --version"
        elif (( major < 18 )); then
            _doctor_add_check "mcp.node" "mcp" "fail" "Node.js $major abaixo de 18; MCP exige 18+" "Atualize Node.js para 18 ou superior"
        else
            _doctor_add_check "mcp.node" "mcp" "ok" "Node.js $major compatível com MCP"
        fi
    else
        _doctor_add_check "mcp.node" "mcp" "fail" "Node.js ausente; MCP exige 18+" "Instale Node.js 18 ou superior"
    fi
}

_doctor_run() {
    local group
    for group in sistema cli git projeto docker auth portas mcp; do
        _doctor_group_enabled "$group" || continue
        "doctor_check_${group}"
    done
}

doctor_show_header() {
    echo -e "${CYBER_PINK}╔════════════════════════════════════════════════════╗${RESET}"
    echo -e "${CYBER_PINK}║${CYBER_CYAN}   ⚡ BYTEBABE DOCTOR — DIAGNÓSTICO DO AMBIENTE ⚡   ${CYBER_PINK}║${RESET}"
    echo -e "${CYBER_PINK}╚════════════════════════════════════════════════════╝${RESET}"
}

doctor_render_summary() {
    printf '  %bResumo%b  ' "$CYBER_WHITE" "$RESET"
    printf '%bok %d%b  %bwarn %d%b  %bfail %d%b  %bfixed %d%b  %bskipped %d%b\n' \
        "$CYBER_GREEN" "$DOCTOR_OK" "$RESET" \
        "$CYBER_YELLOW" "$DOCTOR_WARN" "$RESET" \
        "$CYBER_RED" "$DOCTOR_FAIL" "$RESET" \
        "$CYBER_CYAN" "$DOCTOR_FIXED" "$RESET" \
        "$CYBER_GRAY" "$DOCTOR_SKIPPED" "$RESET"
}

doctor_render_hints() {
    local group i header_done
    for group in sistema cli git projeto docker auth portas mcp; do
        header_done=0
        for i in "${!CHECK_IDS[@]}"; do
            [[ "${CHECK_GROUPS[$i]}" == "$group" ]] || continue
            [[ -n "${CHECK_HINT[$i]}" ]] || continue
            if (( ! header_done )); then
                echo ""
                echo -e "${CYBER_YELLOW}Dicas — ${group}${RESET}"
                header_done=1
            fi
            printf '  %b%s%b: %s\n' "$CYBER_GRAY" "${CHECK_IDS[$i]}" "$RESET" "${CHECK_HINT[$i]}"
        done
    done
}

doctor_render_text() {
    local i icon color

    doctor_show_header
    echo ""
    for i in "${!CHECK_IDS[@]}"; do
        case "${CHECK_STATUS[$i]}" in
            ok) color="$CYBER_GREEN"; icon="✓" ;;
            warn) color="$CYBER_YELLOW"; icon="⚠" ;;
            fail) color="$CYBER_RED"; icon="✗" ;;
            fixed) color="$CYBER_CYAN"; icon="✚" ;;
            skipped) color="$CYBER_GRAY"; icon="⊘" ;;
            *) color="$CYBER_GRAY"; icon="?" ;;
        esac
        if (( DOCTOR_VERBOSE )); then
            printf '  %b%s%b %b%-30s%b %s %b[%s]%b\n' \
                "$color" "$icon" "$RESET" "$CYBER_GRAY" "${CHECK_IDS[$i]}" "$RESET" \
                "${CHECK_MSG[$i]}" "$CYBER_GRAY" "${CHECK_GROUPS[$i]}" "$RESET"
        else
            printf '  %b%s%b %s %b[%s]%b\n' \
                "$color" "$icon" "$RESET" "${CHECK_MSG[$i]}" \
                "$CYBER_GRAY" "${CHECK_GROUPS[$i]}" "$RESET"
        fi
    done
    echo ""
    doctor_render_summary
    doctor_render_hints
}

doctor_emit_json() {
    local checks_json i
    local -a objs=()

    for i in "${!CHECK_IDS[@]}"; do
        objs+=("$(jq -nc \
            --arg id "${CHECK_IDS[$i]}" \
            --arg group "${CHECK_GROUPS[$i]}" \
            --arg status "${CHECK_STATUS[$i]}" \
            --arg message "${CHECK_MSG[$i]}" \
            --arg hint "${CHECK_HINT[$i]}" \
            '{id: $id, group: $group, status: $status, message: $message, hint: $hint}')")
    done

    if (( ${#objs[@]} == 0 )); then
        checks_json='[]'
    else
        checks_json="$(printf '%s\n' "${objs[@]}" | jq -s '.')"
    fi

    jq -n \
        --argjson ok "$DOCTOR_OK" \
        --argjson warn "$DOCTOR_WARN" \
        --argjson fail "$DOCTOR_FAIL" \
        --argjson fixed "$DOCTOR_FIXED" \
        --argjson skipped "$DOCTOR_SKIPPED" \
        --argjson checks "$checks_json" \
        '{summary: {ok: $ok, warn: $warn, fail: $fail, fixed: $fixed, skipped: $skipped}, checks: $checks}'
}

doctor_usage() {
    echo -e "${CYBER_CYAN}Uso: bytebabe doctor [opções]${RESET}"
    echo ""
    echo -e "${CYBER_YELLOW}Opções:${RESET}"
    echo -e "  ${CYBER_GREEN}--fix${RESET}            Aplica apenas correções seguras e idempotentes"
    echo -e "  ${CYBER_GREEN}--json${RESET}           Saída JSON estruturada (requer jq)"
    echo -e "  ${CYBER_GREEN}--only <grupo>${RESET}   Executa só um grupo (repetível)"
    echo -e "  ${CYBER_GREEN}--verbose${RESET}        Mostra ids e detalhes dos checks"
    echo -e "  ${CYBER_GREEN}-h, --help${RESET}       Exibe esta ajuda"
    echo ""
    echo -e "${CYBER_YELLOW}Grupos:${RESET}"
    echo -e "  ${CYBER_GREEN}sistema${RESET}  Bash, comandos essenciais, Node e npm"
    echo -e "  ${CYBER_GREEN}cli${RESET}      Binário, lib/core, config/cache e permissões"
    echo -e "  ${CYBER_GREEN}git${RESET}      Identidade, remote, branch, status e .gitignore"
    echo -e "  ${CYBER_GREEN}projeto${RESET}  Stack, lockfile, scripts, .env e arquivos grandes"
    echo -e "  ${CYBER_GREEN}docker${RESET}   CLI, daemon e docker compose"
    echo -e "  ${CYBER_GREEN}auth${RESET}     gh, az e extensão azure-devops"
    echo -e "  ${CYBER_GREEN}portas${RESET}   Portas de desenvolvimento em uso"
    echo -e "  ${CYBER_GREEN}mcp${RESET}      SDK, catálogo e versão do Node para MCP"
    echo ""
    echo -e "${CYBER_YELLOW}Correções seguras (--fix):${RESET}"
    echo -e "  ${CYBER_GRAY}Cria config/cache com modo 700 e ajusta arquivos de config para 600.${RESET}"
    echo -e "  ${CYBER_GRAY}Não instala pacotes, não altera git, não apaga arquivos e não roda docker.${RESET}"
    echo ""
    echo -e "${CYBER_YELLOW}Saída:${RESET} 0 sem falhas; 1 se houver fail após as tentativas de correção"
}

main() {
    local fix=0 json=0 verbose=0
    local -a only=()
    local group

    while (( $# > 0 )); do
        case "$1" in
            --fix)
                fix=1
                shift
                ;;
            --json)
                json=1
                shift
                ;;
            --verbose)
                verbose=1
                shift
                ;;
            --only)
                if (( $# < 2 )) || [[ -z "${2:-}" ]]; then
                    echo -e "${CYBER_RED}✗ --only exige um grupo.${RESET}" >&2
                    return 1
                fi
                only+=("$2")
                shift 2
                ;;
            --only=*)
                only+=("${1#*=}")
                shift
                ;;
            -h|--help)
                doctor_usage
                return 0
                ;;
            *)
                echo -e "${CYBER_RED}✗ Opção inválida: $1${RESET}" >&2
                doctor_usage
                return 1
                ;;
        esac
    done

    for group in "${only[@]}"; do
        if ! _doctor_is_valid_group "$group"; then
            echo -e "${CYBER_RED}✗ Grupo inválido: ${group}${RESET}" >&2
            echo -e "${CYBER_GRAY}Grupos válidos: sistema, cli, git, projeto, docker, auth, portas, mcp${RESET}" >&2
            return 1
        fi
    done

    if (( json )) && ! command -v jq >/dev/null 2>&1; then
        echo -e "${CYBER_RED}✗ --json requer jq. Instale jq e tente novamente.${RESET}" >&2
        return 1
    fi

    _doctor_reset
    DOCTOR_FIX=$fix
    DOCTOR_JSON=$json
    DOCTOR_VERBOSE=$verbose
    DOCTOR_ONLY=("${only[@]}")

    _doctor_run

    if (( json )); then
        doctor_emit_json
    else
        doctor_render_text
    fi

    if (( DOCTOR_FAIL > 0 )); then
        return 1
    fi
    return 0
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    main "$@"
fi
