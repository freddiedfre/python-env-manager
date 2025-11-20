#!/usr/bin/env bash

# Create IDE-specific Virtual Environments
# Ensures all managed venvs are initialized

set -e

# Resolve script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
LIB_DIR="$ROOT_DIR/lib"

# Load libraries
source "$LIB_DIR/logging.sh"
source "$LIB_DIR/config.sh"
source "$LIB_DIR/venv-manager.sh"

# Initialize config
load_config

echo "==================================="
echo "PEM: Managed Venv Initialization"
echo "===================================" echo ""

# Initialize all managed venvs
init_managed_venvs

echo ""
echo "==================================="
echo "Managed venvs ready at: $MANAGED_VENVS_DIR"
echo "==================================="