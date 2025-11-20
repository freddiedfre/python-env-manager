#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config/python-env-manager"
LOG_DIR="$HOME/.local/share/python-env-manager/logs"
CONFIG_FILE="$CONFIG_DIR/config.env"

# Source utilities
if [ -f "$SCRIPT_DIR/utils/os-detector.sh" ]; then
    source "$SCRIPT_DIR/utils/os-detector.sh"
else
    echo "Error: utils/os-detector.sh not found."
    exit 1
fi

# Setup logging
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/init_$(date +%Y%m%d_%H%M%S).log"

log() {
    local level=$1
    local message=$2
    local timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    local color=""

    case "$level" in
        INFO) color='\033[0;34m' ;;  # Blue
        SUCCESS) color='\033[0;32m' ;; # Green
        WARNING) color='\033[1;33m' ;; # Yellow
        ERROR) color='\033[0;31m' ;;   # Red
    esac

    local nc='\033[0m'

    echo -e "${timestamp} [${level}] ${message}" >> "$LOG_FILE"
    echo -e "${color}${timestamp} [${level}] ${message}${nc}"
}

log_info() { log "INFO" "$1"; }
log_success() { log "SUCCESS" "$1"; }
log_warning() { log "WARNING" "$1"; }
log_error() { log "ERROR" "$1"; }

# Load configuration
load_config() {
    if [ -f "$CONFIG_FILE" ]; then
        log_info "Loading configuration from $CONFIG_FILE"
        source "$CONFIG_FILE"
    else
        log_warning "No configuration file found at $CONFIG_FILE. Using defaults."
    fi
}

# Install system dependencies
install_dependencies() {
    log_info "Installing system dependencies for $OS_TYPE ($OS_DISTRO)..."

    local packages=()

    case "$OS_TYPE" in
        "linux")
            packages=(
                "git" "curl" "wget" "jq" "rsync" "ca-certificates"
                "python3-full" "python3-pip" "python3-venv" "python3-dev"
                "build-essential" "libssl-dev" "libffi-dev"
            )

            # Adjust package names based on distro
            if [[ "$PKG_MANAGER" == "dnf" ]]; then
                packages=("git" "curl" "wget" "jq" "rsync" "python3" "python3-pip" "python3-devel" "gcc" "openssl-devel" "libffi-devel")
            elif [[ "$PKG_MANAGER" == "pacman" ]]; then
                packages=("git" "curl" "wget" "jq" "rsync" "python" "python-pip" "base-devel")
            fi
            ;;

        "macos")
            packages=("git" "curl" "wget" "jq" "rsync" "python3" "openssl" "readline" "sqlite3" "xz" "zlib")
            ;;

        "windows")
            packages=("git" "curl" "wget" "jq" "Python.Python.3")
            ;;
    esac

    log_info "Packages to install: ${packages[*]}"

    if [[ "$OS_TYPE" == "windows" ]]; then
        # Windows loop
        for pkg in "${packages[@]}"; do
             $PKG_INSTALL "$pkg" || log_warning "Failed to install $pkg (might be already installed)"
        done
    else
        # Linux/macOS batch install
        if $PKG_INSTALL "${packages[@]}"; then
            log_success "Dependencies installed successfully."
        else
            log_error "Failed to install dependencies."
            exit 1
        fi
    fi
}

# Verify Python Environment
verify_python() {
    log_info "Verifying Python environment..."

    local python_cmd="python3"
    if ! command -v python3 >/dev/null; then
        if command -v python >/dev/null; then
            python_cmd="python"
        else
            log_error "Python not found!"
            exit 1
        fi
    fi

    local version=$($python_cmd --version)
    log_success "Found $version at $(which $python_cmd)"

    if $python_cmd -c "import sys; print('Python functional')" >/dev/null 2>&1; then
        log_success "Python interpreter is functional."
    else
        log_error "Python interpreter check failed."
        exit 1
    fi
}

main() {
    log_info "Starting System Initialization..."
    log_os_info

    load_config
    install_dependencies
    verify_python

    log_success "System initialization completed successfully!"
    log_info "Logs available at: $LOG_FILE"
}

main "$@"