#!/usr/bin/env bash
# Build Kleis for Linux x86_64 from macOS using Podman.
#
# Usage:
#   ./scripts/build-kleis-linux-x86_64-podman-v2.sh
#   ./scripts/build-kleis-linux-x86_64-podman-v2.sh --debug
#   ./scripts/build-kleis-linux-x86_64-podman-v2.sh --numerical
#   ./scripts/build-kleis-linux-x86_64-podman-v2.sh --minimal
#   ./scripts/build-kleis-linux-x86_64-podman-v2.sh --clean
#
# Output:
#   dist/kleis-linux-x86_64
#
# The Linux build uses its own target-linux-x86_64/ directory and never
# overwrites the native macOS kleis binary.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

IMAGE="${KLEIS_LINUX_BUILD_IMAGE:-docker.io/library/rust:bookworm}"
PLATFORM="linux/amd64"

BUILD_TYPE="release"
NUMERICAL=false
MINIMAL=false
DO_CLEAN=false

for arg in "$@"; do
    case "$arg" in
        --debug)      BUILD_TYPE="debug" ;;
        --numerical)  NUMERICAL=true ;;
        --minimal)    MINIMAL=true ;;
        --clean)      DO_CLEAN=true ;;
        --help|-h)
            cat <<'EOF'
Build Kleis for Linux x86_64 inside Podman.

Options:
  --debug       Build debug binary
  --numerical   Enable Kleis numerical feature
  --minimal     Disable default features, including Z3 verification
  --clean       Remove the dedicated Linux target directory first
  --help        Show this help

Environment:
  KLEIS_LINUX_BUILD_IMAGE   Container image (default rust:bookworm)

Output:
  dist/kleis-linux-x86_64
EOF
            exit 0
            ;;
        *)
            echo "Unknown option: $arg" >&2
            exit 2
            ;;
    esac
done

command -v podman >/dev/null 2>&1 || {
    echo "error: podman was not found on PATH" >&2
    exit 1
}

if [ ! -f "$PROJECT_ROOT/Cargo.toml" ]; then
    echo "error: Cargo.toml not found at project root: $PROJECT_ROOT" >&2
    exit 1
fi

TARGET_DIR="$PROJECT_ROOT/target-linux-x86_64"
DIST_DIR="$PROJECT_ROOT/dist"

if [ "$DO_CLEAN" = true ]; then
    echo "Cleaning $TARGET_DIR"
    rm -rf "$TARGET_DIR"
fi

mkdir -p "$TARGET_DIR" "$DIST_DIR"

echo "Building Kleis for Linux x86_64"
echo "  Project:   $PROJECT_ROOT"
echo "  Platform:  $PLATFORM"
echo "  Image:     $IMAGE"
echo "  Mode:      $BUILD_TYPE"
echo "  Z3:        $([ "$MINIMAL" = true ] && echo disabled || echo enabled)"
echo "  Numerical: $([ "$NUMERICAL" = true ] && echo enabled || echo disabled)"
echo

# Pass build switches explicitly as environment variables, and feed the
# container script through stdin.  The quoted heredoc prevents the macOS
# host shell from expanding container-side variables or breaking nested quotes.
podman run --rm -i \
    --platform "$PLATFORM" \
    -v "$PROJECT_ROOT:/work:Z" \
    -w /work \
    -e CARGO_TARGET_DIR=/work/target-linux-x86_64 \
    -e KLEIS_BUILD_TYPE="$BUILD_TYPE" \
    -e KLEIS_NUMERICAL="$NUMERICAL" \
    -e KLEIS_MINIMAL="$MINIMAL" \
    "$IMAGE" \
    bash -s <<'CONTAINER_SCRIPT'
set -euo pipefail

export PATH="/usr/local/cargo/bin:/usr/local/rustup/bin:$PATH"
export DEBIAN_FRONTEND=noninteractive

echo "Rust toolchain:"
echo "  cargo: $(command -v cargo)"
cargo --version
rustc --version
echo

echo "Installing Linux build dependencies..."
apt-get update

PACKAGES=(
    build-essential
    pkg-config
    clang
    ca-certificates
)

if [ "$KLEIS_MINIMAL" != "true" ]; then
    PACKAGES+=(libz3-dev)
fi

if [ "$KLEIS_NUMERICAL" = "true" ]; then
    PACKAGES+=(libopenblas-dev liblapack-dev)
fi

apt-get install -y --no-install-recommends "${PACKAGES[@]}"
rm -rf /var/lib/apt/lists/*

if [ "$KLEIS_MINIMAL" != "true" ]; then
    if [ ! -f /usr/include/z3.h ]; then
        echo "error: /usr/include/z3.h not found after installing libz3-dev" >&2
        exit 1
    fi
    export Z3_SYS_Z3_HEADER=/usr/include/z3.h
    echo "Z3 header: $Z3_SYS_Z3_HEADER"
fi

CARGO_ARGS=(build --bin kleis)

if [ "$KLEIS_BUILD_TYPE" = "release" ]; then
    CARGO_ARGS+=(--release)
fi

if [ "$KLEIS_NUMERICAL" = "true" ]; then
    CARGO_ARGS+=(--features numerical)
fi

if [ "$KLEIS_MINIMAL" = "true" ]; then
    CARGO_ARGS+=(--no-default-features)
fi

echo
printf 'Running: cargo'
printf ' %q' "${CARGO_ARGS[@]}"
printf '\n'

# cargo "${CARGO_ARGS[@]}"
CARGO_BUILD_JOBS=2 cargo "${CARGO_ARGS[@]}"

CONTAINER_SCRIPT

if [ "$BUILD_TYPE" = "release" ]; then
    BUILT_BINARY="$TARGET_DIR/release/kleis"
else
    BUILT_BINARY="$TARGET_DIR/debug/kleis"
fi

if [ ! -f "$BUILT_BINARY" ]; then
    echo "error: expected binary was not produced:" >&2
    echo "  $BUILT_BINARY" >&2
    exit 1
fi

OUTPUT_BINARY="$DIST_DIR/kleis-linux-x86_64"
cp "$BUILT_BINARY" "$OUTPUT_BINARY"
chmod +x "$OUTPUT_BINARY"

echo
echo "Build successful."
echo "Linux binary:"
echo "  $OUTPUT_BINARY"

if command -v file >/dev/null 2>&1; then
    echo
    file "$OUTPUT_BINARY"
fi

echo
echo "Checking Linux dynamic dependencies inside amd64 container..."
podman run --rm \
    --platform "$PLATFORM" \
    -v "$PROJECT_ROOT:/work:Z" \
    "$IMAGE" \
    bash -c 'ldd /work/dist/kleis-linux-x86_64 || true'

echo
echo "Output name is intentionally separate from the native macOS binary."
