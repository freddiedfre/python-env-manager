#!/usr/bin/env bash

# Demo Workflow
# Demonstrates the capabilities of PEM.

# Ensure pem is in path or alias it
PEM_BIN="../bin/pem"

echo "Starting PEM Demo..."

# 1. Check System
echo "Checking system health..."
$PEM_BIN doctor

# 2. Create a Web Project
echo "Creating a new web project..."
$PEM_BIN init demo-web web ./demo-web

# 3. List Projects
echo "Listing projects..."
$PEM_BIN list

# 4. Scan for Security
echo "Scanning project..."
$PEM_BIN scan ./demo-web

# 5. Cleanup
echo "Cleaning up..."
rm -rf ./demo-web

echo "Demo Complete!"
