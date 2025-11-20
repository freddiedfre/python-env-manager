#!/usr/bin/env bash

# OS Detection Utility for Python Environment Manager
# Detects OS, Distribution, and Package Manager

export OS_TYPE=""
export OS_DISTRO=""
export OS_VERSION=""
export PKG_MANAGER=""
export PKG_INSTALL=""
export PKG_UPDATE=""
export USER_HOME="$HOME"

detect_os() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        OS_TYPE="linux"
        if [ -f /etc/os-release ]; then
            . /etc/os-release
            OS_DISTRO=$ID
            OS_VERSION=$VERSION_ID
        fi

        # Detect Package Manager
        if command -v apt-get >/dev/null; then
            PKG_MANAGER="apt"
            PKG_INSTALL="sudo apt-get install -y"
            PKG_UPDATE="sudo apt-get update"
        elif command -v dnf >/dev/null; then
            PKG_MANAGER="dnf"
            PKG_INSTALL="sudo dnf install -y"
            PKG_UPDATE="sudo dnf check-update"
        elif command -v pacman >/dev/null; then
            PKG_MANAGER="pacman"
            PKG_INSTALL="sudo pacman -S --noconfirm"
            PKG_UPDATE="sudo pacman -Sy"
        elif command -v zypper >/dev/null; then
            PKG_MANAGER="zypper"
            PKG_INSTALL="sudo zypper install -y"
            PKG_UPDATE="sudo zypper refresh"
        fi

    elif [[ "$OSTYPE" == "darwin"* ]]; then
        OS_TYPE="macos"
        OS_DISTRO="macos"
        OS_VERSION=$(sw_vers -productVersion)

        if command -v brew >/dev/null; then
            PKG_MANAGER="brew"
            PKG_INSTALL="brew install"
            PKG_UPDATE="brew update"
        else
            echo "Error: Homebrew is required for macOS. Please install it first."
            exit 1
        fi

    elif [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "win32" ]]; then
        OS_TYPE="windows"
        OS_DISTRO="windows"

        # Check for Winget or Choco
        if command -v winget >/dev/null; then
            PKG_MANAGER="winget"
            PKG_INSTALL="winget install -e --id"
            PKG_UPDATE="winget upgrade --all"
        elif command -v choco >/dev/null; then
            PKG_MANAGER="choco"
            PKG_INSTALL="choco install -y"
            PKG_UPDATE="choco upgrade all -y"
        else
            echo "Warning: No Windows package manager found (winget/choco)."
        fi
    else
        OS_TYPE="unknown"
    fi
}

# Initialize detection
detect_os

# Export for use in other scripts
export OS_TYPE
export OS_DISTRO
export PKG_MANAGER
export PKG_INSTALL
export PKG_UPDATE

log_os_info() {
    echo "OS: $OS_TYPE"
    echo "Distro: $OS_DISTRO"
    echo "Package Manager: $PKG_MANAGER"
}
