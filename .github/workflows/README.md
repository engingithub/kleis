# GitHub Actions CI/CD

This directory contains GitHub Actions workflows for automated testing and building.

## Workflows

### `ci.yml` - Continuous Integration

**Triggers:**
- Push to `main` branch
- Pull requests to `main`

**Jobs:**

#### 1. Test
Runs on: macOS (`macos-latest`); Ubuntu is disabled in this matrix

- ✅ Format check (`cargo fmt`)
- ✅ Clippy linting (`cargo clippy`)
- ✅ Build project (`cargo build`)
- ✅ Run tests (`cargo test --verbose`)
- Example builds are currently disabled
- 💾 Caches: Cargo registry, dependencies, build artifacts

#### 2. Build Binaries
Runs on: Ubuntu

- ✅ Build server in release mode
- ✅ Verify binary created

#### 3. Documentation Check
Runs on: Ubuntu

- ✅ Build Rust docs (`cargo doc`)
- ✅ Verify key markdown files exist
- ✅ Check documentation structure

#### 4. Template Coverage
Runs on: Ubuntu

- ✅ Run template-specific tests
- ✅ Report template statistics
- ✅ Count template functions and tests

## Status Badge

Add to README.md:
```markdown
[![CI](https://github.com/YOUR_USERNAME/kleis/workflows/CI/badge.svg)](https://github.com/YOUR_USERNAME/kleis/actions)
```

## Local Testing

Run the same checks locally before pushing:

```bash
# Format check
cargo fmt -- --check

# Clippy
cargo clippy --all-targets --all-features

# Build
cargo build

# Tests
cargo test --verbose

# The CI example-build step is currently disabled
```

## Caching Strategy

The workflow caches:
1. **Cargo registry** (~/.cargo/registry)
2. **Cargo git index** (~/.cargo/git)
3. **Build artifacts** (target/)

This speeds up CI runs significantly (2-5x faster after first run).

## Notes

- Clippy is set to `continue-on-error: true` to avoid blocking on warnings
- Example builds are commented out in the current workflow
- Main tests include unit and integration tests; a non-blocking no-default-features fallback runs on failure
- Separate binary/documentation/coverage jobs run on Ubuntu
- Local push checks are stricter than non-blocking CI lint/doc steps; see [quality gates](../../docs/QUALITY_GATES.md)

## Future Enhancements

- [ ] Add Windows testing
- [ ] Code coverage reporting (tarpaulin)
- [ ] Benchmark tracking
- [ ] Release automation
- [ ] Documentation deployment
- [ ] Security audit (cargo-audit)

