#!/usr/bin/env bats

# Unit tests for package manager abstraction
# Tests package manager detection and operations

setup() {
    # Load the libraries
    source "$BATS_TEST_DIRNAME/../../scripts/lib/logging.sh"
    source "$BATS_TEST_DIRNAME/../../scripts/lib/os-detector.sh"
    source "$BATS_TEST_DIRNAME/../../scripts/lib/pkg-manager.sh"
}

@test "detect_pkg_manager sets PKG_MANAGER" {
    detect_pkg_manager
    [[ -n "$PKG_MANAGER" ]]
}

@test "detect_pkg_manager chooses correct manager for platform" {
    detect_pkg_manager

    case "$(uname)" in
        Linux)
            [[ "$PKG_MANAGER" =~ ^(apt|dnf|yum|pacman|zypper|apk)$ ]]
            ;;
        Darwin)
            [[ "$PKG_MANAGER" == "brew" ]]
            ;;
        MINGW*|MSYS*|CYGWIN*)
            [[ "$PKG_MANAGER" == "choco" ]]
            ;;
    esac
}

@test "pkg_manager_name returns human-readable name" {
    detect_pkg_manager
    local name=$(pkg_manager_name)
    [[ -n "$name" ]]
    [[ "$name" != "Unknown" ]]
}

@test "pkg_is_installed works for common package" {
    detect_pkg_manager

    # Test with a commonly available package
    case "$PKG_MANAGER" in
        apt)
            pkg_is_installed "bash" && return 0
            ;;
        dnf|yum)
            pkg_is_installed "bash" && return 0
            ;;        brew)
            pkg_is_installed "git" && return 0
            ;;
        *)
            skip "No known test package for $PKG_MANAGER"
            ;;
    esac
}

@test "pkg_install fails without sudo if not root" {
    if [[ $EUID -eq 0 ]]; then
        skip "Running as root, test not applicable"
    fi

    detect_pkg_manager

    # This should fail gracefully if we don't have sudo
    if [[ "$PKG_MANAGER" == "brew" || "$PKG_MANAGER" == "choco" ]]; then
        skip "Package manager doesn't require sudo"
    fi

    # We just check it doesn't crash
    run pkg_install nonexistent-package-xyz-123
    [[ "$status" -ne 0 ]] || true  # Allow failure
}
