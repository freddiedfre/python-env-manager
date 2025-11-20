#!/usr/bin/env bash

# OS Detection Library
# Detects OS, Distro, and Package Manager

detect_os() {
    OS_TYPE="unknown"
    OS_DISTRO="unknown"
    PKG_MANAGER="unknown"
    PKG_INSTALL="unknown"
    PKG_UPDATE="unknown"

    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        if grep -q Microsoft /proc/version; then
            OS_TYPE="windows" # WSL
            OS_DISTRO="wsl"
        else
            OS_TYPE="linux"
        fi

        if [ -f /etc/os-release ]; then
            . /etc/os-release
            OS_DISTRO=$ID
        fi
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        OS_TYPE="macos"
        OS_DISTRO="macos"
    elif [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "win32" ]]; then
        OS_TYPE="windows"
        OS_DISTRO="windows"
    fi

    # Detect Package Manager
    if [[ "$OS_TYPE" == "macos" ]]; then
        if command -v brew >/dev/null; then
            PKG_MANAGER="brew"
            PKG_INSTALL="brew install"
            PKG_UPDATE="brew upgrade"
        fi
    elif [[ "$OS_TYPE" == "linux" ]] || [[ "$OS_TYPE" == "windows" ]]; then
        if command -v apt >/dev/null; then
            PKG_MANAGER="apt"
            PKG_INSTALL="sudo apt install -y"
            PKG_UPDATE="sudo apt update && sudo apt upgrade -y"
        elif command -v dnf >/dev/null; then
            PKG_MANAGER="dnf"
            PKG_INSTALL="sudo dnf install -y"
            PKG_UPDATE="sudo dnf update -y"
        elif command -v pacman >/dev/null; then
            PKG_MANAGER="pacman"
            PKG_INSTALL="sudo pacman -S --noconfirm"
            PKG_UPDATE="sudo pacman -Syu --noconfirm"
        fi
    fi

    export OS_TYPE OS_DISTRO PKG_MANAGER PKG_INSTALL PKG_UPDATE
}

export -f detect_os
