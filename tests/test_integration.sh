#!/usr/bin/env bash

# Integration Test Suite
# Tests core functionality of the Python Environment Manager

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"
SCRIPTS_DIR="$ROOT_DIR/scripts"

# Setup test environment
TEST_DIR=$(mktemp -d)
export HOME="$TEST_DIR"
mkdir -p "$HOME/.local/share/python-env-manager"
mkdir -p "$HOME/.config/python-env-manager"

echo "🧪 Starting Integration Tests..."
echo "Test Directory: $TEST_DIR"

# Test 1: OS Detection
echo "------------------------------------------------"
echo "Test 1: OS Detection"
source "$SCRIPTS_DIR/utils/os-detector.sh"
if [[ "$OS_TYPE" == "unknown" ]]; then
    echo "❌ OS Detection Failed"
    exit 1
else
    echo "✅ OS Detected: $OS_TYPE ($OS_DISTRO)"
fi

# Test 2: Project Registry
echo "------------------------------------------------"
echo "Test 2: Project Registry"
source "$SCRIPTS_DIR/utils/project-registry.sh"
init_project_registry

PROJECT_PATH="$TEST_DIR/my-project"
mkdir -p "$PROJECT_PATH"
touch "$PROJECT_PATH/requirements.txt"

register_project "test-project" "standard" "$PROJECT_PATH"
if list_registered_projects | grep -q "test-project"; then
    echo "✅ Project Registered Successfully"
else
    echo "❌ Project Registration Failed"
    exit 1
fi

# Test 3: Template Installation
echo "------------------------------------------------"
echo "Test 3: Template Installation"
source "$SCRIPTS_DIR/project-templates/install-templates.sh"
TEMPLATE_TEST_DIR="$TEST_DIR/template-test"
mkdir -p "$TEMPLATE_TEST_DIR"

install_template "standard" "$TEMPLATE_TEST_DIR" "test-app"

if [[ -f "$TEMPLATE_TEST_DIR/pyproject.toml" ]]; then
    if grep -q "test-app" "$TEMPLATE_TEST_DIR/pyproject.toml"; then
        echo "✅ Template Installed and Configured"
    else
        echo "❌ Template Variable Replacement Failed"
        exit 1
    fi
else
    echo "❌ Template File Copy Failed"
    exit 1
fi

# Test 4: Analytics
echo "------------------------------------------------"
echo "Test 4: Analytics"
source "$SCRIPTS_DIR/utils/analytics.sh"
track_event "command" "test_command"
if grep -q "test_command" "$HOME/.local/share/python-env-manager/analytics/stats.json"; then
    echo "✅ Analytics Event Tracked"
else
    echo "❌ Analytics Tracking Failed"
    exit 1
fi

echo "------------------------------------------------"
echo "🎉 All Integration Tests Passed!"
rm -rf "$TEST_DIR"
