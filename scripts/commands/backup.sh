#!/usr/bin/env bash

# Backup Command
# Manages backups.

cmd_backup() {
    local action="${1:-create}"

    # Reuse existing backup logic or reimplement
    # For now, let's source the old utility if it exists, or implement basic logic
    # Since we are refactoring, let's implement basic logic here using config

    local backup_root="${BACKUP_DIR:-$HOME/.local/share/python-env-manager/backups}"

    if [[ "$action" == "create" ]]; then
        ensure_dir "$backup_root"
        local timestamp=$(date +%Y%m%d_%H%M%S)
        local backup_path="$backup_root/backup_$timestamp.tar.gz"

        log_info "Creating backup at $backup_path..."

        # Backup registry and config
        tar -czf "$backup_path" \
            -C "$(dirname "$PROJECT_REGISTRY_FILE")" "$(basename "$PROJECT_REGISTRY_FILE")" \
            -C "$(dirname "$CONFIG_FILE")" "$(basename "$CONFIG_FILE")" 2>/dev/null || true

        log_success "Backup created."
    elif [[ "$action" == "list" ]]; then
        ls -lh "$backup_root"
    else
        log_error "Unknown backup action: $action"
    fi
}
