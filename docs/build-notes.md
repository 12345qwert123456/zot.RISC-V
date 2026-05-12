# Build Notes: Zot Registry RISC-V

## Compilation Strategy

**Approach:** Native Go cross-compilation — `CGO_ENABLED=0 GOOS=linux GOARCH=riscv64`

### Why this approach?

Zot's core `cmd/zot` binary uses only pure-Go dependencies for all storage backends:
- `modernc.org/sqlite` — a pure Go port of SQLite, no C library required
- `go.etcd.io/bbolt` — pure Go embedded key-value store
- `github.com/syndtr/goleveldb` — pure Go LevelDB

Setting `CGO_ENABLED=0` produces a fully static binary without any system library dependencies.
Go 1.26 has first-class `riscv64` support (added in Go 1.14), so cross-compilation
requires only the Go toolchain itself — no `riscv64-linux-gnu-gcc` or sysroot needed.

## Build Environment

| Component | Version |
|---|---|
| Builder image | `golang:1.26-bookworm` (linux/amd64) |
| Go compiler | 1.26 |
| RISC-V toolchain | None (CGO_ENABLED=0) |
| Runtime image | `ubuntu:24.04` (linux/riscv64) |

## Key Decisions

### Static binary via CGO_ENABLED=0

Eliminates the need for a `riscv64-linux-gnu-gcc` cross-compiler and any riscv64-arch
Debian package installation. Reduces build complexity significantly and produces a
portable binary that runs on any riscv64 Linux system regardless of system library versions.

### ubuntu:24.04 as runtime base

`ubuntu:24.04` (Noble) has official riscv64 port support and is available on Docker Hub.
`debian:bookworm-slim` was the first choice but does not publish a `linux/riscv64` manifest
on Docker Hub. Ubuntu 24.04 provides `ca-certificates` and `tzdata` — both required by Zot
for TLS connections and timezone-aware logging — while remaining minimal.

### Source cloned inside Docker build context

The Dockerfile clones the upstream Zot source inside the builder stage rather than
copying from the host. This avoids Windows host path and line-ending issues when
invoking the Go toolchain in a Linux container.

## Reproducing the Build

```bash
git clone https://github.com/12345qwert123456/zot.RISC-V
cd zot.RISC-V
./build.sh
```

## Applied Patches

No patches were required. The upstream Go source cross-compiles to riscv64 without modification.

## References

- [Research Report](research-report.md)
- [Upstream Zot releases](https://github.com/project-zot/zot/releases)
- [Go RISC-V support (Go 1.14)](https://go.dev/doc/go1.14#riscv)
- [debian:bookworm riscv64 port](https://www.debian.org/ports/riscv64/)
