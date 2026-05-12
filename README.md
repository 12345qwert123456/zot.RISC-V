# Zot Registry for RISC-V

> Unofficial RISC-V (riscv64) port of [Zot](https://github.com/project-zot/zot)
> — a production-ready, vendor-neutral OCI image registry.

[![Build Status](https://github.com/12345qwert123456/zot.RISC-V/actions/workflows/build.yml/badge.svg)](https://github.com/12345qwert123456/zot.RISC-V/actions/workflows/build.yml)
[![Platform](https://img.shields.io/badge/platform-linux%2Friscv64-orange)](https://github.com/12345qwert123456/zot.RISC-V)
[![Upstream Version](https://img.shields.io/badge/upstream-v2.1.16-blue)](https://github.com/project-zot/zot/releases/tag/v2.1.16)

## Overview

This repository provides a **RISC-V (riscv64)** build of
**[Zot Registry](https://github.com/project-zot/zot) v2.1.16**.

**Compilation strategy:** Native Go cross-compilation (`CGO_ENABLED=0 GOARCH=riscv64`)
— no QEMU during build, no C cross-toolchain required.

**Why this exists:** Upstream does not publish `linux/riscv64` binaries or Docker images.
The official release matrix covers `amd64` and `arm64` only.

---

## Quick Start

### Docker

```bash
docker pull ghcr.io/12345qwert123456/zot-riscv64:v2.1.16

docker run --rm --platform linux/riscv64 \
  ghcr.io/12345qwert123456/zot-riscv64:v2.1.16 --help
```

Run with a config file:

```bash
docker run -d --platform linux/riscv64 \
  -p 5000:5000 \
  -v /path/to/config.json:/etc/zot/config.json:ro \
  -v /path/to/data:/var/lib/registry \
  ghcr.io/12345qwert123456/zot-riscv64:v2.1.16 \
  serve /etc/zot/config.json
```

### Build from source

```bash
git clone https://github.com/12345qwert123456/zot.RISC-V
cd zot.RISC-V

chmod +x build.sh
./build.sh
```

Or directly with docker buildx:

```bash
docker buildx build \
  --platform linux/riscv64 \
  --load \
  -t zot:riscv64 \
  .
```

### Download binary

Pre-built static binary on [Releases](https://github.com/12345qwert123456/zot.RISC-V/releases/latest):

```bash
curl -L https://github.com/12345qwert123456/zot.RISC-V/releases/latest/download/zot-linux-riscv64 \
  -o zot && chmod +x zot
./zot --help
```

---

## Requirements

| Requirement | Version | Notes |
|---|---|---|
| Docker | 23.0+ | With buildx plugin |
| docker buildx | 0.11+ | For `--platform linux/riscv64` |
| QEMU (for testing) | 7.0+ | Auto-installed via `multiarch/qemu-user-static` |

---

## Dependency Status

| Dependency | Version | RISC-V Status | Notes |
|---|---|---|---|
| modernc.org/sqlite | v1.50.0 | ✅ Native | Pure Go SQLite — no CGO |
| go.etcd.io/bbolt | v1.4.3 | ✅ Native | Pure Go BoltDB |
| github.com/syndtr/goleveldb | v1.0.1 | ✅ Native | Pure Go LevelDB |
| github.com/go-ldap/ldap/v3 | v3.4.13 | ⚠️ Excluded | Optional — not in this build |
| github.com/miekg/pkcs11 | v1.1.2 | ⚠️ Excluded | Optional HSM — not in this build |

Legend: ✅ Native · ⚠️ Optional/excluded · ❌ Unavailable

---

## Docker Image Details

| Property | Value |
|---|---|
| Builder base image | `golang:1.26-bookworm` (linux/amd64) |
| Runtime base image | `ubuntu:24.04` (linux/riscv64) |
| Architecture | `linux/riscv64` |
| Entrypoint | `/usr/local/bin/zot` |
| Exposed port | `5000` |

---

## Build Details

The build uses **native Go cross-compilation** (`CGO_ENABLED=0 GOOS=linux GOARCH=riscv64`).
Go 1.26 has full `riscv64` support. The Zot codebase uses pure-Go implementations for all
storage backends (SQLite via `modernc.org/sqlite`, BoltDB, LevelDB), making CGO unnecessary.

See [`docs/build-notes.md`](docs/build-notes.md) for full technical details.

---

## Known Issues

| Issue | Status | Workaround |
|---|---|---|
| LDAP authentication | ⚠️ Excluded | Requires CGO — rebuild with `CGO_ENABLED=1` and cross-toolchain |
| PKCS#11 / HSM support | ⚠️ Excluded | Requires CGO and system PKCS#11 library |
| No upstream riscv64 CI | 🟡 Open | This port fills the gap; upstream tracking: no open issue yet |

---

## Versioning

| Tag | Meaning |
|---|---|
| `v2.1.16` | Matches upstream release v2.1.16 |
| `v2.1.16-YYYYMMDD` | Rebuild of the same upstream version |
| `latest` | Latest stable build |

---

## Upstream Project

- **Repository:** https://github.com/project-zot/zot
- **License:** Apache 2.0
- **Documentation:** https://zotregistry.dev

This is an unofficial port. All credit goes to the original Zot authors.
Report issues with Zot itself [upstream](https://github.com/project-zot/zot/issues).
Report issues with the RISC-V build [here](https://github.com/12345qwert123456/zot.RISC-V/issues).

---

## Contributing

- Build failure? Open an issue with `build.log` attached.
- Dockerfile improvements? Open a PR.
- Testing on real RISC-V hardware? Feedback very appreciated.

---

## License

Build scripts and configurations in this repository: MIT License.
Zot Registry itself: [Apache 2.0](https://github.com/project-zot/zot/blob/main/LICENSE).
