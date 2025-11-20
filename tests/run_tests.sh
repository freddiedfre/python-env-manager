#!/usr/bin/env bash

# Test Runner
# Executes all unit and integration tests.

set -e

echo "🚀 Running Test Suite..."

# Unit Tests
echo ""
echo "📦 Unit Tests"
for test_script in tests/unit/*.sh; do
    if [[ -f "$test_script" ]]; then
        echo "Running $test_script..."
        bash "$test_script"
    fi
done

# Integration Tests
echo ""
echo "🔗 Integration Tests"
for test_script in tests/integration/*.sh; do
    if [[ -f "$test_script" ]]; then
        echo "Running $test_script..."
        bash "$test_script"
    fi
done

echo ""
echo "✅ Test Suite Completed Successfully"
