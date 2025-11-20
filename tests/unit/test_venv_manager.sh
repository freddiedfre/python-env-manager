#!/usr/bin/env bash

# Unit Test: Venv Manager
# Tests the virtual environment priority logic.

source scripts/lib/logging.sh
source scripts/lib/utils.sh
source scripts/lib/venv-manager.sh

# Mock directories
TEST_DIR=$(mktemp -d)
MANAGED_VENVS_DIR="$TEST_DIR/venvs"
mkdir -p "$MANAGED_VENVS_DIR"

test_priority_1_project_venv() {
    local project_dir="$TEST_DIR/proj1"
    mkdir -p "$project_dir/.venv"

    local result=$(get_project_venv "$project_dir" "standard" "none")
    if [[ "$result" == "$project_dir/.venv" ]]; then
        log_success "Priority 1 (Project Root) Passed"
    else
        log_error "Priority 1 Failed: Expected $project_dir/.venv, got $result"
        exit 1
    fi
}

test_priority_2_jupyter() {
    local project_dir="$TEST_DIR/proj2"
    mkdir -p "$project_dir"

    # Mock jupyter venv creation
    mkdir -p "$MANAGED_VENVS_DIR/jupyter"

    local result=$(get_project_venv "$project_dir" "jupyter" "none")
    if [[ "$result" == "$MANAGED_VENVS_DIR/jupyter" ]]; then
        log_success "Priority 2 (Jupyter) Passed"
    else
        log_error "Priority 2 Failed: Expected $MANAGED_VENVS_DIR/jupyter, got $result"
        exit 1
    fi
}

test_priority_3_ide() {
    local project_dir="$TEST_DIR/proj3"
    mkdir -p "$project_dir"

    # Mock ide venv creation
    mkdir -p "$MANAGED_VENVS_DIR/vscode"

    local result=$(get_project_venv "$project_dir" "standard" "vscode")
    if [[ "$result" == "$MANAGED_VENVS_DIR/vscode" ]]; then
        log_success "Priority 3 (IDE) Passed"
    else
        log_error "Priority 3 Failed: Expected $MANAGED_VENVS_DIR/vscode, got $result"
        exit 1
    fi
}

# Run tests
test_priority_1_project_venv
test_priority_2_jupyter
test_priority_3_ide

rm -rf "$TEST_DIR"
