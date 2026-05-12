#!/usr/bin/env bash
set -euo pipefail

IMAGE_NAME="${IMAGE_NAME:-zot}"
IMAGE_TAG="${IMAGE_TAG:-riscv64}"
VERSION="${VERSION:-v2.1.16}"
PLATFORM="linux/riscv64"
BUILDER_NAME="riscv-builder"

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'; NC='\033[0m'
ok()   { echo -e "${GREEN}[OK]${NC} $1"; }
warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
err()  { echo -e "${RED}[ERROR]${NC} $1"; }

check_env() {
  echo "=== Environment check ==="

  docker buildx version || { err "docker buildx not installed"; exit 1; }

  if ! docker buildx ls | grep -q "${BUILDER_NAME}"; then
    warn "Creating buildx builder '${BUILDER_NAME}' for riscv64..."
    docker buildx create --name "${BUILDER_NAME}" \
      --platform linux/riscv64,linux/amd64 --use
  else
    docker buildx use "${BUILDER_NAME}"
  fi

  docker buildx inspect --bootstrap | grep -q "riscv64" && \
    ok "riscv64 platform supported" || \
    { err "riscv64 not supported in current builder"; exit 1; }

  ok "Environment ready"
}

build_image() {
  echo ""
  echo "=== Building ${IMAGE_NAME}:${IMAGE_TAG} for ${PLATFORM} ==="
  echo "Upstream version: ${VERSION}"

  docker buildx build \
    --platform "${PLATFORM}" \
    --load \
    --build-arg VERSION="${VERSION}" \
    -t "${IMAGE_NAME}:${IMAGE_TAG}" \
    --progress=plain \
    . 2>&1 | tee build.log

  ok "Image built: ${IMAGE_NAME}:${IMAGE_TAG}"
}

verify_image() {
  echo ""
  echo "=== Verifying image ==="

  # Enable QEMU for running riscv64 binaries on amd64 host
  docker run --rm --privileged multiarch/qemu-user-static --reset -p yes 2>/dev/null || true

  ARCH=$(docker inspect "${IMAGE_NAME}:${IMAGE_TAG}" --format '{{.Architecture}}')
  echo "Image architecture: ${ARCH}"
  [[ "${ARCH}" == "riscv64" ]] && ok "Architecture correct (riscv64)" || \
    { err "Expected riscv64, got ${ARCH}"; exit 1; }

  echo "--- Runtime test ---"
  docker run --rm --platform "${PLATFORM}" "${IMAGE_NAME}:${IMAGE_TAG}" \
    --help 2>&1 | head -10 && ok "Binary runs correctly" || \
    { err "Binary failed to execute"; exit 1; }

  SIZE=$(docker inspect "${IMAGE_NAME}:${IMAGE_TAG}" \
    --format '{{.Size}}' | numfmt --to=iec-i --suffix=B 2>/dev/null || \
    docker inspect "${IMAGE_NAME}:${IMAGE_TAG}" --format '{{.Size}}')
  echo "Image size: ${SIZE}"
}

export_binary() {
  echo ""
  echo "=== Exporting binary ==="
  mkdir -p dist

  CID=$(docker create --platform "${PLATFORM}" "${IMAGE_NAME}:${IMAGE_TAG}")
  docker cp "${CID}:/usr/local/bin/zot" "dist/zot-linux-riscv64"
  docker rm "${CID}"

  chmod +x "dist/zot-linux-riscv64"
  file "dist/zot-linux-riscv64"
  ok "Binary saved: dist/zot-linux-riscv64"
}

check_env
build_image
verify_image
export_binary

echo ""
ok "=== Build complete ==="
echo "Image : ${IMAGE_NAME}:${IMAGE_TAG}"
echo "Binary: dist/zot-linux-riscv64"
