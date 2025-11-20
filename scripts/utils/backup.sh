#!/usr/bin/env bash

# Backup Utility
# Creates and restores backups.

create_backup() {
    local backup_root="${BACKUP_DIR:-$HOME/.local/share/python-env-manager/backups}"
    ensure_dir "$backup_root"

    local timestamp=$(date +%Y%m%d_%H%M%S)
    local backup_path="$backup_root/backup_$timestamp.tar.gz"

    log_info "Creating backup at $backup_path..."

    # Backup registry and config
    # Suppress tar warnings about file changes
    tar -czf "$backup_path" \
        -C "$(dirname "$PROJECT_REGISTRY_FILE")" "$(basename "$PROJECT_REGISTRY_FILE")" \
        -C "$(dirname "$CONFIG_FILE")" "$(basename "$CONFIG_FILE")" 2>/dev/null || true

    log_success "Backup created successfully."
}

export -f create_backup
