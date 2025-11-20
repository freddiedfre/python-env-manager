#!/usr/bin/env bash

# Analytics Command
# Shows usage statistics.

cmd_stats() {
    # Reimplementing basic stats view
    # Assumes analytics.sh logic tracks to a file
    local stats_file="${XDG_DATA_HOME:-$HOME/.local/share}/python-env-manager/analytics/stats.json"

    if [[ -f "$stats_file" ]]; then
        if command -v jq >/dev/null; then
            jq . "$stats_file"
        else
            cat "$stats_file"
        fi
    else
        log_warn "No analytics data found."
    fi
}
