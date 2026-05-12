# syntax=docker/dockerfile:1
# Zot Registry — linux/riscv64
# Strategy: native Go cross-compilation (CGO_ENABLED=0)
# No C toolchain required; Go 1.26 has built-in riscv64 support.

ARG VERSION=v2.1.16
ARG GO_VERSION=1.26

# ---------------------------------------------------------------------------
# Stage 1: Builder
# Runs on linux/amd64, cross-compiles a static riscv64 binary.
# ---------------------------------------------------------------------------
FROM --platform=linux/amd64 golang:${GO_VERSION}-bookworm AS builder

ARG VERSION

RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    ca-certificates \
    file \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /build

# Clone exact release tag — shallow to keep layer small
RUN git clone --depth=1 --branch ${VERSION} \
    https://github.com/project-zot/zot .

# Cache module downloads in a separate layer
RUN go mod download && go mod verify

# Cross-compile for riscv64 — CGO disabled, fully static binary
RUN CGO_ENABLED=0 \
    GOOS=linux \
    GOARCH=riscv64 \
    go build \
      -trimpath \
      -ldflags="-s -w -X zotregistry.dev/zot/pkg/api/config.ReleaseTag=${VERSION}" \
      -o /out/zot \
      ./cmd/zot/

# Verify the output is actually a RISC-V ELF before proceeding
RUN file /out/zot | grep -q "RISC-V" || \
    (echo "ERROR: /out/zot is not a RISC-V binary" && file /out/zot && exit 1)

RUN chmod +x /out/zot

# ---------------------------------------------------------------------------
# Stage 2: Runtime
# Minimal riscv64 image — only ca-certificates and tzdata added.
# ---------------------------------------------------------------------------
FROM --platform=linux/riscv64 ubuntu:24.04

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    tzdata \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /out/zot /usr/local/bin/zot

EXPOSE 5000

ENTRYPOINT ["/usr/local/bin/zot"]
CMD ["--help"]
