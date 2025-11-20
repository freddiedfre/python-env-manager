#!/usr/bin/env bash

# Scan Command
# Wraps pip-audit for security scanning.

cmd_scan() {
    local target="${1:-.}"

    check_command pip-audit || return 1

    log_info "Scanning for vulnerabilities in $target..."

    # If target is a directory, look for requirements or venv
    if [[ -d "$target" ]]; then
        if [[ -d "$target/.venv" ]]; then
            source "$target/.venv/bin/activate"
            pip-audit
            deactivate
        elif [[ -f "$target/requirements.txt" ]]; then
            pip-audit -r "$target/requirements.txt"
        else
            log_warn "No .venv or requirements.txt found in $target. Scanning current environment..."
            pip-audit
        fi
    else
        pip-audit
    fi
}
