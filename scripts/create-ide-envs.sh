#!/usr/bin/env bash

# Create IDE Environments
# Batch creates managed virtual environments for supported IDEs.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/lib/logging.sh"
source "$SCRIPT_DIR/lib/config.sh"
source "$SCRIPT_DIR/lib/utils.sh"
source "$SCRIPT_DIR/lib/venv-manager.sh"

# Load config to get MANAGED_VENVS_DIR, DEFAULT_PYTHON_VERSION, and PACKAGES
load_config

IDES=("vscode" "pycharm" "cursor" "jupyter")

log_info "Creating managed IDE environments using Python $DEFAULT_PYTHON_VERSION..."

for ide in "${IDES[@]}"; do
    venv_path="$MANAGED_VENVS_DIR/$ide"

    if [[ -d "$venv_path" ]]; then
        log_info "Environment for $ide already exists at $venv_path"
    else
        create_venv "$venv_path" "$DEFAULT_PYTHON_VERSION"

        # Install common tools
        source "$venv_path/bin/activate"

        if [[ "$ide" == "jupyter" ]]; then
            log_info "Installing Data Science packages for Jupyter..."
            # shellcheck disable=SC2086
            pip install $IDE_DATA_SCIENCE_PACKAGES
        else
            log_info "Installing Common IDE packages for $ide..."
            # shellcheck disable=SC2086
            pip install $IDE_COMMON_PACKAGES
        fi

        deactivate
        log_success "Created $ide environment."
    fi
done

log_success "All IDE environments processed."