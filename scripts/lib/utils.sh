#!/usr/bin/env bash

# Utilities Library
# Common helper functions

check_command() {
    if ! command -v "$1" >/dev/null 2>&1; then
        log_error "Command '$1' not found. Please install it."
        return 1
    fi
    return 0
}

ensure_dir() {
    if [[ ! -d "$1" ]]; then
        mkdir -p "$1"
        log_debug "Created directory: $1"
    fi
}

export -f check_command ensure_dir
