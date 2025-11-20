# Bats Testing Setup

## Installation

### Linux (Debian/Ubuntu)
```bash
sudo apt-get install bats
```

### Linux (Fedora/RHEL)
```bash
sudo dnf install bats
```

### macOS
```bash
brew install bats-core
```

### From NPM (All platforms)
```bash
npm install -g bats
```

### From Source
```bash
git clone https://github.com/bats-core/bats-core.git
cd bats-core
sudo ./install.sh /usr/local
```

## Running Tests

### Run all unit tests
```bash
make test-unit
```

### Run specific test file
```bash
bats tests/unit/test_os_detector.bats
```

### Run all tests (unit + integration)
```bash
make test-all
```

### Run with coverage (requires kcov)
```bash
make test-coverage
```

## Test Structure

- `tests/unit/` - Unit tests for individual library functions
- `tests/integration/` - Integration tests for end-to-end workflows
- `tests/fixtures/` - Test data and mock files

## Writing Tests

Example test file:
```bash
#!/usr/bin/env bats

setup() {
    # Run before each test
    source "$BATS_TEST_DIRNAME/../../scripts/lib/mylib.sh"
}

teardown() {
    # Run after each test
    # Clean up temporary files
}

@test "description of test" {
    run my_function "arg1" "arg2"
    [[ "$status" -eq 0 ]]
    [[ "$output" == *"expected"* ]]
}
```

## Coverage

Install kcov for code coverage:
```bash
# Ubuntu/Debian
sudo apt-get install kcov

# macOS
brew install kcov

# From source
git clone https://github.com/SimonKagstrom/kcov.git
cd kcov
mkdir build && cd build
cmake ..
make
sudo make install
```
