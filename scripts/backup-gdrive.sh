#!/usr/bin/env bash
# Back up the kleis repo to Google Drive, excluding build artifacts and binaries.
#
# Prerequisites:
#   brew install rclone
#   rclone config  (create remote named "gdrive" with Google Drive)
#
# Usage:
#   ./scripts/backup-gdrive.sh            # full upload
#   ./scripts/backup-gdrive.sh --dry-run  # preview only
#   ./scripts/backup-gdrive.sh --source-only  # Rust/Kleis source, then verify
#   ./scripts/backup-gdrive.sh --check-only   # verify source without uploading
# Source means files outside the build/cache directories excluded below.

set -Eeo pipefail

trap 'echo "Backup failed; Google Drive may contain only a partial backup. Check rclone errors above." >&2' ERR

REMOTE="gdrive"
FOLDER_ID="1pnGtxAlfQg0-o29XfeDbxjA0P3xTaxOc"
SRC="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

if ! command -v rclone &>/dev/null; then
    echo "Error: rclone not found. Install with: brew install rclone" >&2
    exit 1
fi

EXTRA_FLAGS=()
SOURCE_ONLY=false
CHECK_ONLY=false
DRY_RUN=false
for arg in "$@"; do
    case "$arg" in
        --dry-run) EXTRA_FLAGS+=("--dry-run"); DRY_RUN=true ;;
        --source-only) SOURCE_ONLY=true ;;
        --check-only) CHECK_ONLY=true ;;
        *) echo "Unknown flag: $arg"; exit 1 ;;
    esac
done

COMMON_FLAGS=(
    --drive-root-folder-id "$FOLDER_ID"
    --tpslimit 4
    --tpslimit-burst 4
    --checkers 4
)
FILTERS=(
    # Regenerable Bellman expansion files, at any directory depth.
    --filter "- tak4_bellman*.kleis"
    --filter "- .git/**"
    --filter "- target/**"
    --filter "- **/target/**"
    # Cross-compilation output and emulator crash dumps.
    --filter "- /target-linux-x86_64/**"
    --filter "- /qemu_rustc_*.core"
    # Large solver debug transcript; keep other text documents.
    --filter "- /examples/games/aeval_tests/k2_compact_debug.txt"
    --filter "- _site/**"
    --filter "- node_modules/**"
    --filter "- **/*.so"
    --filter "- **/*.log"
    --filter "- **/*.dylib"
    --filter "- **/*.o"
    --filter "- **/*.a"
    --filter "- **/*.olean"
    --filter "- **/*.ilean"
    --filter "- **/*.trace"
    --filter "- **/.lake/**"
    --filter "- **/lake-packages/**"
    --filter "- **/.elan/**"
    --filter "- **/venv/**"
    --filter "- .DS_Store"
    --filter "- z3.log"
)
SOURCE_FLAGS=(--filter "+ *.rs" --filter "+ *.kleis" --filter "- **")

if $CHECK_ONLY && $DRY_RUN; then
    echo "Error: --check-only and --dry-run cannot be combined." >&2
    exit 1
fi

check_sources() {
    echo "Verifying Rust/Kleis source by size and checksum..."
    rclone check "$SRC" "${REMOTE}:/" "${COMMON_FLAGS[@]}" \
        "${FILTERS[@]}" "${SOURCE_FLAGS[@]}" --one-way
}

if $CHECK_ONLY; then
    check_sources
    echo "Source verification passed."
    exit 0
fi

# Protect source first, before large documents, archives, and other payloads.
# --checksum also catches same-size edits with unchanged modification times.
echo "Backing up Rust/Kleis source first..."
rclone copy "$SRC" "${REMOTE}:/" "${COMMON_FLAGS[@]}" \
    "${FILTERS[@]}" "${SOURCE_FLAGS[@]}" --checksum -P "${EXTRA_FLAGS[@]}"

if ! $DRY_RUN; then
    check_sources
fi

if ! $SOURCE_ONLY; then
    echo "Backing up remaining project files..."
    rclone copy "$SRC" "${REMOTE}:/" "${COMMON_FLAGS[@]}" \
        "${FILTERS[@]}" --filter "- *.rs" --filter "- *.kleis" \
        -P "${EXTRA_FLAGS[@]}"
fi

if $DRY_RUN; then
    echo "Dry run finished; nothing uploaded or verified."
else
    echo "Backup finished; Rust/Kleis source verification passed."
fi
