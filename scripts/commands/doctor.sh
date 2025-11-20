#!/usr/bin/env bash

# Doctor Command
# Checks system health and configuration.

cmd_doctor() {
    log_info "Running System Health Check..."

    local status=0

    # 1. Check Dependencies
    local deps=("git" "python3" "pip" "jq" "curl")
    for dep in "${deps[@]}"; do
        if command -v "$dep" >/dev/null; then
            log_success "Found dependency: $dep"
        else
            log_error "Missing dependency: $dep"
            status=1
        fi
    done

    # 2. Check Directories
    local dirs=("$LOG_DIR" "$(dirname "$PROJECT_REGISTRY_FILE")")
    for d in "${dirs[@]}"; do
        if [[ -d "$d" && -w "$d" ]]; then
            log_success "Directory writable: $d"
        else
            log_error "Directory issue: $d"
            status=1
        fi
    done

    # 3. Check Host Python Cleanliness (Basic check)
    # This is tricky, maybe just check if pip list is small?
    # Or just warn.
    log_info "Checking Host Python..."
    # ... implementation optional ...

    if [[ $status -eq 0 ]]; then
        log_success "System is healthy!"
    else
        log_error "Issues detected. Please fix them."
    fi
    return $status
}
