#!/bin/bash

# Detecção de projeto, stack e checks do repositório atual.
# Este arquivo apenas declara funções: não imprime saída, não pede input e não
# altera o diretório durante o source.

if [[ -n "${_BYTEBABE_CORE_PROJECT_LOADED:-}" ]]; then
    return 0
fi
_BYTEBABE_CORE_PROJECT_LOADED=1

# Raiz do repositório Git atual.
bytebabe_project_root() {
    local root
    root="$(git rev-parse --show-toplevel 2>/dev/null)" || return 1
    [[ -n "$root" ]] || return 1
    printf '%s\n' "$root"
}

# Retorna 0 quando o diretório atual está dentro de um repositório Git.
bytebabe_project_is_git() {
    bytebabe_project_root >/dev/null 2>&1
}

# Diretório base do projeto: raiz Git ou diretório atual.
bytebabe_project_base() {
    bytebabe_project_root 2>/dev/null || printf '%s\n' "${PWD}"
}

# Branch atual (vazia em detached HEAD).
bytebabe_project_branch() {
    local root
    root="$(bytebabe_project_root)" || return 1
    git -C "$root" branch --show-current 2>/dev/null
}

# URL do remote origin.
bytebabe_project_remote_url() {
    local root url
    root="$(bytebabe_project_root)" || return 1
    url="$(git -C "$root" remote get-url origin 2>/dev/null)" || return 1
    [[ -n "$url" ]] || return 1
    printf '%s\n' "$url"
}

# Provedor do remote: github, azure, unknown ou none.
bytebabe_project_provider() {
    local url
    url="$(bytebabe_project_remote_url 2>/dev/null)" || {
        printf 'none\n'
        return 0
    }
    case "$url" in
        *github.com*) printf 'github\n' ;;
        *dev.azure.com*|*visualstudio.com*) printf 'azure\n' ;;
        *) printf 'unknown\n' ;;
    esac
}

# Branch base provável (origin/HEAD, main, master ou develop).
bytebabe_project_base_branch() {
    local root branch candidate
    root="$(bytebabe_project_root)" || return 1

    branch="$(git -C "$root" symbolic-ref --quiet --short refs/remotes/origin/HEAD 2>/dev/null)" || branch=""
    if [[ -n "$branch" ]]; then
        printf '%s\n' "${branch#origin/}"
        return 0
    fi

    for candidate in main master develop; do
        if git -C "$root" show-ref --verify --quiet "refs/remotes/origin/$candidate"; then
            printf '%s\n' "$candidate"
            return 0
        fi
        if git -C "$root" show-ref --verify --quiet "refs/heads/$candidate"; then
            printf '%s\n' "$candidate"
            return 0
        fi
    done
    return 1
}

# Lista de stacks detectadas, separadas por espaço.
bytebabe_project_stack() {
    local root
    root="$(bytebabe_project_base)"
    local -a stacks=()

    [[ -f "$root/package.json" ]] && stacks+=("node")
    [[ -f "$root/pyproject.toml" || -f "$root/requirements.txt" || -f "$root/setup.py" ]] && stacks+=("python")
    [[ -f "$root/go.mod" ]] && stacks+=("go")
    [[ -f "$root/Cargo.toml" ]] && stacks+=("rust")
    [[ -f "$root/pom.xml" || -f "$root/build.gradle" || -f "$root/build.gradle.kts" ]] && stacks+=("java")
    [[ -f "$root/composer.json" ]] && stacks+=("php")
    [[ -f "$root/Gemfile" ]] && stacks+=("ruby")
    [[ -f "$root/mix.exs" ]] && stacks+=("elixir")
    [[ -f "$root/deno.json" || -f "$root/deno.jsonc" ]] && stacks+=("deno")

    if (( ${#stacks[@]} == 0 )); then
        printf 'unknown\n'
    else
        printf '%s\n' "${stacks[*]}"
    fi
}

# Gerenciador de pacotes Node inferido pelos lockfiles (fallback: npm).
bytebabe_project_node_pm() {
    local root="${1:-}"
    [[ -n "$root" ]] || root="$(bytebabe_project_base)"

    if [[ -f "$root/pnpm-lock.yaml" ]]; then
        printf 'pnpm\n'
    elif [[ -f "$root/yarn.lock" ]]; then
        printf 'yarn\n'
    elif [[ -f "$root/bun.lockb" || -f "$root/bun.lock" ]]; then
        printf 'bun\n'
    else
        printf 'npm\n'
    fi
}

# true quando o package.json declara o script informado.
_bytebabe_project_has_node_script() {
    local root=$1 script=$2
    [[ -f "$root/package.json" ]] || return 1
    if command -v jq >/dev/null 2>&1; then
        jq -e --arg s "$script" '.scripts[$s] != null' "$root/package.json" >/dev/null 2>&1
        return $?
    fi
    grep -Eq "\"${script}\"[[:space:]]*:" "$root/package.json" 2>/dev/null
}

# Emite o primeiro script Node encontrado entre os nomes informados.
_bytebabe_project_emit_node_check() {
    local root=$1 label=$2
    shift 2
    local script pm
    pm="$(bytebabe_project_node_pm "$root")"
    for script in "$@"; do
        if _bytebabe_project_has_node_script "$root" "$script"; then
            printf '%s\t%s run %s\n' "$label" "$pm" "$script"
            return 0
        fi
    done
    return 1
}

# Emite checks automáticos no formato "nome<TAB>comando".
bytebabe_project_checks() {
    local root
    root="$(bytebabe_project_base)"

    if [[ -f "$root/package.json" ]]; then
        _bytebabe_project_emit_node_check "$root" "node:lint" lint eslint "lint:check" || true
        _bytebabe_project_emit_node_check "$root" "node:typecheck" typecheck type-check check || true
        _bytebabe_project_emit_node_check "$root" "node:test" test test:unit || true
        _bytebabe_project_emit_node_check "$root" "node:build" build || true
    fi

    if [[ -f "$root/pyproject.toml" || -f "$root/requirements.txt" || -f "$root/setup.py" ]]; then
        if [[ -d "$root/tests" || -f "$root/pytest.ini" ]] || grep -Eq '^\[tool\.pytest|^\[pytest\]' "$root/pyproject.toml" 2>/dev/null; then
            printf 'python:test\tpython3 -m pytest -q\n'
        fi
    fi

    [[ -f "$root/go.mod" ]] && printf 'go:test\tgo test ./...\n'
    [[ -f "$root/Cargo.toml" ]] && printf 'rust:test\tcargo test\n'

    if [[ -f "$root/pom.xml" ]]; then
        printf 'java:test\tmvn -q test\n'
    elif [[ -x "$root/gradlew" ]]; then
        printf 'java:test\t./gradlew test\n'
    elif [[ -f "$root/build.gradle" || -f "$root/build.gradle.kts" ]]; then
        printf 'java:test\tgradle test\n'
    fi

    if [[ -f "$root/composer.json" ]] && grep -Eq '"test"[[:space:]]*:' "$root/composer.json" 2>/dev/null; then
        printf 'php:test\tcomposer test\n'
    fi

    if [[ -f "$root/Gemfile" ]]; then
        if [[ -d "$root/spec" ]]; then
            printf 'ruby:test\tbundle exec rspec\n'
        elif [[ -f "$root/Rakefile" ]]; then
            printf 'ruby:test\tbundle exec rake test\n'
        fi
    fi

    [[ -f "$root/mix.exs" ]] && printf 'elixir:test\tmix test\n'

    if [[ -f "$root/deno.json" || -f "$root/deno.jsonc" ]]; then
        if grep -Eq '"test"[[:space:]]*:' "$root/deno.json" "$root/deno.jsonc" 2>/dev/null; then
            printf 'deno:test\tdeno task test\n'
        else
            printf 'deno:test\tdeno test\n'
        fi
    fi

    return 0
}

# Arquivos alterados (staged, unstaged e untracked), sem duplicatas.
bytebabe_project_changed_files() {
    local root file
    root="$(bytebabe_project_root)" || return 1
    local -A seen=()

    while IFS= read -r file; do
        [[ -n "$file" ]] || continue
        [[ -n "${seen[$file]:-}" ]] && continue
        seen["$file"]=1
        printf '%s\n' "$file"
    done < <(
        {
            git -C "$root" diff --name-only 2>/dev/null
            git -C "$root" diff --cached --name-only 2>/dev/null
            git -C "$root" ls-files --others --exclude-standard 2>/dev/null
        }
    )
}

# Status porcelain do repositório.
bytebabe_project_status() {
    local root
    root="$(bytebabe_project_root)" || return 1
    git -C "$root" status --porcelain=v1 2>/dev/null
}

# Retorna 0 quando há alterações não commitadas.
bytebabe_project_is_dirty() {
    local status
    status="$(bytebabe_project_status 2>/dev/null)" || return 1
    [[ -n "$status" ]]
}

# Assunto do último commit (vazio se não houver).
bytebabe_project_last_commit_subject() {
    local root
    root="$(bytebabe_project_root)" || return 1
    git -C "$root" log -1 --pretty=%s 2>/dev/null
}

# Lista commits entre a base e HEAD, como "- assunto".
bytebabe_project_commits_since() {
    local root base=$1
    root="$(bytebabe_project_root)" || return 1
    git -C "$root" log --format='- %s' "origin/$base..HEAD" 2>/dev/null \
        || git -C "$root" log --format='- %s' "$base..HEAD" 2>/dev/null
}
