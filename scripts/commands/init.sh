#!/usr/bin/env bash

# Init Command
# Initializes a new project.

cmd_init() {
    local name="${1:-}"
    local template="${2:-standard}"
    local path="${3:-}"
    local python_version="${4:-$DEFAULT_PYTHON_VERSION}"

    if [[ -z "$name" ]]; then
        log_error "Usage: pem init <name> [template] [path] [python_version]"
        return 1
    fi

    if [[ -z "$path" ]]; then
        path="$PROJECTS_ROOT/$name"
    fi

    log_info "Initializing project '$name' ($template) at '$path' with Python $python_version..."

    # 1. Create Directory
    if [[ -d "$path" ]]; then
        log_warn "Directory exists. Proceeding..."
    else
        ensure_dir "$path"
    fi

    # 2. Install Template
    local template_script="$SCRIPTS_DIR/project-templates/install-templates.sh"
    if [[ -x "$template_script" ]]; then
        "$template_script" "$template" "$path" "$name"
    else
        log_error "Template installer not found at $template_script"
        return 1
    fi

    # 3. Create Virtual Environment
    # For standard projects, we prefer a local .venv
    if [[ "$template" != "jupyter" ]]; then
        create_venv "$path/.venv" "$python_version"
    else
        log_info "Jupyter project detected. Using managed environment (ensure it exists via create-ide-envs.sh)."
    fi

    # 4. Register Project
    register_project_entry "$name" "$template" "$path"

    # 5. Inject IDE Configurations (VS Code)
    local vscode_config_dir="$ROOT_DIR/configs/vscode"
    local target_vscode_dir="$path/.vscode"

    if [[ -d "$vscode_config_dir" ]]; then
        log_info "Injecting VS Code configurations..."
        ensure_dir "$target_vscode_dir"
        cp -r "$vscode_config_dir/"* "$target_vscode_dir/" 2>/dev/null || true
    fi

    log_success "Project '$name' initialized successfully."
}
