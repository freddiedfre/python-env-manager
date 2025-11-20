#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$SCRIPT_DIR/os-detector.sh" ]; then
    source "$SCRIPT_DIR/os-detector.sh"
fi

# Use XDG standard or OS equivalent
if [[ "$OS_TYPE" == "macos" ]]; then
    PROJECT_REGISTRY_DIR="$HOME/Library/Application Support/python-env-manager"
elif [[ "$OS_TYPE" == "windows" ]]; then
    PROJECT_REGISTRY_DIR="$HOME/.local/share/python-env-manager" # WSL
else
    PROJECT_REGISTRY_DIR="$HOME/.local/share/python-env-manager"
fi

PROJECT_REGISTRY_FILE="$PROJECT_REGISTRY_DIR/projects.json"
PROJECT_REGISTRY_BACKUP_DIR="$PROJECT_REGISTRY_DIR/backups"
LOCK_FILE="$PROJECT_REGISTRY_DIR/registry.lock"
PROJECT_REGISTRY_VERSION="1.1.0"

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() { echo -e "${BLUE}ℹ️  $1${NC}"; }
log_success() { echo -e "${GREEN}✅ $1${NC}"; }
log_warning() { echo -e "${YELLOW}⚠️  $1${NC}"; }
log_error() { echo -e "${RED}❌ $1${NC}"; }

# Initialize project registry
init_project_registry() {
    mkdir -p "$PROJECT_REGISTRY_DIR" "$PROJECT_REGISTRY_BACKUP_DIR"

    if [[ ! -f "$PROJECT_REGISTRY_FILE" ]]; then
        cat > "$PROJECT_REGISTRY_FILE" << EOF
{
  "version": "$PROJECT_REGISTRY_VERSION",
  "created": "$(date -Iseconds)",
  "last_updated": "$(date -Iseconds)",
  "metadata": {
    "total_projects": 0,
    "environment_manager_version": "1.1.0"
  },
  "projects": {},
  "statistics": {
    "total_projects": 0,
    "projects_by_type": {},
    "last_cleanup": null,
    "total_activations": 0
  }
}
EOF
        log_success "Initialized project registry v$PROJECT_REGISTRY_VERSION"
    fi

    # Create backup
    backup_registry --silent
}

# Acquire lock
acquire_lock() {
    exec 200>"$LOCK_FILE"
    flock -w 10 200 || { log_error "Failed to acquire lock on registry"; exit 1; }
}

# Release lock
release_lock() {
    flock -u 200
}

# Backup registry
backup_registry() {
    local silent=${1:-false}

    if [[ ! -f "$PROJECT_REGISTRY_FILE" ]]; then
        [[ "$silent" != "true" ]] && log_error "No registry file found to backup"
        return 1
    fi

    local backup_file="$PROJECT_REGISTRY_BACKUP_DIR/projects_$(date +%Y%m%d_%H%M%S).json"
    if cp "$PROJECT_REGISTRY_FILE" "$backup_file"; then
        [[ "$silent" != "true" ]] && log_success "Registry backed up: $(basename "$backup_file")"

        # Clean up old backups (keep last 10)
        ls -t "$PROJECT_REGISTRY_BACKUP_DIR"/projects_*.json 2>/dev/null | tail -n +11 | xargs -r rm -f
    else
        [[ "$silent" != "true" ]] && log_error "Failed to backup registry"
        return 1
    fi
}

# Register a new project
register_project() {
    local project_name="$1"
    local project_type="$2"
    local project_path="$3"

    if [[ -z "$project_name" || -z "$project_type" || -z "$project_path" ]]; then
        log_error "Missing required parameters for project registration"
        return 1
    fi

    # Cross-platform realpath
    local absolute_path=$(python3 -c "import os; print(os.path.abspath('$project_path'))")

    init_project_registry
    acquire_lock

    # Check if project already exists
    if jq -e --arg path "$absolute_path" '.projects | has($path)' "$PROJECT_REGISTRY_FILE" >/dev/null; then
        log_warning "Project already registered: $project_name"
        release_lock
        return 0
    fi

    # Get project metadata
    local python_version=$(python3 --version 2>/dev/null | cut -d' ' -f2 || echo "unknown")
    local has_requirements=$([[ -f "$absolute_path/requirements.txt" ]] && echo "true" || echo "false")
    local has_pyproject=$([[ -f "$absolute_path/pyproject.toml" ]] && echo "true" || echo "false")
    local has_git=$([[ -d "$absolute_path/.git" ]] && echo "true" || echo "false")

    local temp_file=$(mktemp)
    if ! jq --arg name "$project_name" \
            --arg type "$project_type" \
            --arg path "$absolute_path" \
            --arg created "$(date -Iseconds)" \
            --arg python_version "$python_version" \
            --arg has_requirements "$has_requirements" \
            --arg has_pyproject "$has_pyproject" \
            --arg has_git "$has_git" \
            '.projects[$path] = {
                "name": $name,
                "type": $type,
                "created": $created,
                "last_accessed": $created,
                "access_count": 0,
                "metadata": {
                    "python_version": $python_version,
                    "has_requirements": ($has_requirements | test("true")),
                    "has_pyproject": ($has_pyproject | test("true")),
                    "git_repo": ($has_git | test("true"))
                }
             } | .last_updated = "$(date -Iseconds)"' \
            "$PROJECT_REGISTRY_FILE" > "$temp_file"; then
        log_error "Failed to register project"
        rm -f "$temp_file"
        release_lock
        return 1
    fi

    mv "$temp_file" "$PROJECT_REGISTRY_FILE"
    update_statistics
    release_lock
    log_success "Registered project: $project_name ($project_type) at $absolute_path"
}

# Update project access time
update_project_access() {
    local project_path="$1"
    local absolute_path=$(python3 -c "import os; print(os.path.abspath('$project_path'))")

    if [[ ! -f "$PROJECT_REGISTRY_FILE" ]]; then
        return 1
    fi

    acquire_lock
    local temp_file=$(mktemp)
    if jq --arg path "$absolute_path" \
          --arg accessed "$(date -Iseconds)" \
          'if .projects[$path] then
            .projects[$path].last_accessed = $accessed |
            .projects[$path].access_count = (.projects[$path].access_count // 0) + 1 |
            .last_updated = "$(date -Iseconds)" |
            .statistics.total_activations = (.statistics.total_activations // 0) + 1
           else . end' \
          "$PROJECT_REGISTRY_FILE" > "$temp_file"; then
        mv "$temp_file" "$PROJECT_REGISTRY_FILE"
    else
        rm -f "$temp_file"
        release_lock
        return 1
    fi
    release_lock
}

# Find project by name or path
find_project() {
    local search_term="$1"

    if [[ ! -f "$PROJECT_REGISTRY_FILE" ]]; then
        return 1
    fi

    # Search by exact path first
    local absolute_search=$(python3 -c "import os; print(os.path.abspath('$search_term'))" 2>/dev/null || echo "")
    if [[ -n "$absolute_search" ]]; then
        jq -r --arg path "$absolute_search" '.projects | to_entries[] | select(.key == $path) | .key' "$PROJECT_REGISTRY_FILE"
        return
    fi

    # Search by name (exact match)
    local exact_match=$(jq -r --arg name "$search_term" '.projects | to_entries[] | select(.value.name == $name) | .key' "$PROJECT_REGISTRY_FILE")
    if [[ -n "$exact_match" ]]; then
        echo "$exact_match"
        return
    fi

    # Search by name (partial match)
    jq -r --arg name "$search_term" '.projects | to_entries[] | select(.value.name | contains($name)) | .key' "$PROJECT_REGISTRY_FILE"
}

# List all registered projects with details
list_registered_projects() {
    if [[ ! -f "$PROJECT_REGISTRY_FILE" ]]; then
        echo "No projects registered"
        return 1
    fi

    jq -r '.projects | to_entries[] | "\(.value.name)|\(.value.type)|\(.key)|\(.value.created)|\(.value.last_accessed)|\(.value.access_count)//0|\(.value.metadata.python_version)|\(.value.metadata.git_repo)"' "$PROJECT_REGISTRY_FILE"
}

# Get project statistics
get_project_statistics() {
    if [[ ! -f "$PROJECT_REGISTRY_FILE" ]]; then
        echo "No registry found"
        return 1
    fi

    jq '.statistics' "$PROJECT_REGISTRY_FILE"
}

# Update statistics
update_statistics() {
    if [[ ! -f "$PROJECT_REGISTRY_FILE" ]]; then
        return 1
    fi

    local temp_file=$(mktemp)
    jq '.statistics.total_projects = (.projects | length) |
        .statistics.projects_by_type = (.projects | to_entries | group_by(.value.type) | map({(.[0].value.type): length}) | add) // {} |
        .statistics.last_updated = "$(date -Iseconds)"' \
        "$PROJECT_REGISTRY_FILE" > "$temp_file" && \
    mv "$temp_file" "$PROJECT_REGISTRY_FILE"
}

# Clean up old projects (remove from registry if directory doesn't exist)
cleanup_registry() {
    local dry_run=${1:-false}
    local removed_count=0

    if [[ ! -f "$PROJECT_REGISTRY_FILE" ]]; then
        log_error "No registry found"
        return 1
    fi

    log_info "Cleaning up project registry..."

    # Create a list of projects to remove
    local projects_to_remove=()
    while IFS='|' read -r name type path created accessed; do
        if [[ ! -d "$path" ]]; then
            projects_to_remove+=("$path")
        fi
    done < <(list_registered_projects)

    if [[ ${#projects_to_remove[@]} -eq 0 ]]; then
        log_success "No orphaned projects found"
        return 0
    fi

    log_warning "Found ${#projects_to_remove[@]} orphaned projects"

    if [[ "$dry_run" == "true" ]]; then
        for path in "${projects_to_remove[@]}"; do
            log_info "Would remove: $path"
        done
        return 0
    fi

    acquire_lock
    # Remove projects
    local temp_file=$(mktemp)
    cp "$PROJECT_REGISTRY_FILE" "$temp_file"

    for path in "${projects_to_remove[@]}"; do
        if jq "del(.projects[\"$path\"])" "$temp_file" > "${temp_file}.tmp"; then
            mv "${temp_file}.tmp" "$temp_file"
            ((removed_count++))
            log_success "Removed orphaned project: $path"
        fi
    done

    if [[ $removed_count -gt 0 ]]; then
        mv "$temp_file" "$PROJECT_REGISTRY_FILE"
        update_statistics
        log_success "Cleaned up $removed_count orphaned projects"
    else
        rm -f "$temp_file"
    fi
    release_lock
}

# Export project registry
export_registry() {
    local output_file="${1:-python_projects_export_$(date +%Y%m%d_%H%M%S).json}"

    if [[ ! -f "$PROJECT_REGISTRY_FILE" ]]; then
        log_error "No registry found"
        return 1
    fi

    if cp "$PROJECT_REGISTRY_FILE" "$output_file"; then
        log_success "Registry exported to: $output_file"
    else
        log_error "Failed to export registry"
        return 1
    fi
}

# Import project registry
import_registry() {
    local input_file="$1"

    if [[ ! -f "$input_file" ]]; then
        log_error "Input file not found: $input_file"
        return 1
    fi

    # Validate JSON
    if ! jq empty "$input_file" 2>/dev/null; then
        log_error "Invalid JSON file"
        return 1
    fi

    backup_registry
    acquire_lock
    if cp "$input_file" "$PROJECT_REGISTRY_FILE"; then
        log_success "Registry imported from: $input_file"
        update_statistics
    else
        log_error "Failed to import registry"
        release_lock
        return 1
    fi
    release_lock
}

# Get project info
get_project_info() {
    local project_path="$1"
    local absolute_path=$(python3 -c "import os; print(os.path.abspath('$project_path'))")

    if [[ ! -f "$PROJECT_REGISTRY_FILE" ]]; then
        return 1
    fi

    jq -r --arg path "$absolute_path" '.projects[$path] | "\(.name)|\(.type)|\(.created)|\(.last_accessed)|\(.access_count)//0|\(.metadata.python_version)|\(.metadata.git_repo)"' "$PROJECT_REGISTRY_FILE"
}

# Main function for command line usage
main() {
    case "${1:-}" in
        "--init"|"-i")
            init_project_registry
            ;;
        "--backup"|"-b")
            backup_registry
            ;;
        "--list"|"-l")
            printf "%-20s %-15s %-40s %-12s %-6s %-10s %-8s\n" "NAME" "TYPE" "PATH" "LAST ACCESS" "COUNT" "PYTHON" "GIT"
            echo "----------------------------------------------------------------------------------------------------------------------"
            list_registered_projects | while IFS='|' read -r name type path accessed count python git; do
                # Format last accessed time
                accessed_display=$(echo "$accessed" | cut -d'T' -f1)
                # Shorten path for display
                short_path=$(echo "$path" | sed "s|$HOME|~|")
                printf "%-20s %-15s %-40s %-12s %-6s %-10s %-8s\n" \
                    "$name" "$type" "$short_path" "$accessed_display" "${count:-0}" "${python:-unknown}" "${git:-false}"
            done
            ;;
        "--stats"|"-s")
            get_project_statistics | jq .
            ;;
        "--cleanup"|"-c")
            cleanup_registry "${2:-false}"
            ;;
        "--export"|"-e")
            export_registry "$2"
            ;;
        "--import"|"-m")
            import_registry "$2"
            ;;
        "--find"|"-f")
            find_project "$2"
            ;;
        "--info"|"-I")
            get_project_info "$2"
            ;;
        "--help"|"-h")
            cat << EOF
Project Registry Management v$PROJECT_REGISTRY_VERSION

Usage: $0 [OPTION] [ARGUMENT]

Options:
  -i, --init          Initialize project registry
  -b, --backup        Backup registry
  -l, --list          List all projects with details
  -s, --stats         Show statistics
  -c, --cleanup [dry-run] Clean up orphaned projects
  -e, --export [file] Export registry to file
  -m, --import [file] Import registry from file
  -f, --find [name]   Find project by name or path
  -I, --info [path]   Get detailed project information
  -h, --help          Show this help

Examples:
  $0 --init
  $0 --list
  $0 --find my-project
  $0 --cleanup true
  $0 --export my_projects.json
  $0 --info /path/to/project
EOF
            ;;
        *)
            log_error "Unknown option: $1"
            echo "Use --help for usage information"
            return 1
            ;;
    esac
}

# If script is executed directly, run main function
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
else
    # Export functions when sourced
    export -f init_project_registry
    export -f backup_registry
    export -f register_project
    export -f update_project_access
    export -f find_project
    export -f list_registered_projects
    export -f get_project_statistics
    export -f cleanup_registry
    export -f export_registry
    export -f import_registry
    export -f get_project_info
fi