#!/usr/bin/env bash

# Template Installation Script
# Copies template files to the new project directory

set -euo pipefail

install_template() {
    local template_name="$1"
    local target_dir="$2"
    local project_name="$3"

    local script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    local template_source="$script_dir/$template_name"

    if [[ ! -d "$template_source" ]]; then
        echo "Error: Template '$template_name' not found at $template_source"
        return 1
    fi

    echo "Installing '$template_name' template to $target_dir..."

    # Ensure target directory exists
    mkdir -p "$target_dir"

    # Copy all files recursively
    cp -r "$template_source/"* "$target_dir/"

    # Process template variables
    # Replace {{PROJECT_NAME}} in all files
    # Use perl for better cross-platform regex support than sed
    find "$target_dir" -type f -exec perl -i -pe "s/\{\{PROJECT_NAME\}\}/$project_name/g" {} +

    # Initialize git if not present
    if [[ ! -d "$target_dir/.git" ]]; then
        git init "$target_dir"
    fi

    echo "Template installed successfully."
}

# Export for use in other scripts
export -f install_template
