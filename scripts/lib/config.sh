#!/usr/bin/env bash

# Configuration Library
# Loads and validates configuration from config.env

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/python-env-manager"
CONFIG_FILE="$CONFIG_DIR/config.env"

load_config() {
    if [[ -f "$CONFIG_FILE" ]]; then
        set -a
        source "$CONFIG_FILE"
        set +a
        log_debug "Loaded configuration from $CONFIG_FILE"
    else
        log_debug "No configuration file found at $CONFIG_FILE. Using defaults."
    fi

    # Set defaults if not present
    : "${PROJECTS_ROOT:=$HOME/Projects}"
    : "${ENABLE_ANALYTICS:=true}"
    : "${BACKUP_DIR:=${XDG_DATA_HOME:-$HOME/.local/share}/python-env-manager/backups}"
    : "${MANAGED_VENVS_DIR:=$HOME/.venvs}"
    : "${DEFAULT_PYTHON_VERSION:=3.12}"
    : "${IDE_COMMON_PACKAGES:=black isort flake8 mypy ruff pytest}"
    : "${IDE_DATA_SCIENCE_PACKAGES:=jupyterlab notebook ipykernel pandas matplotlib}"
}

export -f load_config
