# CHANGELOG

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- **Modernized GitHub Actions CI/CD**:  - Release-drafter workflow for automated changelog generation
  - Version-bump workflow for manual semantic version control
  - Expanded CI matrix for cross-platform testing (Ubuntu 20.04/22.04/24.04, macOS 12/14, Windows WSL2)
  - Multiple Python version testing (3.10, 3.11, 3.12, 3.13)
  - Test result artifact uploads
- **Package Manager Abstraction**: Universal package manager interface (`pkg-manager.sh`)
  - Supports: apt, dnf, yum, pacman, brew, choco, zypper, apk
  - Functions: install, check, update, remove, search
  - Auto-detection with manual override support
- **Dependency Version Pinning**: All project templates now have pinned dependency versions
  - `web/requirements.txt`: FastAPI stack with security and testing tools
  - `devops/requirements.txt`: Ansible, cloud SDKs, container tools
  - `jupyter/requirements.txt`: JupyterLab, data science, visualization packages
  - `data-science/environment.yml`: Conda environment with version constraints
  - `standard/pyproject.toml`: Development dependencies with optional-dependencies
- **Unit Testing Infrastructure**:
  - bats-core test framework setup
  - Unit tests for `os-detector.sh`, `config.sh`, `pkg-manager.sh`
  - Makefile targets: `test-unit`, `test-integration`, `test-all`, `test-coverage`
  - Testing documentation in `tests/TESTING.md`

### Changed
- **CI/CD**: Updated GitHub Actions to latest versions (checkout@v4, setup-python@v5, gh-release@v2)
- **Release workflow**: Enhanced with proper asset packaging and SHA256 checksums
- **CI matrix**: Expanded from 2 OS to 6 OS versions with 4 Python versions (optimized with exclusions)
- **Makefile**: Enhanced with comprehensive testing targets and coverage support
- **CONTRIBUTING.md**: Updated with conventional commits guide and PR labeling instructions

### Fixed
- **Critical**: Fixed `.gitignore` blocking `scripts/lib/` directory
  - Changed `lib/` to `/lib/` to only ignore root-level build directories
  - Unblocks repository access for new users cloning the project

## [1.0.0] - 2025-11-21

### Added
- **Unified CLI**: Single `pem` entry point for all commands.
- **Cross-Platform Support**: Native support for Linux (Debian/RHEL/Arch), macOS, and Windows WSL2.
- **Advanced Venv Management**: Priority-based selection (Project > Jupyter > IDE).
- **Configuration**: `config.env` for customizing paths, analytics, and default packages.
- **IDE Integration**: Auto-injection of VS Code settings; templates for PyCharm, Cursor, Jupyter.
- **Security**: `pem scan` for vulnerability auditing via `pip-audit`.
- **Health Checks**: `pem doctor` for system diagnostics.
- **Shell Completion**: Bash/Zsh completion script.
- **Uninstall**: `make uninstall` target.

### Changed
- Refactored entire codebase from monolithic scripts to modular libraries.
- Enforced strict "Clean Host" policy.
- Default Python version set to 3.12 (configurable).
- Removed all rich graphical icons (emojis) for cleaner terminal output.

### Fixed
- Fixed `SCRIPT_DIR` variable scope issues in `init.sh`.
- Fixed IDE environment detection logic in `venv-manager.sh`.

---

**Note**: Going forward, changelogs will be automatically generated from pull requests using [release-drafter](https://github.com/release-drafter/release-drafter).