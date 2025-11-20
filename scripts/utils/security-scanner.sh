#!/usr/bin/env bash

# Security Scanner
# Wraps pip-audit for vulnerability scanning.

scan_environment() {
    local target="${1:-.}"

    if ! command -v pip-audit >/dev/null; then
        log_error "pip-audit not found. Please install it."
        return 1
    fi

    log_info "Scanning environment at $target..."

    if [[ -d "$target" ]]; then
        if [[ -d "$target/.venv" ]]; then
            log_info "Using virtual environment at $target/.venv"
            source "$target/.venv/bin/activate"
            pip-audit
            deactivate
        elif [[ -f "$target/requirements.txt" ]]; then
            log_info "Scanning requirements.txt..."
            pip-audit -r "$target/requirements.txt"
        else
            log_warn "No .venv or requirements.txt found. Scanning current environment."
            pip-audit
        fi
    else
        pip-audit
    fi
}

export -f scan_environment
