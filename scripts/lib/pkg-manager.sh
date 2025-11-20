#!/usr/bin/env bash

# Package Manager Abstraction Layer
# Provides unified interface for all supported package managers

# Detect package manager if not already set
detect_pkg_manager() {
    if [[ -n "$PKG_MANAGER" ]]; then
        return 0
    fi

    if command -v apt-get &>/dev/null; then
        PKG_MANAGER="apt"
    elif command -v dnf &>/dev/null; then
        PKG_MANAGER="dnf"
    elif command -v yum &>/dev/null; then
        PKG_MANAGER="yum"
    elif command -v pacman &>/dev/null; then
        PKG_MANAGER="pacman"
    elif command -v brew &>/dev/null; then
        PKG_MANAGER="brew"
    elif command -v choco &>/dev/null; then
        PKG_MANAGER="choco"
    elif command -v zypper &>/dev/null; then
        PKG_MANAGER="zypper"
    elif command -v apk &>/dev/null; then
        PKG_MANAGER="apk"
    else
        log_error "No supported package manager found"
        return 1
    fi

    log_debug "Detected package manager: $PKG_MANAGER"
    export PKG_MANAGER
}

# Install packages
pkg_install() {
    local packages="$*"

    if [[ -z "$packages" ]]; then
        log_error "No packages specified for installation"
        return 1
    fi

    log_info "Installing packages: $packages"

    case "$PKG_MANAGER" in
        apt)
            sudo apt-get update -qq || log_warn "Failed to update package list"
            sudo apt-get install -y $packages
            ;;
        dnf)
            sudo dnf install -y $packages
            ;;
        yum)
            sudo yum install -y $packages
            ;;
        pacman)
            sudo pacman -S --noconfirm $packages
            ;;
        brew)
            brew install $packages
            ;;
        choco)
            choco install -y $packages
            ;;
        zypper)
            sudo zypper install -y $packages
            ;;
        apk)
            sudo apk add $packages
            ;;
        *)
            log_error "Unsupported package manager: $PKG_MANAGER"
            return 1
            ;;
    esac
}

# Check if package is installed
pkg_is_installed() {
    local package="$1"

    if [[ -z "$package" ]]; then
        log_error "No package specified for check"
        return 1
    fi

    case "$PKG_MANAGER" in
        apt)
            dpkg -l "$package" &>/dev/null
            ;;
        dnf|yum)
            rpm -q "$package" &>/dev/null
            ;;
        pacman)
            pacman -Q "$package" &>/dev/null
            ;;
        brew)
            brew list "$package" &>/dev/null
            ;;
        choco)
            choco list --local-only --exact "$package" | grep -q "$package"
            ;;
        zypper)
            rpm -q "$package" &>/dev/null
            ;;
        apk)
            apk info -e "$package" &>/dev/null
            ;;
        *)
            log_error "Unsupported package manager: $PKG_MANAGER"
            return 1
            ;;
    esac
}

# Update package manager cache/database
pkg_update() {
    log_info "Updating package manager cache"

    case "$PKG_MANAGER" in
        apt)
            sudo apt-get update -qq
            ;;
        dnf)
            sudo dnf check-update || true
            ;;
        yum)
            sudo yum check-update || true
            ;;
        pacman)
            sudo pacman -Sy
            ;;
        brew)
            brew update
            ;;
        choco)
            choco upgrade all -y
            ;;
        zypper)
            sudo zypper refresh
            ;;
        apk)
            sudo apk update
            ;;
        *)
            log_error "Unsupported package manager: $PKG_MANAGER"
            return 1
            ;;
    esac
}

# Remove/uninstall packages
pkg_remove() {
    local packages="$*"

    if [[ -z "$packages" ]]; then
        log_error "No packages specified for removal"
        return 1
    fi

    log_info "Removing packages: $packages"

    case "$PKG_MANAGER" in
        apt)
            sudo apt-get remove -y $packages
            sudo apt-get autoremove -y
            ;;
        dnf)
            sudo dnf remove -y $packages
            ;;
        yum)
            sudo yum remove -y $packages
            ;;
        pacman)
            sudo pacman -R --noconfirm $packages
            ;;
        brew)
            brew uninstall $packages
            ;;
        choco)
            choco uninstall -y $packages
            ;;
        zypper)
            sudo zypper remove -y $packages
            ;;
        apk)
            sudo apk del $packages
            ;;
        *)
            log_error "Unsupported package manager: $PKG_MANAGER"
            return 1
            ;;
    esac
}

# Search for packages
pkg_search() {
    local query="$1"

    if [[ -z "$query" ]]; then
        log_error "No search query specified"
        return 1
    fi

    log_info "Searching for: $query"

    case "$PKG_MANAGER" in
        apt)
            apt-cache search "$query"
            ;;
        dnf)
            dnf search "$query"
            ;;
        yum)
            yum search "$query"
            ;;
        pacman)
            pacman -Ss "$query"
            ;;
        brew)
            brew search "$query"
            ;;
        choco)
            choco search "$query"
            ;;
        zypper)
            zypper search "$query"
            ;;
        apk)
            apk search "$query"
            ;;
        *)
            log_error "Unsupported package manager: $PKG_MANAGER"
            return 1
            ;;
    esac
}

# Get package manager name (human-readable)
pkg_manager_name() {
    case "$PKG_MANAGER" in
        apt) echo "APT (Debian/Ubuntu)" ;;
        dnf) echo "DNF (Fedora/RHEL 8+)" ;;
        yum) echo "YUM (RHEL/CentOS)" ;;
        pacman) echo "Pacman (Arch Linux)" ;;
        brew) echo "Homebrew (macOS/Linux)" ;;
        choco) echo "Chocolatey (Windows)" ;;
        zypper) echo "Zypper (openSUSE)" ;;
        apk) echo "APK (Alpine Linux)" ;;
        *) echo "Unknown" ;;
    esac
}

# Auto-detect package manager on load
detect_pkg_manager
