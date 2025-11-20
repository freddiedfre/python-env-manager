#!/usr/bin/env bash

# Setup Script Wrapper
# Delegates to the actual initialization script in scripts/init-system.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INIT_SCRIPT="$SCRIPT_DIR/scripts/init-system.sh"

if [[ -x "$INIT_SCRIPT" ]]; then
    exec "$INIT_SCRIPT" "$@"
else
    echo "Error: Initialization script not found or not executable at $INIT_SCRIPT"
    exit 1
fi
