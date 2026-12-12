# GitHub Actions CI/CD Setup

The workflow's Clippy and Rust-documentation steps allow failure. Local push
policy still requires strict lint and full-suite checks; see
[quality gates](../QUALITY_GATES.md). The current workflow file is authoritative
for CI behavior; configured checks are not evidence of a passing run.

**Reviewed:** 2026-12-11 against `.github/workflows/ci.yml`
**Status:** Workflow configured; no CI run was triggered by this documentation update

## Overview

Kleis now has automated CI/CD via GitHub Actions that runs on every push to `main` and on all pull requests.

## What Runs Automatically

### On Every Push

**1. Main Test Job**
- macOS; Ubuntu is disabled in the test matrix
- ✅ Format check (`cargo fmt`)
- ✅ Linting (`cargo clippy`)
- ✅ Build verification
- ✅ All tests (`cargo test`)
- Example builds are currently disabled

**2. Binary Building**
- ✅ Release build of server binary
- Server binary existence is checked; the job does not execute it

**3. Documentation Checks**
- ✅ Rust API docs build (`cargo doc`)
- ✅ Markdown files verified
- ✅ Documentation structure validated

**4. Template Coverage**
- ✅ Template-specific tests
- ✅ Statistics reporting
- ✅ Coverage verification

## Benefits

### Automatic Quality Checks
- Catches compilation errors before merging
- Runs the main tests on macOS; separate build/doc/coverage jobs use Ubuntu
- Verifies formatting consistency
- Catches clippy warnings

### Fast Feedback
- See test results in GitHub UI
- Get notified of failures immediately
- No need to test locally on all platforms

### Build Verification
- Server binary builds successfully
- Example compilation is not currently checked by this workflow
- Documentation builds correctly

### Caching for Speed
- Cargo dependencies cached
- Build artifacts cached
- Subsequent runs 2-5x faster

## Viewing Results

### On GitHub
1. Go to your repository
2. Click **"Actions"** tab
3. See all workflow runs
4. Click any run to see details

### Status Badge
Add to README.md:
```markdown
[![CI](https://github.com/YOUR_USERNAME/kleis/workflows/CI/badge.svg)](https://github.com/YOUR_USERNAME/kleis/actions)
```

## What Gets Tested

### All 16 New Templates
Each push verifies:
```
✅ fourier_transform
✅ inverse_fourier
✅ laplace_transform
✅ inverse_laplace
✅ convolution
✅ kernel_integral
✅ greens_function
✅ projection
✅ modal_integral
✅ projection_kernel
✅ causal_bound
✅ projection_residue
✅ modal_space
✅ spacetime
✅ hont
```

### Integration Tests
- Template registration
- Rendering across all targets
- Placeholder mappings
- AST structure correctness

## Local Pre-Push Checks

Before pushing, you can run the same checks locally:

```bash
# Format check
cargo fmt -- --check

# Linting
cargo clippy --all-targets --all-features

# Build
cargo build

# Tests
cargo test

# All at once
cargo fmt -- --check && \
cargo clippy --all-targets --all-features && \
cargo build && \
cargo test
```

## Configuration

**File:** `.github/workflows/ci.yml`

**Customization:**
- Edit platforms: Add/remove from `matrix.os`
- Add Rust versions: Extend `matrix.rust`
- Modify test flags: Change `cargo test` command
- Enable/disable jobs: Comment out job sections

## Next Steps

### Recommended Enhancements

**1. Add Status Badge**
Update README.md with CI status badge

**2. Branch Protection**
Configure GitHub repository settings:
- Require CI passing before merge
- Require review before merge
- Require branches up to date

**3. Additional Checks**
Consider adding:
- Code coverage (tarpaulin)
- Security audit (cargo-audit)
- Benchmarking (criterion)
- Dependency updates (dependabot)

### Future Workflows

**Release Automation:**
- Build release binaries for all platforms
- Create GitHub releases
- Publish to crates.io (if applicable)

**Documentation Deployment:**
- Build and deploy docs to GitHub Pages
- Auto-generate API documentation
- Update wiki

## Troubleshooting

### If CI Fails

**1. Check the logs on GitHub Actions tab**

**2. Common issues:**
- Format: Run `cargo fmt` locally
- Clippy: Run `cargo clippy --fix`
- Tests: Run `cargo test` locally
- Build: Check `cargo build` output

**3. Platform-specific failures:**
- May need platform-specific dependencies
- Check if issue is macOS vs Linux
- Add conditional steps if needed

### If CI is Slow

**First run:** ~5-10 minutes (no cache)  
**Subsequent runs:** ~2-3 minutes (with cache)

**To speed up:**
- Caching is already configured ✅
- Consider fewer test targets
- Parallelize more jobs
- Use faster runners (paid plans)

## Summary

✅ **CI/CD configured and ready**  
✅ **Runs on every push to main**  
✅ **Multi-platform testing**  
✅ **Comprehensive checks**  
✅ **Fast with caching**  

**Your next push will automatically trigger the CI pipeline!**

