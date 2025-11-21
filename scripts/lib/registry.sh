#!/usr/bin/env bash

# Project Registry Library
# Manages the projects.json registry file.

# Dependencies
# Assumes logging.sh and config.sh are sourced

PROJECT_REGISTRY_FILE="${XDG_DATA_HOME:-$HOME/.local/share}/python-env-manager/projects.json"


init_registry() {
    if [[ ! -f "$PROJECT_REGISTRY_FILE" ]]; then
        ensure_dir "$(dirname "$PROJECT_REGISTRY_FILE")"
        echo '{"projects": {}, "statistics": {}}' > "$PROJECT_REGISTRY_FILE"
        log_info "Initialized project registry at $PROJECT_REGISTRY_FILE"
    fi
}

LOCK_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/python-env-manager/registry.lock.d"

acquire_lock() {
    local retries=20
    local wait_time=0.5

    # Try to acquire lock
    for ((i=0; i<retries; i++)); do
        if mkdir "$LOCK_DIR" 2>/dev/null; then
            # Lock acquired
            return 0
        fi
        sleep "$wait_time"
    done

    # Check for stale lock (older than 30 seconds)
    if [[ -d "$LOCK_DIR" ]]; then
        local lock_age
        if [[ "$OSTYPE" == "darwin"* ]]; then
            lock_age=$(($(date +%s) - $(stat -f %m "$LOCK_DIR")))
        else
            lock_age=$(($(date +%s) - $(stat -c %Y "$LOCK_DIR")))
        fi

        if (( lock_age > 30 )); then
            log_warn "Removing stale lock (age: ${lock_age}s)"
            rmdir "$LOCK_DIR"
            if mkdir "$LOCK_DIR" 2>/dev/null; then
                return 0
            fi
        fi
    fi

    log_error "Failed to acquire lock on registry"
    return 1
}

release_lock() {
    rmdir "$LOCK_DIR" 2>/dev/null
}

register_project_entry() {
    local name="$1"
    local type="$2"
    local path="$3"

    init_registry
    acquire_lock

    # Use python for reliable JSON manipulation if jq is missing, but jq is preferred
    if command -v jq >/dev/null; then
        local temp_file=$(mktemp)
        jq --arg n "$name" --arg t "$type" --arg p "$path" --arg d "$(date -Iseconds)" \
           '.projects[$p] = {"name": $n, "type": $t, "created": $d}' \
           "$PROJECT_REGISTRY_FILE" > "$temp_file" && mv "$temp_file" "$PROJECT_REGISTRY_FILE"
    else
        log_warn "jq not found. Registry update skipped (install jq for registry support)."
    fi

    release_lock
}

list_projects() {
    init_registry
    if command -v jq >/dev/null; then
        jq -r '.projects | to_entries[] | "\(.value.name) (\(.value.type)) - \(.key)"' "$PROJECT_REGISTRY_FILE"
    else
        cat "$PROJECT_REGISTRY_FILE"
    fi
}

export -f init_registry register_project_entry list_projects
