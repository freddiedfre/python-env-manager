#!/usr/bin/env bash

# Analytics Module for Python Environment Manager
# Tracks usage statistics locally with privacy controls

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$SCRIPT_DIR/os-detector.sh" ]; then
    source "$SCRIPT_DIR/os-detector.sh"
fi

# Use XDG standard or OS equivalent
if [[ "$OS_TYPE" == "macos" ]]; then
    ANALYTICS_DIR="$HOME/Library/Application Support/python-env-manager/analytics"
elif [[ "$OS_TYPE" == "windows" ]]; then
    ANALYTICS_DIR="$HOME/.local/share/python-env-manager/analytics"
else
    ANALYTICS_DIR="$HOME/.local/share/python-env-manager/analytics"
fi

STATS_FILE="$ANALYTICS_DIR/stats.json"
CONFIG_FILE="$HOME/.config/python-env-manager/config.env"

init_analytics() {
    mkdir -p "$ANALYTICS_DIR"

    if [[ ! -f "$STATS_FILE" ]]; then
        echo '{"commands": {}, "errors": {}, "project_types": {}, "last_updated": ""}' > "$STATS_FILE"
    fi
}

track_event() {
    local event_type="$1"
    local event_name="$2"
    local extra_data="${3:-}"

    # Check if analytics is enabled
    if [[ -f "$CONFIG_FILE" ]]; then
        source "$CONFIG_FILE"
        if [[ "${ENABLE_ANALYTICS:-true}" != "true" ]]; then
            return 0
        fi
    fi

    init_analytics

    local temp_file=$(mktemp)
    local timestamp=$(date -Iseconds)

    case "$event_type" in
        "command")
            jq --arg cmd "$event_name" --arg time "$timestamp" \
               '.commands[$cmd] = (.commands[$cmd] // 0) + 1 | .last_updated = $time' \
               "$STATS_FILE" > "$temp_file"
            ;;
        "error")
            jq --arg err "$event_name" --arg time "$timestamp" \
               '.errors[$err] = (.errors[$err] // 0) + 1 | .last_updated = $time' \
               "$STATS_FILE" > "$temp_file"
            ;;
        "project_create")
            jq --arg type "$event_name" --arg time "$timestamp" \
               '.project_types[$type] = (.project_types[$type] // 0) + 1 | .last_updated = $time' \
               "$STATS_FILE" > "$temp_file"
            ;;
    esac

    mv "$temp_file" "$STATS_FILE"
}

show_stats() {
    if [[ -f "$STATS_FILE" ]]; then
        jq . "$STATS_FILE"
    else
        echo "No analytics data found."
    fi
}

export -f track_event
