# Production Deployment Guide: v1.1.0

> **Python Environment Manager - Official Release**
> Automated GitOps Flow with Semantic Versioning

---

## Current Release Status

✅ **Version**: 1.1.0
✅ **Git Tag**: v1.1.0
✅ **Commits**: 7 conventional commits
✅ **Workflows**: GitHub Actions configured
✅ **Ready**: For production deployment

---

## Deployment Workflow

### Step 1: Push to GitHub

```bash
cd /path/to/repo/python-env-manager

# Preview what will be pushed
git log origin/main..HEAD --oneline

# Push commits and tags
git push origin main
git push origin --tags

# Or push both at once
git push origin main --follow-tags
```

**What happens automatically:**
1. **CI Workflow** triggers on push to `main`
   - Runs tests across 6 OS × 4 Python versions
   - Validates code quality
   - Duration: ~10-15 minutes

2. **Release Workflow** triggers on tag `v1.1.0`
   - Packages release assets (tarball)
   - Generates SHA256 checksums
   - Creates GitHub Release with changelog
   - Uploads assets
   - Duration: ~3-5 minutes

3. **Release Drafter** updates draft
   - Categorizes commits by type
   - Generates changelog
   - Suggests next version

---

### Step 2: Monitor CI/CD Pipelines

#### Via GitHub CLI
```bash
# Watch CI workflow
gh run watch

# List recent runs
gh run list --workflow=ci.yml --limit 5

# View specific run details
gh run view <run-id>
```

#### Via Web Interface
```
https://github.com/freddiedfre/python-env-manager/actions
```

**Expected CI Results**:
- ✅ All OS/Python combinations pass
- ✅ Scripts have correct permissions
- ✅ No linting errors
- ⚠️ Some bats tests may skip on certain platforms (expected)

---

### Step 3: Publish GitHub Release

Once the release workflow completes:

1. Navigate to: `https://github.com/freddiedfre/python-env-manager/releases`
2. Find **draft release** for v1.1.0
3. Review auto-generated release notes
4. **Edit if needed**:
   - Add migration guide
   - Highlight breaking changes
   - Add screenshots/demos
5. Click **Publish release**

**Release Assets Included**:
- `pem-1.1.0.tar.gz` - Full source distribution
- `checksums.txt` - SHA256 verification

---

## Semantic Versioning Workflow

### For Future Releases

#### Making Changes with Conventional Commits

**Commit Format**:
```
<type>(<scope>): <description>

[optional body]

[optional footer]
```

**Types and Version Impact**:
| Type | Version Bump | Example |
|------|--------------|---------|
| `feat:` | MINOR (1.1.0 → 1.2.0) | `feat: add Python 3.13 support` |
| `fix:` | PATCH (1.1.0 → 1.1.1) | `fix: correct venv detection on macOS` |
| `feat!:` or `BREAKING CHANGE:` | MAJOR (1.1.0 → 2.0.0) | `feat!: remove Python 3.9 support` |
| `docs:`, `chore:`, `ci:` | None | `docs: update README` |

---

#### Creating a New Release

**Option 1: Automated (Recommended)**

1. **Make commits with conventional format**
   ```bash
   git commit -m "feat: add multi-Python version support

   - Users can now specify Python version with --python flag
   - Automatically detects installed Python versions
   - Falls back to default if requested version unavailable"
   ```

2. **Push to main**
   ```bash
   git push origin main
   ```

3. **Use Version Bump GitHub Action**
   - Go to: Actions → Version Bump → Run workflow
   - Select: `minor` / `major` / `patch`
   - Workflow auto-bumps version and creates tag

4. **Release workflow triggers automatically**
   - Creates GitHub Release
   - Publishes assets

---

**Option 2: Manual**

1. **Update version in bin/pem**
   ```bash
   # For minor release (1.1.0 → 1.2.0)
   sed -i 's/VERSION="1.1.0"/VERSION="1.2.0"/' bin/pem

   git add bin/pem
   git commit -m "chore(release): bump version to 1.2.0"
   ```

2. **Create and push tag**
   ```bash
   git tag -a v1.2.0 -m "Release v1.2.0

   See CHANGELOG.md for details"

   git push origin main --tags
   ```

3. **Release workflow triggers on tag push**

---

## GitHub Actions Workflows Overview

### 1. CI Workflow (`.github/workflows/ci.yml`)

**Triggers**: Every push and PR to `main`

**Test Matrix**:
```yaml
os: [ubuntu-latest, ubuntu-22.04, ubuntu-20.04, macos-latest, macos-12, windows-latest]
python-version: ['3.10', '3.11', '3.12', '3.13']
```

**Jobs**:
- Install dependencies
- Run integration tests
- Upload test results as artifacts

**Customization**:
- Add more Python versions
- Add specific OS versions
- Add code coverage reporting

---

### 2. Release Workflow (`.github/workflows/release.yml`)

**Triggers**: Tag push matching `v*` (e.g., `v1.1.0`)

**Jobs**:
1. **Package Assets**:
   ```bash
   tar -czf pem-${VERSION}.tar.gz bin/ scripts/ configs/ docs/
   sha256sum pem-${VERSION}.tar.gz > checksums.txt
   ```

2. **Generate Changelog**:
   - Uses `release-changelog-builder-action`
   - Reads commit history since last tag
   - Categories based on conventional commits

3. **Create GitHub Release**:
   - Title: Tag name (e.g., "v1.1.0")
   - Body: Auto-generated changelog
   - Attachments: Tarball + checksums

**Customization**:
- Add Docker image building
- Add artifact signing (GPG)
- Add deployment to package registries

---

### 3. Release Drafter (`.github/workflows/release-drafter.yml`)

**Triggers**: Every PR merge to `main`

**Configuration**: `.github/release-drafter.yml`

**Purpose**:
- Maintains draft release continuously
- Automatically categorizes changes
- Determines next version from PR labels

**PR Labels → Version Bumping**:
- `major`, `breaking` → 2.0.0
- `feat`, `feature`, `minor` → 1.2.0
- `fix`, `bugfix`, `patch` → 1.1.1

**Usage**:
1. Create PR with conventional commit format
2. Add label (e.g., `feat`)
3. Merge PR
4. Draft release updates automatically

---

### 4. Version Bump Workflow (`.github/workflows/version-bump.yml`)

**Triggers**: Manual (workflow_dispatch)

**Inputs**:
- `version_type`: major | minor | patch

**Steps**:
1. Checkout code
2. Read current version from `bin/pem`
3. Bump version using semver logic
4. Update `bin/pem`
5. Create commit: `chore(release): bump version to X.Y.Z`
6. Create git tag: `vX.Y.Z`
7. Push changes and tag

**Usage**:
```
GitHub → Actions → Version Bump → Run workflow → Select type → Run
```

---

## Post-Deployment Verification

### 1. Installation Test

```bash
# On clean system
git clone https://github.com/freddiedfre/python-env-manager.git
cd python-env-manager
make install

# Verify version
pem --version
# Expected: pem version 1.1.0
```

### 2. Managed Venvs Test

```bash
# Initialize managed environments
pem init-venvs

# List environments
pem list-venvs
# Expected: Shows default and jupyter venvs

# Verify locations
ls -la ~/.venvs/
# Expected: default/ jupyter/ directories
```

### 3. IDE Detection Test

```bash
# Source library
source ~/.local/share/python-env-manager/scripts/lib/venv-manager.sh

# Test detection
detect_ide
# Expected: Returns IDE name or empty
```

### 4. Project Creation Test

```bash
# Create test project
pem init test-project --type standard

# Verify structure
ls -la test-project/
# Expected: .venv/ .gitignore pyproject.toml etc.
```

---

## Monitoring and Maintenance

### View Release Metrics

```bash
# List all releases
gh release list

# View specific release
gh release view v1.1.0

# Download release assets
gh release download v1.1.0
```

### Monitor Workflow Status

```bash
# Check CI status
gh run list --workflow=ci.yml --limit 10

# Check failed runs
gh run list --status=failure

# Re-run failed workflow
gh run rerun <run-id>
```

### Update Workflows

After modifying workflow files:

```bash
git add .github/workflows/*.yml
git commit -m "ci: update workflow configuration"
git push origin main

# Workflows update automatically on next trigger
```

---

## Rollback Procedures

### If Release Has Issues

**Option 1: Delete Tag and Release**
```bash
# Delete local tag
git tag -d v1.1.0

# Delete remote tag
git push origin :refs/tags/v1.1.0

# Delete GitHub Release via UI or CLI
gh release delete v1.1.0
```

**Option 2: Create Hotfix Release**
```bash
# Fix the issue
git commit -m "fix: critical bug in venv detection"

# Create patch release
sed -i 's/VERSION="1.1.0"/VERSION="1.1.1"/' bin/pem
git add bin/pem
git commit -m "chore(release): bump version to 1.1.1"

# Tag and push
git tag -a v1.1.1 -m "Hotfix release"
git push origin main --tags
```

---

## Next Steps

### Immediate (Week 1)
- [ ] Monitor GitHub Issues for bug reports
- [ ] Gather user feedback
- [ ] Update documentation based on questions

### Short-term (Weeks 2-4)
- [ ] Implement Priority 2 features:
  - Multi-Python version support
  - Environment snapshots
  - Rich terminal UI
- [ ] Expand test coverage
- [ ] Add Windows native support (beyond WSL2)

### Medium-term (Month 2)
- [ ] Docker integration
- [ ] Additional project templates
- [ ] Plugin system architecture
- [ ] PyPI package distribution

---

## Documentation Updates

### Keep Updated
- `CHANGELOG.md` - Automatically via release-drafter
- `README.md` - Features, installation, usage
- `docs/contributing.md` - Development guidelines
- `docs/architecture.md` - System design

### Version-Specific Docs
- Migration guides for breaking changes
- Deprecation notices
- Compatibility matrices

---

## Support and Community

### Issue Tracking
- **Bug Reports**: Use `bug` label
- **Feature Requests**: Use `enhancement` label
- **Security Issues**: Report via GitHub Security Advisories

### Contributing
- All PRs must use conventional commits
- Add appropriate labels for version bumping
- Include tests for new features
- Update documentation

---

## Success Metrics

### Track
- ⭐ GitHub Stars
- 🍴 Forks
- 📥 Download count (from releases)
- 🐛 Bug report rate
- ⏱️ Issue resolution time
- 🧪 Test coverage percentage
- ✅ CI success rate

---

## Conclusion

**v1.1.0 is production-ready** with:
- ✅ Automated CI/CD via GitHub Actions
- ✅ Semantic versioning workflow
- ✅ Conventional commits enforcement
- ✅ Release automation
- ✅ Cross-platform testing

**To deploy**: `git push origin main --tags`

**Questions?** See `docs/release.md` or open an issue.
