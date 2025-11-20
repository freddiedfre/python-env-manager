#!/usr/bin/env bash

# Logging Library
# Provides standardized logging with levels, colors, and file output.

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Log Levels
LOG_LEVEL_DEBUG=0
LOG_LEVEL_INFO=1
LOG_LEVEL_WARN=2
LOG_LEVEL_ERROR=3

CURRENT_LOG_LEVEL=${LOG_LEVEL_INFO}

# Log File
LOG_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/python-env-manager/logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/pem_$(date +%Y%m%d).log"

log() {
    local level=$1
    local msg=$2
    local color=$3
    local prefix=$4
    local timestamp=$(date "+%Y-%m-%d %H:%M:%S")

    # File logging
    echo "[$timestamp] [$prefix] $msg" >> "$LOG_FILE"

    # Console logging
    if [[ $level -ge $CURRENT_LOG_LEVEL ]]; then
        echo -e "${color}${prefix} ${msg}${NC}" >&2
    fi
}

log_debug() { log $LOG_LEVEL_DEBUG "$1" "$CYAN" "[DEBUG]"; }
log_info()  { log $LOG_LEVEL_INFO  "$1" "$BLUE" "[INFO]"; }
log_success() { log $LOG_LEVEL_INFO "$1" "$GREEN" "[SUCCESS]"; }
log_warn()  { log $LOG_LEVEL_WARN  "$1" "$YELLOW" "[WARN]"; }
log_error() { log $LOG_LEVEL_ERROR "$1" "$RED" "[ERROR]"; }

export -f log_debug log_info log_success log_warn log_error
