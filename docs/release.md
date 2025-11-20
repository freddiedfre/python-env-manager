# Release Guide: Python Environment Manager v1.1.0

> **Official Release Preparation**
> Date: 2025-11-21
> Version: 1.1.0
> Release Type: Minor (Feature Release)

---

## Pre-Release Checklist

- [x] All Priority 1 features implemented
- [x] Testing infrastructure established
- [x] Documentation updated
- [x] Virtual environment enhancements complete
- [x] GitHub Actions workflows configured
- [ ] All changes committed with conventional commits
- [ ] Version bumped
- [ ] Git tag created
- [ ] Release notes reviewed

---

## Conventional Commit Messages

The following commit messages are prepared for creating the release. Execute them in order:

### 1. Fix: Setup Script Permissions

```bash
git add setup.sh bin/pem scripts/ tests/
git commit -m "fix: add execute permissions to all shell scripts

- Fixed 'Permission denied' error for setup.sh
- Added execute permissions to all scripts in scripts/ and tests/
- Ensures 'make install' works correctly on fresh clone

Fixes: Installation failure on clean repository clone
BREAKING CHANGE: None"
```

---

### 2. Feat: Package Manager Abstraction

```bash
git add scripts/lib/pkg-manager.sh bin/pem
git commit -m "feat: add universal package manager abstraction layer

- Support for 8 package managers (apt, dnf, yum, pacman, brew, choco, zypper, apk)
- Unified interface: pkg_install, pkg_is_installed, pkg_update, pkg_remove, pkg_search
- Automatic detection with manual override support
- Enables cross-platform compatibility

Resolves: #Priority1-PackageManagement"
```

---

### 3. Feat: Dependency Version Pinning

```bash
git add scripts/project-templates/
git commit -m "feat: add dependency version pinning to all project templates

- Web template: FastAPI stack with security, testing, and code quality tools (25 packages)
- DevOps template: Ansible, cloud SDKs (AWS/GCP/Azure), container tools (27 packages)
- Jupyter template: JupyterLab, data science, visualization, performance tools (19 packages)
- Data Science template: Conda environment with pinned versions
- Standard template: Comprehensive dev dependencies in pyproject.toml

BREAKING CHANGE: Templates now use version constraints (>=x.y.z,<a.b.c) which may require dependency updates for existing projects"
```

---

### 4. Feat: Enhanced Virtual Environment Management

```bash
git add scripts/lib/venv-manager.sh scripts/create-ide-envs.sh bin/pem
git commit -m "feat: implement IDE-aware virtual environment management with clean host strategy

- Automatic IDE detection (vscode, pycharm, cursor, antigravity, windsorf, jupyter)
- Automatic project type detection (jupyter, data-science, web, standard)
- Managed venvs in ~/.venvs/* (default, jupyter, vscode, pycharm, cursor, antigravity, windsorf)
- Priority-based venv resolution: Project Root > Jupyter Managed > IDE Managed > Default Fallback
- Host Python isolation: all pip installs go to managed venvs, never to system Python
- New CLI commands: 'pem init-venvs' and 'pem list-venvs'

Resolves: #CleanHostStrategy #IDEIntegration"
```

---

### 5. Feat: Testing Infrastructure with Bats

```bash
git add tests/unit/ tests/TESTING.md Makefile
git commit -m "feat: establish bats-core testing infrastructure

- Unit tests for os-detector, config, and pkg-manager libraries
- Enhanced Makefile with test-unit, test-integration, test-all, test-coverage targets
- Comprehensive testing documentation in tests/TESTING.md
- Code coverage support with kcov

Resolves: #Priority1-Testing"
```

---

### 6. CI: Modernize GitHub Actions Workflows

```bash
git add .github/
git commit -m "ci: modernize GitHub Actions with semantic release automation

- Release-drafter: automated changelog generation from PRs with semantic versioning
- Version-bump: manual workflow for semantic version control (major/minor/patch)
- Enhanced release workflow: asset packaging, SHA256 checksums, automated release notes
- Expanded CI matrix: 6 OS versions × 4 Python versions (Ubuntu 20.04/22.04/24.04, macOS 12/14, Windows WSL2)
- Updated to latest actions: checkout@v4, setup-python@v5, gh-release@v2

Resolves: #Priority1-CI/CD"
```

---

### 7. Fix: Critical .gitignore Blocking Issue

```bash
git add .gitignore
git commit -m "fix!: correct .gitignore to prevent blocking scripts/lib/ directory

- Changed 'lib/' to '/lib/' to only ignore root-level build directories
- Ensures scripts/lib/ is tracked and accessible
- Unblocks repository for new users cloning the project

BREAKING CHANGE: Existing clones may need to re-add scripts/lib/ files
Fixes: #CriticalBlockingIssue"
```

---

### 8. Docs: Update Contributing Guide and Changelog

```bash
git add docs/contributing.md CHANGELOG.md
git commit -m "docs: update CONTRIBUTING.md with conventional commits and PR labeling

- Added conventional commits guide with examples
- Documented PR labeling for semantic versioning
- Updated development workflow instructions
- Added comprehensive unreleased changes to CHANGELOG.md

Resolves: #Documentation"
```

---

## Creating the Release

### Step 1: Execute All Commits

Run all the conventional commit commands listed above in order. This creates a clean, semantic Git history.

### Step 2: Use Version Bump Workflow

**Via GitHub UI:**
1. Go to: `Actions` → `Version Bump` → `Run workflow`
2. Select branch: `main`
3. Select version type: `minor` (for v1.1.0)
4. Click: `Run workflow`

**The workflow will automatically:**
- ✅ Bump version in `bin/pem` from 1.0.0 → 1.1.0
- ✅ Create git tag `v1.1.0`
- ✅ Push changes and tags to main
- ✅ Trigger release workflow

**Via Command Line (Alternative):**
```bash
# Update version manually in bin/pem
sed -i 's/VERSION="1.0.0"/VERSION="1.1.0"/' bin/pem

# Commit version bump
git add bin/pem
git commit -m "chore(release): bump version to 1.1.0"

# Create and push tag
git tag -a v1.1.0 -m "Release v1.1.0

Features:
- Enhanced virtual environment management with IDE awareness
- Package manager abstraction for cross-platform support
- Dependency version pinning in all templates
- Bats-core testing infrastructure
- Modernized GitHub Actions CI/CD

Fixes:
- Critical .gitignore blocking issue
- Setup script permissions

See CHANGELOG.md for full details"

git push origin main --tags
```

---

### Step 3: Monitor Release Workflow

After pushing the tag, the release workflow automatically:

1. **Packages Release Assets:**
   - Creates `pem-1.1.0.tar.gz` with all scripts, configs, docs
   - Generates SHA256 checksums

2. **Generates Changelog:**
   - Uses `release-changelog-builder-action`
   - Categorizes changes by type (Features, Fixes, Maintenance, etc.)
   - Includes contributor attribution

3. **Creates GitHub Release:**
   - Title: "v1.1.0"
   - Auto-generated release notes
   - Attached assets: tarball + checksums
   - Published as latest release

**Monitor Progress:**
```bash
# Watch workflow status
gh run watch

# Or check GitHub UI
# https://github.com/freddiedfre/python-env-manager/actions
```

---

### Step 4: Review and Publish

1. Go to: `Releases` → `Drafts`
2. Review auto-generated release notes
3. Edit if needed (add highlights, breaking changes, migration notes)
4. Click: `Publish release`

---

## Post-Release Tasks

### 1. Announce Release

Create announcement with key highlights:

```markdown
# 🎉 Python Environment Manager v1.1.0 Released!

## Highlights

### 🧠 IDE-Aware Virtual Environments
- Automatic detection of VSCode, PyCharm, Cursor, AntiGravity, Windsorf, Jupyter
- Managed venvs in `~/.venvs/*` keep your host Python clean
- Smart fallback logic ensures you're never without an environment

### 🌍 Cross-Platform Package Management
- Universal interface for apt, dnf, yum, pacman, brew, choco, zypper, apk
- Write once, run anywhere

### 🔒 Production-Grade Templates
- All templates now have pinned dependency versions
- Security-first with latest stable packages

### 🧪 Testing Infrastructure
- bats-core unit testing framework
- Code coverage reporting with kcov

## Installation

```bash
git clone https://github.com/freddiedfre/python-env-manager.git
cd python-env-manager
make install
```

## Upgrading from v1.0.0

```bash
cd python-env-manager
git pull origin main
pem init-venvs  # Initialize new managed venvs
```

See [CHANGELOG.md](CHANGELOG.md) for full details.
```

### 2. Update Badges (if applicable)

Add to README.md:
```markdown
[![Release](https://img.shields.io/github/v/release/freddiedfre/python-env-manager)](https://github.com/freddiedfre/python-env-manager/releases)
[![CI](https://github.com/freddiedfre/python-env-manager/workflows/CI/badge.svg)](https://github.com/freddiedfre/python-env-manager/actions)
[![License](https://img.shields.io/github/license/freddiedfre/python-env-manager)](LICENSE)
```

### 3. Test Installation on Fresh System

```bash
# On clean Ubuntu VM
git clone https://github.com/freddiedfre/python-env-manager.git
cd python-env-manager
make install
pem init-venvs
pem doctor
```

---

## GitHub Actions Usage Guide

### 1. Release Drafter (Automatic)

**Triggers:** Every PR merge to `main`

**What it does:**
- Reads PR title and labels
- Groups changes by category (Features, Fixes, etc.)
- Increments version based on labels
- Updates draft release

**PR Labeling Best Practices:**
```
feat/feature     → Minor version bump (1.0.0 → 1.1.0)
fix/bugfix       → Patch version bump (1.0.0 → 1.0.1)
major/breaking   → Major version bump (1.0.0 → 2.0.0)
docs             → Documentation (no version bump)
chore            → Maintenance (no version bump)
security         → Security fixes (highlighted)
```

**Example PR:**
```
Title: "Add multi-Python version support"
Labels: feat, enhancement
Result: Appears in "🚀 Features" section, triggers minor bump
```

### 2. Version Bump (Manual)

**Use when:** Ready to create a new release

**Steps:**
1. Navigate to: `Actions` → `Version Bump`
2. Click: `Run workflow`
3. Select: `minor` | `major` | `patch`
4. Confirm

**What happens:**
- Updates `VERSION` in `bin/pem`
- Creates git tag (e.g., `v1.2.0`)
- Pushes to main
- **Triggers release workflow automatically**

### 3. Release Workflow (Automatic on Tag)

**Triggers:** When you push a tag like `v1.1.0`

**What it does:**
1. Packages all assets (scripts, configs, docs) into tarball
2. Generates SHA256 checksums
3. Builds changelog from commits
4. Creates GitHub Release
5. Uploads assets

**Customization:**
Edit `.github/workflows/release.yml` to:
- Add more assets
- Change tarball structure
- Include additional checksums (MD5, SHA512)

### 4. CI Workflow (Automatic)

**Triggers:** Every push and PR to `main`

**Test Matrix:**
- **OS**: Ubuntu 24.04/22.04/20.04, macOS 14/12, Windows (WSL2)
- **Python**: 3.10, 3.11, 3.12, 3.13

**What it tests:**
- Library imports
- Command execution
- Cross-platform compatibility
- Integration tests via `run_tests.sh`

**Viewing Results:**
```bash
# CLI
gh run list --workflow=ci.yml
gh run view <run-id>

# Or GitHub UI
# https://github.com/freddiedfre/python-env-manager/actions/workflows/ci.yml
```

---

## Release Checklist Summary

- [ ] Execute all conventional commits
- [ ] Run version bump workflow (minor → 1.1.0)
- [ ] Monitor release workflow completion
- [ ] Review and publish draft release
- [ ] Test installation on fresh system
- [ ] Announce release
- [ ] Update project documentation

---

## Troubleshooting

### Workflow Not Triggering

**Problem:** Pushed tag but release workflow didn't run

**Solution:**
```bash
# Ensure tag follows pattern
git tag -l
# Should show v1.1.0 (with 'v' prefix)

# Re-push tag
git push --force origin v1.1.0
```

### Release Assets Missing

**Problem:** Release created but assets not attached

**Solution:**
- Check workflow logs in Actions tab
- Ensure tarball creation step succeeded
- Verify permissions for `softprops/action-gh-release`

### Changelog Not Generating

**Problem:** Release notes are empty

**Solution:**
- Ensure commits follow conventional format
- Check `.github/release-drafter.yml` configuration
- Verify PR labels match categories

---

## Next Release (v1.2.0 Planning)

**Potential Features:**
- Multi-Python version support (`pem init --python 3.11`)
- Environment snapshots (`pem snapshot create/restore`)
- Rich terminal UI
- Docker integration
- Additional templates (FastAPI, Django, CLI)

**Timeline:** 4-6 weeks

---

**Questions or Issues?**
Open an issue: https://github.com/freddiedfre/python-env-manager/issues
