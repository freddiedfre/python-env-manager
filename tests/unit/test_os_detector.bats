#!/usr/bin/env bats

# Unit tests for OS detector library
# Tests OS and distribution detection logic

setup() {
    # Load the library
    source "$BATS_TEST_DIRNAME/../../scripts/lib/logging.sh"
    source "$BATS_TEST_DIRNAME/../../scripts/lib/os-detector.sh"
}

@test "detect_os sets OS_TYPE on Linux" {
    skip "Requires mocking /etc/os-release"
    # TODO: Mock /etc/os-release for different distros
}

@test "detect_os identifies Ubuntu correctly" {
    if [[ ! -f /etc/os-release ]]; then
        skip "No /etc/os-release found"
    fi

    source /etc/os-release
    if [[ "$ID" == "ubuntu" ]]; then
        detect_os
        [[ "$OS_TYPE" == "Linux" ]]
        [[ "$DISTRO" == *"Ubuntu"* ]]
    fi
}

@test "detect_os identifies macOS correctly" {
    if [[ "$(uname)" != "Darwin" ]]; then
        skip "Not running on macOS"
    fi

    detect_os
    [[ "$OS_TYPE" == "Darwin" ]]
}

@test "PKG_MANAGER is set after detect_os" {
    detect_os
    [[ -n "$PKG_MANAGER" ]]
}

@test "detect_os handles missing os-release gracefully" {
    # This test verifies fallback behavior
    if [[ "$(uname)" == "Linux" && ! -f /etc/os-release ]]; then
        detect_os
        # Should still set OS_TYPE even without os-release
        [[ -n "$OS_TYPE" ]]
    else
        skip "Test requires Linux without /etc/os-release"
    fi
}
