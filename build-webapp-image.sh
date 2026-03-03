#!/bin/bash
set -euo pipefail

IMAGE_NAME="pips-webapp"
TAG="latest"
OUTPUT=""
ENGINE="${CONTAINER_ENGINE:-docker}"
PLATFORM="linux/amd64"
BUILD=1

usage() {
    cat <<'EOF'
Usage: ./build-webapp-image.sh [options]

Build the PIPs webapp container image and export it as a compressed archive.

Options:
  -t, --tag TAG         Image tag (default: latest)
  -o, --output FILE     Output archive path (default: pips-webapp-<tag>.tar.gz)
      --image NAME      Image name (default: pips-webapp)
      --engine NAME     Container engine (default: docker, or $CONTAINER_ENGINE)
      --platform VALUE  Build platform (default: linux/amd64)
      --skip-build      Skip build and only export an existing image
  -h, --help            Show help

Examples:
  ./build-webapp-image.sh
  ./build-webapp-image.sh --tag dev
  ./build-webapp-image.sh --tag dev --output pips-webapp-dev.tar.gz
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        -t|--tag)
            TAG="$2"
            shift 2
            ;;
        -o|--output)
            OUTPUT="$2"
            shift 2
            ;;
        --image)
            IMAGE_NAME="$2"
            shift 2
            ;;
        --engine)
            ENGINE="$2"
            shift 2
            ;;
        --platform)
            PLATFORM="$2"
            shift 2
            ;;
        --skip-build)
            BUILD=0
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            echo "Unknown option: $1" >&2
            usage
            exit 1
            ;;
    esac
done

if [[ -z "${OUTPUT}" ]]; then
    OUTPUT="${IMAGE_NAME}-${TAG}.tar.gz"
fi

if ! command -v "${ENGINE}" >/dev/null 2>&1; then
    echo "ERROR: Container engine '${ENGINE}' not found in PATH." >&2
    exit 1
fi

FULL_IMAGE="${IMAGE_NAME}:${TAG}"

echo "Container engine: ${ENGINE}"
echo "Image: ${FULL_IMAGE}"
echo "Archive: ${OUTPUT}"
echo "Platform: ${PLATFORM}"
echo ""

if [[ "${BUILD}" -eq 1 ]]; then
    echo "Building image..."
    "${ENGINE}" build --platform "${PLATFORM}" -t "${FULL_IMAGE}" .
    echo ""
fi

echo "Exporting archive..."
"${ENGINE}" save "${FULL_IMAGE}" | gzip > "${OUTPUT}"

SIZE="$(du -h "${OUTPUT}" | cut -f1)"
echo ""
echo "Done."
echo "Created: ${OUTPUT} (${SIZE})"
echo ""
echo "Load on target host with:"
echo "  podman load -i ${OUTPUT}"
