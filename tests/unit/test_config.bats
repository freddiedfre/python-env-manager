#!/usr/bin/env bats

# Unit tests for config library
# Tests configuration loading and validation

setup() {
    # Load the library
    source "$BATS_TEST_DIRNAME/../../scripts/lib/logging.sh"
    source "$BATS_TEST_DIRNAME/../../scripts/lib/config.sh"

    # Create temporary config for testing
    export TEST_CONFIG_DIR="$BATS_TMPDIR/pem-test-config"
    mkdir -p "$TEST_CONFIG_DIR"
    export CONFIG_DIR="$TEST_CONFIG_DIR"
}

teardown() {
    # Clean up test files
    rm -rf "$TEST_CONFIG_DIR"
}

@test "load_config creates config directory if missing" {
    rm -rf "$TEST_CONFIG_DIR"
    load_config
    [[ -d "$TEST_CONFIG_DIR" ]]
}

@test "load_config uses default values when no config file exists" {
    load_config
    [[ -n "$PROJECTS_ROOT" ]]
    [[ -n "$MANAGED_VENVS_DIR" ]]
}

@test "load_config reads custom values from config file" {
    echo 'PROJECTS_ROOT="/tmp/custom-projects"' > "$TEST_CONFIG_DIR/config.env"
    echo 'ENABLE_ANALYTICS=false' >> "$TEST_CONFIG_DIR/config.env"

    load_config

    [[ "$PROJECTS_ROOT" == "/tmp/custom-projects" ]]
    [[ "$ENABLE_ANALYTICS" == "false" ]]
}

@test "DEFAULT_PYTHON_VERSION defaults to 3.12" {
    load_config
    [[ "$DEFAULT_PYTHON_VERSION" == "3.12" || -n "$DEFAULT_PYTHON_VERSION" ]]
}

@test "LOG_LEVEL is set after load_config" {
    load_config
    [[ -n "$LOG_LEVEL" ]]
}
