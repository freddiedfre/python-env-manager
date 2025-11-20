#!/usr/bin/env bash

# Setup Tooling
# Bootstraps a Python environment with standard development tools.

set -euo pipefail

if [[ -z "${VIRTUAL_ENV:-}" ]]; then
    echo "Error: No virtual environment active."
    exit 1
fi

echo "Bootstrapping environment at $VIRTUAL_ENV..."

pip install --upgrade pip

# Standard Tooling
TOOLS=(
    "ruff"          # Linting/Formatting
    "mypy"          # Type Checking
    "pytest"        # Testing
    "pytest-cov"    # Coverage
    "pip-audit"     # Security
    "pre-commit"    # Git Hooks
)

echo "Installing tools: ${TOOLS[*]}"
pip install "${TOOLS[@]}"

echo "Environment bootstrapped successfully."