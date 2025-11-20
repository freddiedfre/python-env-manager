# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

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