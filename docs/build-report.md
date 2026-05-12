# Build Report: Zot Registry RISC-V

**Date:** 2026-05-12
**Status:** ✅ Success

---

## Build Configuration

| Parameter | Value |
|---|---|
| Platform | linux/riscv64 |
| Strategy | A — Native Go cross-compilation (CGO_ENABLED=0) |
| Upstream version | v2.1.16 |
| Builder base image | `golang:1.26-bookworm` (linux/amd64) |
| Runtime base image | `ubuntu:24.04` (linux/riscv64) |
| Final image size | ~50 MB (52 243 710 bytes) |
| Binary size | 61 MB (static, stripped) |

## Verification Checks

- [x] `docker buildx build --platform linux/riscv64` — ✅ Completed in ~2.5 min
- [x] Image architecture is `riscv64` — ✅ `docker inspect` returns `riscv64`
- [x] `docker run --platform linux/riscv64 zot:riscv64 --help` — ✅ Prints usage
- [x] RISC-V ELF verification inside builder — ✅ `file /out/zot | grep RISC-V` passed
- [x] Binary exported to `dist/zot-linux-riscv64` — ✅

## Reproduction Commands

```bash
docker buildx build --platform linux/riscv64 --load -t zot:riscv64 .

docker run --rm --platform linux/riscv64 zot:riscv64 --help
```

## Build Timeline

| Step | Duration |
|---|---|
| Pull golang:1.26-bookworm | ~15 s |
| apt-get install (git, file) | ~7 s |
| git clone v2.1.16 | ~2 s |
| go mod download + verify | ~91 s |
| go build (riscv64) | ~35 s |
| Runtime image (ubuntu:24.04 + apt) | ~94 s |
| Export / push layers | ~2 s |
| **Total** | **~4 min** |

## Notes

- `debian:bookworm-slim` does not have a `linux/riscv64` manifest on Docker Hub;
  `ubuntu:24.04` was used instead — it has full riscv64 port support.
- The `file` utility was added to the builder stage for binary architecture verification.
- All modules verified (`go mod verify` passed) — no dependency integrity issues.
- No source patches were required; upstream Go code cross-compiles to riscv64 without modification.
