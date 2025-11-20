#!/usr/bin/env bash

# Integration Test: CLI
# Tests the full 'pem' workflow.

set -e

# Setup
TEST_DIR=$(mktemp -d)
export HOME="$TEST_DIR"
export XDG_DATA_HOME="$TEST_DIR/.local/share"
export XDG_CONFIG_HOME="$TEST_DIR/.config"
export PATH="$PWD/bin:$PATH"

mkdir -p "$XDG_DATA_HOME/python-env-manager"
mkdir -p "$XDG_CONFIG_HOME/python-env-manager"

echo "🧪 Starting CLI Integration Tests..."

# 1. Test Init
echo "------------------------------------------------"
echo "Test 1: pem init"
pem init my-project standard "$TEST_DIR/my-project"
if [[ -d "$TEST_DIR/my-project" ]]; then
    echo "✅ Project created"
else
    echo "❌ Project creation failed"
    exit 1
fi

# 2. Test List
echo "------------------------------------------------"
echo "Test 2: pem list"
if pem list | grep -q "my-project"; then
    echo "✅ Project listed"
else
    echo "❌ Project listing failed"
    exit 1
fi

# 3. Test Doctor
echo "------------------------------------------------"
echo "Test 3: pem doctor"
if pem doctor; then
    echo "✅ Doctor check passed"
else
    echo "❌ Doctor check failed"
    exit 1
fi

# 4. Test Backup
echo "------------------------------------------------"
echo "Test 4: pem backup"
pem backup create
if ls "$XDG_DATA_HOME/python-env-manager/backups"/*.tar.gz 1> /dev/null 2>&1; then
    echo "✅ Backup created"
else
    echo "❌ Backup failed"
    exit 1
fi

echo "------------------------------------------------"
echo "🎉 All CLI Tests Passed!"
rm -rf "$TEST_DIR"
