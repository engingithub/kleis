# Kleis Scripts

## Working-tree tooling — 2026-12-11

| Script | Purpose |
|---|---|
| `format_simplified.py` | Format simplifier output as Kleis definitions and witnesses |
| `regen_bellman.py` | Regenerate Bellman definitions from precomputed output |
| `simplify-k2-deep.sh`, `simplify-k2-deep-v2.sh` | Standalone deep-simplification runs |
| `test-simplify-deep-small.sh` | Smaller simplification diagnostic run |
| `build-kleis-linux-x86_64-podman-v3.sh` | Linux x86-64 build via Podman |
| `backup-gdrive.sh` | Configured rclone backup with artifact exclusions |
| `deploy-site.sh` | Site/manual and paper-source publication |
| `check_markdown_links.py` | Local Markdown link checks |
| `pre-push.sh` | Formatting, lint, full tests, manual validation and sitemap checks |

These scripts were inspected, not executed for this documentation refresh.
The deployment script currently duplicates its paper-source copy block; cleanup
remains code work. Regeneration from saved output is not a fresh proof run.

Utility scripts for development and maintenance.

## Z3 Integration

### check_z3_setup.sh

**Purpose:** Verify Z3 integration is configured correctly

**Usage:**
```bash
./scripts/check_z3_setup.sh
```

**What it checks:**
- ✅ System and Rust architecture match
- ✅ Z3 is installed and accessible
- ✅ Z3 library and headers are present
- ✅ `.cargo/config.toml` is configured
- ✅ Local Z3 Rust bindings are available
- ✅ Project builds successfully
- ✅ Z3 tests pass

**When to run:**
- Setting up a new development environment
- After updating Z3 or Rust toolchain
- When Z3 tests fail unexpectedly
- After switching between branches

**Expected output:**
```
✅ All checks passed! Z3 integration ready 🚀
```

**If checks fail:**
See troubleshooting guide in `docs/archive/sessions/session-2025-12-10/Z3_BUILD_SETUP.md`

---

## DLMF Fetching

### fetch_dlmf.py / fetch_dlmf_v2.py

Scripts for fetching mathematical content from DLMF (Digital Library of Mathematical Functions).

See inline documentation for usage.

---

## Adding New Scripts

When adding new scripts:

1. **Make them executable:**
   ```bash
   chmod +x scripts/your_script.sh
   ```

2. **Add usage documentation here**

3. **Include error handling and clear output**

4. **Use the project root as working directory:**
   ```bash
   cd "$(dirname "$0")/.."
   ```
