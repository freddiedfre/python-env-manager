#!/usr/bin/env bash

# Virtual Environment Manager
# Handles creation and resolution of virtual environments with IDE awareness
# Ensures host Python stays clean by prioritizing project and managed venvs

# Dependencies: logging.sh, config.sh must be sourced

# Detect current IDE environment
detect_ide() {
    # Check for VS Code
    if [[ -n "$VSCODE_PID" ]] || [[ -n "$VSCODE_IPC_HOOK" ]]; then
        echo "vscode"
        return 0
    fi

    # Check for PyCharm
    if [[ -n "$PYCHARM_HOSTED" ]] || ps aux | grep -q "[p]ycharm"; then
        echo "pycharm"
        return 0
    fi

    # Check for Cursor
    if [[ -n "$CURSOR_PID" ]] || ps aux | grep -q "[c]ursor"; then
        echo "cursor"
        return 0
    fi

    # Check for AntiGravity
    if [[ -n "$ANTIGRAVITY_SESSION" ]] || [[ -n "$DEEPMIND_IDE" ]]; then
        echo "antigravity"
        return 0
    fi

    # Check for Windsorf
    if [[ -n "$WINDSORF_SESSION" ]] || ps aux | grep -q "[w]indsorf"; then
        echo "windsorf"
        return 0
    fi

    # Check for Jupyter
    if [[ -n "$JUPYTER_RUNTIME_DIR" ]] || [[ "$0" == *"jupyter"* ]]; then
        echo "jupyter"
        return 0
    fi

    # No IDE detected
    echo ""
    return 1
}

# Detect project type from directory structure
detect_project_type() {
    local project_path="$1"

    # Check for Jupyter notebooks
    if find "$project_path" -maxdepth 2 -name "*.ipynb" | grep -q .; then
        echo "jupyter"
        return 0
    fi

    # Check for data science indicators
    if [[ -f "$project_path/environment.yml" ]] || \
       find "$project_path" -maxdepth 2 -name "*requirements*.txt" -exec grep -q "pandas\|numpy\|jupyter" {} \;; then
        echo "data-science"
        return 0
    fi

    # Check for web frameworks
    if find "$project_path" -maxdepth 2 -name "*requirements*.txt" -exec grep -q "fastapi\|django\|flask" {} \;; then
        echo "web"
        return 0
    fi

    # Default to standard
    echo "standard"
    return 0
}

# Get the appropriate virtual environment for a project
# Priority: Project Root > Jupyter Managed > IDE Managed > Default Fallback
get_project_venv() {
    local project_path="$1"
    local project_type="${2:-}"
    local ide_name="${3:-}"

    # Auto-detect if not provided
    if [[ -z "$project_type" ]]; then
        project_type=$(detect_project_type "$project_path")
    fi

    if [[ -z "$ide_name" ]]; then
        ide_name=$(detect_ide)
    fi

    log_debug "Resolving venv for project: $project_path (type: $project_type, IDE: $ide_name)"

    # Priority 1: Project Root .venv (always preferred)
    if [[ -d "$project_path/.venv" ]]; then
        log_debug "Using project-local venv: $project_path/.venv"
        echo "$project_path/.venv"
        return 0
    fi

    # Priority 2: Jupyter Managed Venv (for jupyter/data-science projects)
    if [[ "$project_type" == "jupyter" ]] || [[ "$project_type" == "data-science" ]]; then
        local jupyter_venv="$MANAGED_VENVS_DIR/jupyter"
        if [[ -d "$jupyter_venv" ]]; then
            log_debug "Using managed Jupyter venv: $jupyter_venv"
            echo "$jupyter_venv"
            return 0
        else
            log_warn "Jupyter venv not found. Creating at $jupyter_venv..."
            create_managed_venv "jupyter"
            if [[ -d "$jupyter_venv" ]]; then
                echo "$jupyter_venv"
                return 0
            fi
        fi
    fi

    # Priority 3: IDE Managed Venv (IDE-specific environments)
    if [[ -n "$ide_name" ]]; then
        local ide_venv="$MANAGED_VENVS_DIR/$ide_name"
        if [[ -d "$ide_venv" ]]; then
            log_debug "Using managed IDE venv: $ide_venv"
            echo "$ide_venv"
            return 0
        else
            log_warn "IDE venv not found for $ide_name. Creating at $ide_venv..."
            create_managed_venv "$ide_name"
            if [[ -d "$ide_venv" ]]; then
                echo "$ide_venv"
                return 0
            fi
        fi
    fi

    # Priority 4: Default Fallback (keeps host Python clean)
    local default_venv="$MANAGED_VENVS_DIR/default"
    if [[ -d "$default_venv" ]]; then
        log_debug "Using default fallback venv: $default_venv"
        echo "$default_venv"
        return 0
    else
        log_warn "Default venv not found. Creating at $default_venv..."
        create_managed_venv "default"
        if [[ -d "$default_venv" ]]; then
            echo "$default_venv"
            return 0
        fi
    fi

    # Absolute fallback - should never reach here
    log_error "No virtual environment found or created"
    return 1
}

# Create a project-local virtual environment
create_venv() {
    local target_path="$1"
    local python_version="${2:-$DEFAULT_PYTHON_VERSION}"

    log_info "Creating virtual environment at $target_path using Python $python_version..."

    local python_bin="python$python_version"

    # Check if Python version is available
    if ! command -v "$python_bin" >/dev/null 2>&1; then
        log_warn "python$python_version not found, trying python3..."
        python_bin="python3"
        if ! command -v "$python_bin" >/dev/null 2>&1; then
            log_error "No suitable Python found. Please install Python $python_version."
            return 1
        fi
    fi

    # Create venv
    "$python_bin" -m venv "$target_path" || {
        log_error "Failed to create venv at $target_path"
        return 1
    }

    log_success "Virtual environment created at $target_path"

    # Upgrade pip immediately
    log_info "Upgrading pip..."
    "$target_path/bin/pip" install --quiet --upgrade pip setuptools wheel|| log_warn "Failed to upgrade pip"

    return 0
}

# Create a managed virtual environment in ~/.venvs/
create_managed_venv() {
    local venv_name="$1"
    local python_version="${2:-$DEFAULT_PYTHON_VERSION}"
    local target_path="$MANAGED_VENVS_DIR/$venv_name"

    # Create managed venvs directory if needed
    mkdir -p "$MANAGED_VENVS_DIR"

    log_info "Creating managed venv: $venv_name"

    # Create the venv
    create_venv "$target_path" "$python_version" || return 1

    # Install environment-specific packages
    case "$venv_name" in
        jupyter|data-science)
            log_info "Installing Jupyter packages..."
            "$target_path/bin/pip" install --quiet $IDE_DATA_SCIENCE_PACKAGES || \
                log_warn "Failed to install some Jupyter packages"
            ;;
        vscode|pycharm|cursor|antigravity|windsorf)
            log_info "Installing IDE common packages..."
            "$target_path/bin/pip" install --quiet $IDE_COMMON_PACKAGES || \
                log_warn "Failed to install some IDE packages"
            ;;
        default)
            log_info "Installing common packages for default venv..."
            "$target_path/bin/pip" install --quiet $IDE_COMMON_PACKAGES || \
                log_warn "Failed to install some common packages"
            ;;
    esac

    log_success "Managed venv created: $venv_name"
    return 0
}

# Initialize all managed virtual environments
init_managed_venvs() {
    log_info "Initializing managed virtual environments..."

    mkdir -p "$MANAGED_VENVS_DIR"

    # Create default fallback venv (always needed)
    if [[ ! -d "$MANAGED_VENVS_DIR/default" ]]; then
        log_info "Creating default fallback venv..."
        create_managed_venv "default"
    fi

    # Create Jupyter venv if requested
    if [[ "${INIT_JUPYTER_VENV:-true}" == "true" ]]; then
        if [[ ! -d "$MANAGED_VENVS_DIR/jupyter" ]]; then
            log_info "Creating Jupyter venv..."
            create_managed_venv "jupyter"
        fi
    fi

    # Create IDE venvs based on detected or configured IDEs
    for ide in vscode pycharm cursor antigravity windsorf; do
        local var_name="INIT_${ide^^}_VENV"
        if [[ "${!var_name:-false}" == "true" ]] && [[ ! -d "$MANAGED_VENVS_DIR/$ide" ]]; then
            log_info "Creating $ide venv..."
            create_managed_venv "$ide"
        fi
    done

    log_success "Managed virtual environments initialized"
    list_managed_venvs
}

# List all managed virtual environments
list_managed_venvs() {
    log_info "Managed virtual environments in $MANAGED_VENVS_DIR:"

    if [[ ! -d "$MANAGED_VENVS_DIR" ]]; then
        log_warn "No managed venvs directory found"
        return 1
    fi

    local count=0
    for venv_dir in "$MANAGED_VENVS_DIR"/*; do
        if [[ -d "$venv_dir" ]] && [[ -f "$venv_dir/bin/python" ]]; then
            local venv_name=$(basename "$venv_dir")
            local python_version=$("$venv_dir/bin/python" --version 2>&1 | cut -d' ' -f2)
            echo "  - $venv_name (Python $python_version)"
            ((count++))
        fi
    done

    if [[ $count -eq 0 ]]; then
        log_warn "No managed venvs found. Run 'pem init-venvs' to create them."
    else
        echo "Total: $count managed environment(s)"
    fi
}

# Export functions for use in other scripts
export -f detect_ide detect_project_type get_project_venv create_venv create_managed_venv init_managed_venvs list_managed_venvs
