# RT-AC68U 386.14_2 security maintenance build

This local maintenance branch starts from Asuswrt-Merlin tag `386.14_2`
(`6a5df61aab6f3fa2dffc518994d42e4f2a27fb2b`).  It is intended for the
RT-AC68U V1-V3 platform; the image built here was requested for an RT-AC68U V3.

The build is not an official ASUS or Asuswrt-Merlin release.  ASUS has not
published matching GPL source for stock firmware `3.0.0.4.386_52102`, so its
complete proprietary delta cannot be reproduced or claimed here.  This branch
instead applies reviewable fixes available in later Merlin/ASUS GPL source as
of 2026-07-21.

## Backports

### OpenSSL 1.1.1w

The following commits were cherry-picked without source changes from Merlin's
`3004.388` branch, preserving their original authors:

| Upstream commit | Local commit | Fixes |
| --- | --- | --- |
| `17be7007632d` | `049e1fdc3647` | CVE-2024-9143 |
| `1d784fe35b8a` | `691bec616eea` | CVE-2024-13176 |
| `efd4faad8796` | `c1f18bbad858` | CVE-2025-9230 |
| `28d40aafddd1` | `262785b05797` | CVE-2025-68160, CVE-2025-69418, CVE-2025-69419, CVE-2025-69420, CVE-2025-69421, CVE-2026-22795, CVE-2026-22796 |
| `525b8e70b4a2` | `1a048f352fee` | CVE-2026-28387, CVE-2026-28388, CVE-2026-28389, CVE-2026-28390 |
| `7a456c07f57a` | `495659d47234` | CVE-2026-7383, CVE-2026-9076, CVE-2026-34180, CVE-2026-42766, CVE-2026-45447 |

Upstream review records: [PR 884](https://github.com/RMerl/asuswrt-merlin.ng/pull/884),
[PR 885](https://github.com/RMerl/asuswrt-merlin.ng/pull/885), and
[PR 891](https://github.com/RMerl/asuswrt-merlin.ng/pull/891).

### ASUS router advisories and DNS hardening

- `d675e18827` adapts the BWDPI statistics query validation from ASUS GPL
  `388_25633` (Merlin commit `d2044444a5d3`) to the 386 code.  It restricts
  every request value before `sqlite_Stat_hook()`, closing the raw request-to-SQL
  path associated with CVE-2026-11851.
- `a9f0e46273` builds the target with `UUPLUGIN=n`, mitigating CVE-2026-13385.
  `RTCONFIG_UUPLUGIN` is undefined and the built objects have no caller for
  `exec_uu()`.  ASUS's prebuilt `private.o` still contains dormant UU code and
  the generic web bundle still contains an inert `UUAccelerator.asp`; neither
  is reachable through a compiled UU feature path in this image.
- `fd9f2dfb07` adapts dnsmasq commit `c78be3b4655a`, preventing callers from
  freeing a block chain a second time after `blockdata_expand()` has already
  freed it on failure.  The bundled dnsmasq remains version 2.90 to avoid a
  high-risk wholesale component upgrade on this EOL platform.
- The `leo2` maintenance update backports the bounded `sscanf()` calls from
  Merlin commit `ad3197e945a2`, preventing oversized system-information fields
  from overflowing the HTTP server's result buffer.
- The MiniUPnPd heap-overflow and XML boundary fixes from Merlin commit
  `2084a85dd0d` are backported without upgrading the complete daemon.  The
  vulnerable hostname resolution is redirected into an
  `INET6_ADDRSTRLEN`-sized buffer, and every existing call site uses the fixed
  interface.
- AiCloud/WebDAV is disabled for the RT-AC68U target, following the hardening
  decision in Merlin commit `ab2d51cd1e79`.  This intentionally removes a
  historically vulnerable remote-access feature from this security-focused
  build.

References: [ASUS security advisories](https://www.asus.com/security-advisory/),
[CVE-2026-11851](https://www.cve.org/CVERecord?id=CVE-2026-11851), and
[CVE-2026-13385](https://www.cve.org/CVERecord?id=CVE-2026-13385).

## Build and validation

The baseline tag and patched branch both completed full RT-AC68U builds in the
Ubuntu 18.04 container supplied by `build-ac68u.sh`.  The local toolchain is
excluded from Git and must be checked out as `am-toolchains/` from
<https://github.com/RMerl/am-toolchains>.

Validated developer artifact, built from commit
`fca5598b761239b34ccdb7aeda8e2a68739d2969`:

- File: `../builds/patched/RT-AC68U_386.14_2-gfca5598b76.trx`
- Size: `36,298,752` bytes
- SHA-256: `ed2d28c435db93091f314530e94b70e736a5b73b166533ac44653463a9931c4e`
- TRX: `HDR0`, declared length `36,298,752`, rootfs offset `1,697,616`, stored
  CRC-32 `3ADD23E2`
- Embedded rootfs: valid SquashFS 4.0, XZ-compressed, 3,119 inodes
- Embedded MOTD: `ASUSWRT-Merlin RT-AC68U 386.14_2-gfca5598b76`
- ARM-emulated component checks: OpenSSL `1.1.1w`; dnsmasq `2.90`
- Built `httpd` contains the new `do_sqlite_Stat_hook()` validation helper
- Target configuration contains `UUPLUGIN=n` and no `RTCONFIG_UUPLUGIN`

The unmodified local baseline image is retained under `../builds/baseline/`
with SHA-256 `d41596ce7f466d8990f29f1055ee507c72451068f4c9dd5c4a4ca37b8596363e`.

## Hardware validation

The developer artifact was accepted by the stock ASUS `firmware_check` utility
and flashed through the normal `restart_upgrade` service on an RT-AC68U V3.
After reboot, the router reported `ASUSWRT-Merlin RT-AC68U
386.14_2-gfca5598b76`; its existing NVRAM configuration was retained, both
wireless radios came up, WAN and DNS connectivity succeeded, the HTTP and HTTPS
administration services responded, and the current boot log contained no
flash, JFFS, or kernel errors.  No factory reset was performed.

This is one-device validation, not a compatibility guarantee.  The public
source-release convention is `386.14_2-leoN`, with matching artifacts named
`RT-AC68U_386.14_2-leoN.trx`.  Keep ASUS stock `386_52102` and the recovery
procedure available before installing any release build.
