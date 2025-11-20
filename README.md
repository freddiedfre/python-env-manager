# Python Environment Manager (PEM)

![CI](https://github.com/freddiedfre/python-env-manager/workflows/CI/badge.svg)
![License](https://img.shields.io/badge/License-MIT-blue.svg)
![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20macOS%20%7C%20Windows-lightgrey)

**PEM** is a production-grade, cross-platform Python environment management system designed to keep your host system clean while providing flexible, robust development environments.

## 🚀 Key Features

- **Clean Host Strategy**: Never pollutes your global Python installation.
- **Unified CLI**: Single entry point `pem` for all operations.
- **Smart Venv Management**: Automatically selects the best virtual environment (Project Root > Jupyter > IDE).
- **Battery-Included Configs**: Auto-injects production-ready VS Code settings (Linting, Formatting, Debugging).
- **Strict Version Control**: Enforces LTS Python versions (Default: 3.12) with backward compatibility.
- **Cross-Platform**: Native support for Linux, macOS, and Windows (WSL2).
- **Production Ready**: Built-in security scanning, analytics, and backups.
- **Configurable**: Customize default packages, paths, and behavior via `config.env`.

## 📥 Installation

1.  **Clone the repository**:
    ```bash
    git clone https://github.com/freddiedfre/python-env-manager.git
    cd python-env-manager
    ```

2.  **Install**:
    ```bash
    make install
    ```
    *This installs `pem` to `~/.local/bin` and sets up configuration.*

3.  **Shell Completion (Optional)**:
    Add the following to your `.bashrc` or `.zshrc`:
    ```bash
    source ~/.local/share/python-env-manager/scripts/utils/completion.sh
    ```

## 🛠️ Usage

### Initialize a Project
```bash
pem init my-app standard
```
*Creates a new project with a `.venv`, installs dependencies, and configures VS Code.*

### List Projects
```bash
pem list
```

### Check System Health
```bash
pem doctor
```

### Scan for Vulnerabilities
```bash
pem scan
```

### Manage Backups
```bash
pem backup
```

## 📚 Documentation

- [Setup Guide](docs/setup-guide.md)
- [Architecture & Design](docs/architecture.md)
- [Command Reference](docs/commands.md)
- [IDE Integration](docs/ide-integration.md)
- [Advanced Usage](docs/advanced-usage.md)
- [Troubleshooting](docs/troubleshooting.md)
- [Contributing](docs/contributing.md)

## 🤝 Contributing

We welcome contributions! Please see [CONTRIBUTING.md](docs/contributing.md) for details.
