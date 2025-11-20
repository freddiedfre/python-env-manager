#!/usr/bin/env bash

# List Command
# Lists registered projects.

cmd_list() {
    source "$LIB_DIR/registry.sh"
    log_info "Registered Projects:"
    list_projects
}
