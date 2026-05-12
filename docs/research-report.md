# Research Report: Zot Registry → RISC-V

**Version:** v2.1.16
**Date:** 2026-05-12
**Status:** ✅ Ready to build

---

## Project

| Parameter | Value |
|---|---|
| Repository | https://github.com/project-zot/zot |
| Version | v2.1.16 |
| Language | Go |
| Build system | go build / Makefile |
| Release date | 2026-04-19 |

## Upstream RISC-V Support

**Official support:** ❌ No — upstream CI/CD matrix covers only `amd64` and `arm64`.

Found issues/PRs: None — no existing RISC-V issues or PRs in the upstream tracker.

Package repository mentions:
- Debian: Not packaged upstream; port builds produce self-contained binaries.
- Alpine: Not available for riscv64.

## Dependency Analysis

| Dependency | Version | RISC-V Status | Notes |
|---|---|---|---|
| modernc.org/sqlite | v1.50.0 | ✅ Native | Pure Go SQLite — no CGO required |
| go.etcd.io/bbolt | v1.4.3 | ✅ Native | Pure Go BoltDB |
| github.com/syndtr/goleveldb | v1.0.1 | ✅ Native | Pure Go LevelDB |
| github.com/go-ldap/ldap/v3 | v3.4.13 | ⚠️ Partial | Optional feature; not included in minimal build |
| github.com/miekg/pkcs11 | v1.1.2 | ⚠️ Partial | Optional HSM — requires system PKCS#11 lib; excluded from CGO_ENABLED=0 build |
| github.com/ThalesIgnite/crypto11 | v1.2.5 | ⚠️ Partial | Depends on pkcs11; excluded from minimal build |

**BLOCKER dependencies:** None — all core dependencies are pure Go.

**CGO dependencies:** None for the standard `cmd/zot` binary with `CGO_ENABLED=0`.
Optional LDAP and PKCS#11 features require CGO but are disabled by the minimal build flag.

## Docker Base Image Availability

| Image | riscv64 | Recommended |
|---|---|---|
| debian:bookworm-slim | ✅ | ✅ Runtime |
| golang:1.26-bookworm | ✅ (amd64 builder) | ✅ Builder |
| ubuntu:24.04 | ✅ | — |
| alpine:3.19 | ⚠️ Limited packages | — |
| scratch | N/A (static binary) | — |

**Recommended builder base image:** `golang:1.26-bookworm` (runs on `linux/amd64`, cross-compiles for riscv64)
**Recommended runtime base image:** `debian:bookworm-slim` (`linux/riscv64`)

## Recommended Compilation Strategy

**Approach:** Native Go cross-compilation (Strategy A)

**Rationale:** The `cmd/zot` binary has zero CGO dependencies when built with `CGO_ENABLED=0`.
Go 1.26.0 (project requirement) fully supports the `riscv64` target — support was added in Go 1.14.
No cross-toolchain (`riscv64-linux-gnu-gcc`) is needed. The build runs entirely on an `amd64` host.

**Build command:**
```bash
CGO_ENABLED=0 GOOS=linux GOARCH=riscv64 \
  go build -trimpath \
    -ldflags="-s -w -X zotregistry.dev/zot/pkg/api/config.ReleaseTag=v2.1.16" \
    -o /out/zot \
    ./cmd/zot/
```

**Tools required in builder image:**
- `golang:1.26-bookworm` (includes Go toolchain)
- `git` (for cloning source inside Docker)
- No cross-compiler needed

## Known Issues and Solutions

### No RISC-V in upstream release matrix
**Symptom:** No `zot-linux-riscv64` binary in GitHub Releases.
**Solution:** This port provides binaries and Docker images. Track upstream via GitHub Actions weekly rebuild.
**Source:** https://github.com/project-zot/zot/blob/main/.github/workflows/build.yaml

### Optional CGO features (LDAP, PKCS#11)
**Symptom:** Features requiring `CGO_ENABLED=1` are unavailable in this build.
**Solution:** The standard `cmd/zot` entrypoint does not require these features for core registry operation.
LDAP authentication and HSM key storage are enterprise-optional; the OCI registry functionality is unaffected.

## Recommendations for Builder Agent

1. Clone source inside the Docker build context to avoid Windows-host path issues with the Go toolchain.
2. Use `--depth=1 --branch v2.1.16` to minimize clone size and pin the exact version.
3. Verify binary architecture with `file /out/zot | grep -q "RISC-V"` before proceeding to runtime stage.
4. Runtime image must specify `--platform=linux/riscv64` explicitly on the `FROM` line.
5. Enable QEMU via `multiarch/qemu-user-static` for runtime verification: `docker run --help`.

## Complexity Assessment

| Parameter | Assessment |
|---|---|
| Porting complexity | Low |
| Expected build time | 8–15 min (cross-compilation + `go mod download`) |
| Risk of failure | Low |
