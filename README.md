# cpu-sec-test-env

Build and run [`cpu-sec-bench`](https://github.com/comparch-security/cpu-sec-bench)
on every supported architecture from a single repository:

- **x86_64** — native host processes (the reference lane).
- **aarch64** — the benchmark's own scheduler is a host binary; the corpus runs
  through the kernel's `binfmt_misc` handler under `qemu-aarch64`, with variants
  for pointer-authentication (`pa`), branch-target-identification (`bti`) and
  memory-tagging (`mte`). The `pa` variant requests an explicit CPU model
  (`QEMU_CPU=max` — this venue's default model *plus* PAuth), and for `pa` that
  request is what makes its build executable here at all: the default model has
  no PAuth, and the lane's PAC-ret epilogue faults without it. The `mte` variant
  requests the same model to make its claim explicit — the default already
  advertises MTE, and the old `max,mte=on` spelling was rejected outright, so it
  had never reached a guest. Every
  aarch64-family stamp **before 2026-10-25** is a non-execution record: an
  exported `QEMU_VERSION` made each case print the emulator's version and exit 0,
  so those stamps carry no test information (see *Known caveats* before comparing
  anything against them).
- **riscv64** — host-built corpus booted inside a Linux 7.3.4 guest under
  `qemu-system-riscv64` (`-M virt`), results extracted over a virtio-9p share.
  The guest boots the `fw_jump.bin` this repository builds from its pinned
  OpenSBI v1.9 (not QEMU's bundled blobs).
- **riscv64 CFI condition lanes** — the two riscv64 families above each carry
  three CFI condition variants selected with the valued flag
  `enable_riscv64_cfi=<zicfiss|zicfilp|both>` (`=yes` aliases `both`):
  `<lane>-cfi` (both), `<lane>-cfi-zicfiss` and `<lane>-cfi-zicfilp`. A condition fixes three
  orthogonal things. **Build class (the bench's 2026-12-06 split):** the
  `zicfiss` condition builds the bench's armed glibc class (GCC
  16.1.0, `-march=rv64gc_zicfilp_zicfiss -fcf-protection=full`, dynamic): every
  corpus binary arms a Zicfiss shadow stack at startup and reports a hardware
  control-flow-protection violation as the CFI delivery codes (30 backward
  edge, 31 forward edge). The two musl-backed conditions build fully static
  musl corpora against the env-staged musl-CFI toolchain
  (`build/musl-cfi/`, next bullet — crtstuff and libgcc included, so the
  exit path walks only marked hooks): the `both` condition's binaries carry
  both MOP sets (built `-fcf-protection=full` under the shared musl staging)
  and its composed `.init_array` blob arms the shadow stack and then landing
  pads (LPE) — both edges enforced; the `zicfilp` condition builds the
  LP-enabled class (`-fcf-protection=branch`) and arms landing pads alone. In
  the musl measurement the classes' own indirect targets all carry landing
  pads (the compiler prefixes every address-taken label), a forward-edge
  hijack into a non-executable rodata mapping faults `SEGV_ACCERR` before the
  landing-pad check, and `ret` is exempt under Zicfilp-only — the pre-2026-12-05 rows'
  `FCFI` delivery 31 was the exit-path artifact the corrected staging
  closed (see Known caveats). The qemu `zicfilp` lane also carries the
  LP-readiness probe (next bullet).
  **Platform advertisement:** the qemu conditions compose the CPU request as
  base plus one `,<token>=on` per extension (`rva23s64,zicfiss=on`,
  `rva23s64,zicfilp=on`, and the both form — byte-identical to the bare
  `zicfiss,zicfilp` pin it replaced), and the venue conditions interpose the
  same extension list into the generated DTS through a dtc interposer.
  **Interpreter pairing** (venue only): every condition lane boots the
  CFI-verified `../NEMU-cfi` — only an enforcing interpreter can deliver the
  LP class's landing-pad faults, and the plain pinned interpreter compiles
  Zicfilp out (`lpad` decodes as a no-op under its defconfig), so the
  pre-LP pairing (plain interpreter for the zicfilp condition, measured
  2026-11-27) was re-keyed with the LP class. An advertisement naming
  `zicfiss` in front of an interpreter without the `ssp` CSR is a boot panic
  (measured 2026-11-17) — which is also why the plain lanes keep an
  advertisement-free platform.
- **LP-readiness probe** (`scripts/riscv64/guest/lpprobe.c`, planted on the
  `riscv64-cfi-zicfilp` lane) — a small static
  payload the deploy compiles with GCC 16: it reads the kernel LP state
  (`PR_GET_CFI`/`PR_SET_CFI`, selector `PR_CFI_BRANCH_LANDING_PADS`), then
  forks a child that enables-and-locks landing pads in one `PR_SET_CFI` call.
  An uninstrumented process cannot survive its own arming — the child dies
  `SEGV_CPERR` at its first lpad-less indirect call, and that death *is* the
  enforcement proof — so the probe reports raw state lines and a verdict:
  `GO(FCFI)` (kernel arms and enforces LP), `GO(CLEAN)`, `NO-GO(SET-FAIL)`,
  `NO-GO(ADVERT)` (the prctl refuses — LP not exposed), `NO-GO(STATE)`. The
  verdict line in the stamp's `lpprobe.out` is the bench successor's gating
  fact; measured **GO(FCFI)** at stamp `20261126T232958Z` (pre-LP-corpus), at
  the artifact-era LP stamp `20261128T184546Z`, and re-measured at the true LP
  stamp `20261204T182957Z` — the kernel LP
  prctl works on a zicfilp-only advertisement. The guest runs it under a
  `timeout` guard so an unexpected hang still publishes (`lpprobe-exit: 124`
  is the hang evidence).
- **CHERI** — two real lanes, `cheri_riscv64` and `aarch64-morello`: purecap
  CheriBSD 15.0-CURRENT guests under CHERI-LLVM's `qemu-system-riscv64xcheri`
  and `qemu-system-morello`, booted from pinned disk images with the corpus
  handed in over a read-only virtio-9p share and results collected from a
  writable one. Both lanes run the strict corpus; the only not-run records are
  platform build failures declared in the tracked bench registry's `skip`
  rows (see *Known caveats*).
- **riscv64-nemu** — the absorbed in-repo NEMU venue package
  (`scripts/riscv64_nemu/venue/`): the host-built corpus and the
  riscv64 scheduler run inside a Linux 7.3.4 guest emulated by the workspace's
  XiangShan NEMU (`../NEMU`, commit-pinned), with results extracted from the
  guest console. Deploy-first, like the system lanes; the NEMU location is a
  relative default, so the lane follows the workspace layout without an
  absolute path in `env.sh`. Every CFI condition boots the workspace's
  CFI-verified checkout (`../NEMU-cfi`, commit- **and** binary-sha256-pinned)
  — the only interpreter that can enforce the conditions' advertisements;
  the plain pinned `../NEMU` serves the plain lane alone.

The benchmark itself lives in the `benchmark/` git submodule
(`comparch-security/cpu-sec-bench`), consumed read-only at the commit pinned in
`env.sh`. The old `riscv-linux-sdk` submodule has been removed: the riscv64 lane
builds its own kernel, busybox and rootfs image from pinned sources.

## Prerequisites

One-time host setup (sudo needs a password, so this is a manual step):

```bash
sudo apt install qemu-system-riscv qemu-system-data qemu-user qemu-user-binfmt \
                 gcc-13-riscv64-linux-gnu g++-13-riscv64-linux-gnu \
                 gcc-13-aarch64-linux-gnu g++-13-aarch64-linux-gnu \
                 libhwasan0-arm64-cross
```

- `qemu-system-riscv` / `qemu-system-data` (10.2.1) — host-package provenance
  for the riscv64 lanes only: since the 2026-11-22 pin those lanes execute the
  source-built QEMU 11.1.3 (next bullet), so the distro packages are executed
  by no lane any more; they stay in this list and in every stamp's package
  record as host provenance. The lanes boot the `fw_jump.bin` built from the
  pinned OpenSBI, so
  `qemu-system-data`'s bundled blobs are no longer the lane's firmware source;
  the riscv64 guest kernel is built with the GCC 16.1.0 toolchain below, because
  its `CONFIG_RISCV_USER_CFI` Kconfig gate is a `cc-option` probe that gcc-13
  fails (the symbol then vanishes silently).
- The riscv64 lanes' emulator is a **one-time source build** of QEMU 11.1.3
  into `build/qemu-11.1.3/` (see Pins → QEMU). Configure
  `--target-list=riscv64-softmmu --without-default-features
  --enable-fdt=internal --disable-werror --enable-virtfs --enable-attr` and
  `ninja build/qemu-system-riscv64`; the release tarball is sha256-pinned in
  `env.sh`'s provenance comment (staged in `build/downloads/`), and the dtc
  wrap must be staged offline (copy the `subprojects/dtc` checkout from a
  verified extraction — meson would otherwise fetch it). **virtfs/9p is a hard
  requirement**: both riscv64 lanes extract their results over a virtio-9p
  share and have no fallback path, and `--without-default-features` silently
  disables the auto `attr` option the virtfs gate requires (the configure then
  dies with a misleading "requires libattr-devel" message — the headers are
  not the problem), so both feature flags are mandatory. The cycle's
  capability gate (config-host.h `CONFIG_VIRTFS` define, the
  `CONFIG_FSDEV_9P`-gated `fsdev_qemu-fsdev.c.o` object, `-device help`
  listing `virtio-9p-device`) keeps a silently virtfs-less build from ever
  passing.
- `qemu-user` + `qemu-user-binfmt` (10.2.1) — the aarch64 lane's execution path:
  every aarch64 ELF runs under `qemu-aarch64` via the kernel's binfmt handler
  (registering that handler is root-only, which is why it is in this list).
- The cross toolchains (13.4.0) build the plain riscv64 family's corpus, the
  guest image and the aarch64 corpus; `libhwasan0-arm64-cross` supplies the MTE
  lane's `-fsanitize=hwaddress` runtime.
- A built XiangShan NEMU interpreter for the `riscv64-nemu` lane: a sibling
  `NEMU` checkout resolved by the repo-relative default
  `NEMU_DIR=../NEMU` with `NEMU_BIN=$NEMU_DIR/build/riscv64-nemu-interpreter`
  built from it, at the pinned `NEMU_COMMIT`, using the defconfig
  `riscv64-xs_defconfig` (`export NEMU_HOME=$PWD` inside the checkout, then
  `make riscv64-xs_defconfig && make`). Since 2026-12-09 both venue pins sit
  at one upstream source commit — the merge that landed PR #1211 — and the
  plain/CFI split is per defconfig build: this defconfig compiles CFI out,
  correct for the plain lane and wrong for the CFI conditions.
  `NEMU_DIR`/`NEMU_BIN` are one
  overridable pair (absolute paths allowed); the lane records the binary's
  sha256 and compares it run-to-run rather than pinning it, so a stale local
  build is disclosed, not silently reused.
- **GCC 16.1.0 riscv64 toolchain** (`riscv64-unknown-linux-gnu-*`) for the
  guest kernel, every CFI condition's corpus (`zicfiss` armed glibc,
  `zicfilp` musl LP, `both` musl both-edges — both musl-backed classes
  consume the env-owned staging) and the LP-readiness
  probe — the workspace's `riscv-gnu-toolchain`
  build, resolved by the repo-relative default
  `RISCV64_GNU_PREFIX=../riscv/bin/riscv64-unknown-linux-gnu-` (an absolute
  override wins). gcc-13 has neither Zicfilp/Zicfiss nor the user-CFI
  Kconfig gate, so the kernel and the condition corpora cannot be built with it.
  The plain lanes' corpus stays on the apt cross toolchains above. The GCC
  source tree itself (`GCC_TOOLCHAIN_SRC`, repo-relative default
  `../riscv-gnu-toolchain/gcc`; its `gcc/BASE-VER` must equal the cross g++'s
  reported version) feeds the env-owned musl-CFI staging below.
- **The env-owned musl-CFI staging** (`scripts/riscv64/stage_musl_cfi.sh` →
  `build/musl-cfi/`) — both musl-backed conditions' (`zicfilp`, `both`)
  corpora are fully static
  against a musl 1.2.6 libc, a libstdc++ and a target libgcc, all built with
  the class's own `-fcf-protection=branch` (`-march=rv64gc_zicfilp`)
  instrumentation, plus the marked crtstuff set (`crtbegin.o`, `crtbeginS.o`,
  `crtbeginT.o`, `crtend.o`, `crtendS.o`, built at the libgcc dir so the
  `-B` startfile search wins) and the class-marked libgcc archives — without
  them the link pulls the toolchain's unmarked `crtbeginT.o` and links the
  staging's own but class-unflagged `libgcc.a`, and musl's exit walker dies
  on the unmarked `.fini_array` hooks (the
  exit-path artifact the 2026-12-05 cycle closed). The staging asserts the
  marks itself — `lpad` as the first instruction of `__do_global_dtors_aux`
  (crtbegin.o and crtbeginT.o, the measured link pull) and of
  `release_registered_frames` (libgcc.a) — at every success exit, and every
  musl-backed stamp carries the staging fingerprint (`musl-cfi-pinset:` in
  `versions.txt`; the =zicfiss glibc stamps carry none — their corpora never
  see the staging; on the LP class its absence marks the pre-2026-12-05
  artifact-era stamps). The =both corpus's units additionally compile the
  both MOP set (`-fcf-protection=full` over the same staged sysroot); the
  condition's identity gate (`--expect-musl-both`) asserts both ISA tags and
  the shadow-stack census that the LP class forbids.
  The staging builds once from the pinned musl tarball
  (`MUSL_VERSION`/`MUSL_URL`/`MUSL_SHA256` pins) and the GCC source tree
  above; the corrected recipe's cold run measured 508 s (2026-12-05), and
  `MUSL_CFI_BUILD_TIMEOUT` (1800 s) bounds the standalone build. The musl-backed
  deploy legs never build — they verify the staged layout and fail fast
  naming the standalone command when it is absent:
  `timeout "$MUSL_CFI_BUILD_TIMEOUT" bash scripts/riscv64/stage_musl_cfi.sh`.
- A CFI-verified NEMU checkout for the `riscv64-nemu-cfi` lane: a sibling
  `NEMU-cfi` at the pinned `NEMU_CFI_COMMIT` — since 2026-12-09 the same
  upstream source commit as the plain pin (the merge that landed PR #1211;
  corner-for-corner validated by the workspace's CFI research cycles and the
  2026-12-09 probe gate at the merge), built with the defconfig
  `riscv64-xs-cfi_defconfig` (`export NEMU_HOME=$PWD` inside the checkout,
  then `make riscv64-xs-cfi_defconfig && make`),
  with `NEMU_CFI_BIN=$NEMU_CFI_DIR/build/riscv64-nemu-interpreter` — the
  binary's sha256 is a hard pin here, because an interpreter that is not the
  CFI-verified build must not publish an armed stamp.

The CHERI lanes additionally build their two emulators and their guests with the
pinned `cheribuild`, which needs five more host packages:

```bash
sudo apt install libarchive-dev libarchive-tools libpixman-1-dev \
                 libslirp-dev libcap-ng-dev
```

- `libarchive-dev` — every CheriBSD build (`pkg-config libarchive`).
- `libarchive-tools` — supplies `bsdtar` for the sysroot packaging step.
- `libpixman-1-dev`, `libslirp-dev`, `libcap-ng-dev` — the pinned QEMU build's
  system-emulation dependencies (the 9pfs block needs `libcap-ng`).

Two CheriBSD-build quirks are handled *in the repository*, so no host change is
needed: `scripts/cheri/glibc-c23-shim/` is injected as `CPATH` to neutralise
this host's glibc-2.43 C23 `strchr` macro during the world build (self-scoping —
CPATH is searched after every `-I`), and the build script unsets
`SOURCE_DATE_EPOCH` for the cheribuild invocation because BSD `newvers.sh`
validates it with `date -r <epoch>`, which GNU `date` misreads as a filename.

Also required: the bench pin (`env.sh` `BENCH_COMMIT`) must exist on the public
`comparch-security/cpu-sec-bench` remote — a clean submodule checkout resolves
exactly that commit, and the lanes depend on the machinery it carries. Caveat
(2026-12-10): the current pin `21aaef4` and its predecessor `615f653` are
local-only until the bench-side push — the public remote resolves `2dbff87`
and every predecessor (the 2026-12-08 push landed `b3ccaf1`, `aea30d4`,
`8ee80d6`, `90ce6db` and `2dbff87`); until the next push lands, a fresh clone
cannot fetch the committed submodule pointer, so this repository's own commit
is not freshly-clonable either.

Every lane's `deploy`/`prepare` step re-checks the pinned items and fails fast
naming whatever is missing.

## Usage

```bash
make ARCH=<lane> [enable_aarch64_<pa|bti|mte>=yes] [enable_riscv64_cfi=<zicfiss|zicfilp|both>] <deploy|run|clean|dump>
```

The valued `enable_riscv64_cfi=<zicfiss|zicfilp|both>` flag selects a CFI
condition variant of a riscv64-family lane (`=yes` aliases `both`): on
`ARCH=riscv64` it selects `riscv64-cfi` (both), `riscv64-cfi-zicfiss` or
`riscv64-cfi-zicfilp`, and the same triple on `ARCH=riscv64-nemu`. It is
refused on every other lane, on any value outside the set, and when combined
with `enable_riscv64_cheri`.

| Command | What it does |
|---|---|
| `make ARCH=x86_64 run` | Builds and runs the bench natively; results in `results/x86_64/<stamp>/` |
| `make ARCH=aarch64 run` | Plain aarch64 lane (through binfmt) |
| `make ARCH=aarch64 enable_aarch64_pa=yes run` | Pointer-auth variant (same for `bti`, `mte`; one variant at a time) |
| `make ARCH=riscv64 deploy` | Builds the OpenSBI firmware, kernel + busybox + rootfs image + corpus (`build/riscv64/`) |
| `make ARCH=riscv64 run` | Boots the image, runs the corpus in the guest, extracts results |
| `make ARCH=riscv64 enable_riscv64_cfi=<value> deploy` / `run` | A CFI condition variant of the riscv64 lane — `both` → `riscv64-cfi` (the musl both-edges class, both extensions advertised; needs the staged `build/musl-cfi/` and boots with the raised `QEMU_MEM_RISCV64_MUSL_CFI` memory), `zicfiss` → `riscv64-cfi-zicfiss` (the armed glibc corpus, zicfiss-only advertisement), `zicfilp` → `riscv64-cfi-zicfilp` (the LP-enabled static musl corpus under a zicfilp-only advertisement + the LP-readiness probe; needs the staged `build/musl-cfi/` and boots with the raised `QEMU_MEM_RISCV64_MUSL_CFI` memory); artifacts under `build/<lane>/` and `results/<lane>/` |
| `make ARCH=cheri_riscv64 deploy` | Builds the CHERI riscv64 emulator, the CheriBSD disk image and the corpus (a cold `deploy` is a world build — hours) |
| `make ARCH=cheri_riscv64 run` | Boots the pinned image under `qemu-system-riscv64xcheri`, runs the corpus in the guest, collects results in `results/cheri_riscv64/<stamp>/` |
| `make ARCH=aarch64-morello deploy` / `run` | The Morello lane (`qemu-system-morello`, UEFI + `loader(8)`); results in `results/aarch64-morello/<stamp>/` |
| `make ARCH=riscv64-nemu deploy` | Stages the corpus through the shared orchestrator and builds the guest image and its rootfs through the absorbed venue package (`build/riscv64-nemu/`); seeded caches make it run offline |
| `make ARCH=riscv64-nemu run` | Boots the image under the pinned NEMU, runs the whole suite in the guest, extracts the results from the console |
| `make ARCH=riscv64-nemu enable_riscv64_cfi=<value> deploy` / `run` | A CFI condition variant of the NEMU lane — every condition boots the CFI-verified interpreter: `both` → `riscv64-nemu-cfi` (the musl both-edges class over a both-advertising venue DTB with the raised `NEMU_VENUE_MUSL_CFI_MEM_SIZE` memory node; needs the staged `build/musl-cfi/`), `zicfiss` → `riscv64-nemu-cfi-zicfiss` (armed glibc corpus, zicfiss-only DTB), `zicfilp` → `riscv64-nemu-cfi-zicfilp` (the LP-enabled static musl corpus, zicfilp-only DTB with the raised `NEMU_VENUE_MUSL_CFI_MEM_SIZE` memory node — the LP-readiness probe is a qemu-family payload and this lane carries none); artifacts under `build/<lane>/` and `results/<lane>/` |
| `make ARCH=<lane> clean` | Removes that lane's build tree and the bench's generated files |
| `make ARCH=x86_64 dump` | The bench's own dump target (the system lanes refuse: their corpora are staged corpus-keyed — riscv64's and the CHERI lanes' binaries live inside their guest images) |

`ARCH` defaults to the host architecture. `deploy` is implicit for the host
lanes — `run` does everything. For the riscv64 family (plain and every CFI
condition) and the CHERI lanes,
run `deploy` first, then `run` (each is wrapped in its own `timeout`, except the
riscv64-nemu family: its run leg carries no outer `timeout`, and its bound is
two-tier instead — the platform's inner NEMU timeout at `LANE_RUN_TIMEOUT` and
the lane's own watchdog at `LANE_RUN_TIMEOUT + 120 s`, so the platform's
diagnosis fires first). The
riscv64-nemu lane's NEMU location is a *relative* default —
`NEMU_DIR=../NEMU`, `NEMU_BIN=$NEMU_DIR/build/riscv64-nemu-interpreter`,
resolved against this repo's root — so a checkout elsewhere overrides both
together (absolute paths allowed); the lane asserts the checkout's `HEAD`
equals the pinned `NEMU_COMMIT` on deploy **and** on run, and compares the live
binary's sha256 against the **deploy** meta's `nemu_bin.sha256` (as well as the
run meta's own value), so a rebuild between deploy and run is caught instead of
silently booted. A first cold deploy needs
the network (three source checkouts) and takes roughly an hour and a half; with
the caches seeded the deploy is offline and settles in minutes. The CHERI
lanes' run legs are the long pole, not their deploys: a guest boot drives the
full corpus over the console and is bounded by `LANE_RUN_TIMEOUT` (+120 s outer
watchdog) — observed boots land comfortably inside the cap, and the lane
timeout, not the wall clock, is the contract. The CHERI lanes'
`deploy` splits its timeouts deliberately: the cheap legs (source staging,
`prepare.sh`) carry `LANE_DEPLOY_TIMEOUT`, while the emulator and image builds
carry `CHERI_BUILD_TIMEOUT` (86400 s) — an outer `LANE_DEPLOY_TIMEOUT` would
fire in the middle of a world build and make the inner bound dead.

**One lane at a time.** The bench tree is a single mutable workdir: every
lane entry point takes an advisory lock on `build/.lane.lock` and a second
concurrent lane fails fast, naming the holder. Every lane run — success or
failure — copies its artifacts into `results/`, cleans the bench submodule and
verifies it is clean; a run that hits its timeout (exit 124) aborts without
publishing anything.

## Output layout

```
build/<lane>/               lane build trees
                            riscv64: kernel/ busybox/ stage/ Image rootfs.cpio manifest.json
                                     (plus fw_jump.bin, built from the pinned OpenSBI)
                            riscv64-cfi: its own stage/ manifest.json and corpus; the
                                     kernel Image and fw_jump.bin are shared, read-only
                            riscv64-cfi-zicfiss / riscv64-cfi-zicfilp: their own stage/
                                     manifest.json and corpus under the condition's
                                     toolchain; Image and fw_jump.bin shared, read-only
                            riscv64-cfi (the both condition): its own stage/ + corpus/
                                     under the shared musl-CFI staging; Image and
                                     fw_jump.bin shared, read-only
                            riscv64-nemu-cfi and its -zicfiss/-zicfilp conditions: their
                                     own platform/ + corpus/, seeded from the plain
                                     lane's platform sources
                            (the image manifest lives at build/<lane>/manifest.json
                             and the staged corpus manifest at
                             build/<lane>/corpus/manifest.json — under build/,
                             never in results/)
results/<lane>/<UTC-stamp>/ results.json  results.dat  versions.txt
                            (+ variables.json on x86_64, riscv64, and the
                             aarch64 family except `aarch64-mte` — its set-var
                             producer does not survive the HWASan build;
                             + boot.log and guest-status.txt on riscv64;
                             + lpprobe.out on riscv64-cfi-zicfilp (the probe is
                              a qemu-family payload; the venue's zicfilp
                              condition carries no probe)
results/cheri/probe-<date>.json   CHERI dialect probe evidence
build/cheri/                CHERI lane build root (sources, SDK, emulators,
                            pinned disk images, versions-spike.txt)
results/cheri_riscv64/<UTC-stamp>/   results.json  results.dat  versions.txt
results/aarch64-morello/<UTC-stamp>/     + guest-status.txt  variables.json (both lanes)
                                     the full guest console transcript is
                                     build/<lane>/console.log, outside results/
results/riscv64-nemu/<UTC-stamp>/   results.json  results.dat  boot.log
                            meta.json  meta.deploy.json  versions.txt
                            (+ variables.json when the registry's set-var
                             records ran; the deploy's image lives under
                             build/riscv64-nemu/platform/, its staged corpus
                             under build/riscv64-nemu/corpus/)
results/riscv64-cfi/<UTC-stamp>/     results.json  results.dat  versions.txt
                            boot.log  guest-status.txt  (the both condition)
results/riscv64-cfi-<condition>/<UTC-stamp>/   the same shape; zicfilp adds
                            lpprobe.out
results/riscv64-nemu-cfi/<UTC-stamp>/   results.json  results.dat  boot.log
                            meta.json  meta.deploy.json  versions.txt
                            (the both condition; same shape as its plain lane)
results/riscv64-nemu-cfi-<condition>/<UTC-stamp>/   the venue shape
                            (the zicfilp condition: the CFI-verified interpreter, no probe)
results/comparison-<name>/  comparison.json  comparison.md — the lane-comparison
                            snapshot (machine-local; see *Comparing lanes*);
                            the `<name>` is the cycle's dated label in recent
                            cycles (e.g. `comparison-2026-12-07-2dbff87-both-pair`)
                            or the tool's `<UTC>-<pid>` default
```

`versions.txt` is the host-provenance record: the env.sh pins, the dpkg versions
of the packages above, the host `uname`, the bench checkout (`bench-head:` and
`bench-tree:` — the commit and a dirty-aware describe; a failing `git` records an
`unavailable` sentinel with its rc, never a value), and the run's outcome
(`run-status: ok`, or `run-status: failed (rc=N)` from the collector's own final
rc). A condition lane's stamp also carries a `cfi-extensions:` line — the
lane's platform CFI advertisement, verbatim from `CFI_EXTENSIONS` (`zicfiss`,
`zicfilp` or `zicfiss,zicfilp`) — and a class flag line carrying the bench
class value (`enable_riscv64_cfi=zicfiss` on the armed glibc condition,
`enable_riscv64_cfi=zicfilp` on the LP condition, `enable_riscv64_cfi=yes`
on the both condition — the composite carrier falls to the `=yes` alias under
exact-equality matching); the plain lanes' stamps
carry neither. The musl-backed conditions' deploy logs additionally carry the
`assert_class_identity` identity evidence — the staged corpus enumerated from the
manifest and proven fully static and class-tagged, with the per-mode census
(`--expect-musl-lp`: `lpad` present, `sspush`/`sspopchk` absent per unit;
`--expect-musl-both`: both ISA tags, the aggregated lpad/sspush/sspopchk
census) — and the armed glibc condition's deploy runs the `--expect-glibc`
gate (dynamic `ld-linux` interpreter, NEEDED present, `zicfiss`-tagged, the
SS census); the venue musl-backed deploy logs add the patched-memory DTB
assert (1 GiB) while
the plain and =zicfiss venue lanes assert the unpatched 128 MiB node. The
musl-backed stamps also carry the staging fingerprint (`musl-cfi-pinset:` —
the =zicfiss stamps none). Every riscv64-family stamp (both venues, every
condition) also carries a `# kernel` section naming the guest-kernel Image path
and its sha256 — on the qemu family the exact `-kernel` boot input, on the NEMU
family the venue's padded working copy, mirror-verified against the deploy
meta's `kernel_image` entry before the boot. Stamps predating 2026-12-09 carry
no kernel section (the era mark).
On the host lanes (x86_64 and the aarch64 family) the collector treats
`results.json` and `results.dat` as required and parseable — absence, emptiness
or malformed JSON fails the collection — and `variables.json` stays optional. On
the riscv64 lane the guest's
`test/sys_info.txt` carries the guest-side truth (guest kernel and cpuinfo plus
only the pin lines — never the host `uname`). On the riscv64-nemu lane the stamp
adds the run's `meta.json` (platform, bench commit/tree, image and NEMU
sha256s, the record counts, the guest exit code and the good-trap flag) and the
deploy's `meta.deploy.json` (the corpus compiler, the pinned inputs, the image
and rootfs sha256s), and `versions.txt` gains a `# nemu` section: the binary's
path, its `HEAD`, `describe --always --dirty` and its sha256. `versions.txt` embeds `env.sh` verbatim, so that file must stay
credential-free — any token-bearing line would flow into every published
stamp (a close-out gate greps the file for credential-shaped keys).
Those two metas
are the authoritative tree/provenance record for this lane — since the venue's
scratch-tree rebuild, a clean bench checkout no longer carries a spurious
`-dirty`; the suffix now means the tree an image or corpus came from really was
uncommitted (see *Known caveats*).

`manifest.json` records the corpus as deployed: the bench commit, the lane, the
keyed per-unit file list with sha256 and mode, the registry's side files and the
declared support files, and the records the lane skips — each with the reason its
registry row declares.

Within `results.json` and `results.dat` the `run-time` and `make-time` fields
are per-run wall-clock timers: they differ between any two runs by construction
and carry no code meaning — stamp-to-stamp equivalence is asserted
record-level (whole documents equal minus those timers, every `result` and
`file-size` identical), never byte-level.

### Comparing lanes

`python3 scripts/common/compare_lanes.py` classifies the newest stamp of each
selected lane against the pin itself: the registry is read with
`git show <pin>:configure.json`, so the classification source is pinned by
construction and immune to checkout drift between the lane runs and the gate.
The default lane set is the seven executable lanes (x86_64, the four aarch64
variants, riscv64, riscv64-nemu); the CFI condition lanes (`riscv64-cfi` and
`riscv64-nemu-cfi`, each with its `-zicfiss` and `-zicfilp` condition
variants) and the two CHERI lanes (`cheri_riscv64`,
`aarch64-morello`) are **not** in the default set — they are named explicitly
with `--lanes` and are graded per class, with stamps admitted from their
recorded pins via the registry-only-delta evidence mode: classification is
always against the classification pin's registry, and the mode admits a stamp
when the bench delta between
its recorded pin and the classification pin names `configure.json` and plan
archives only, and refuses it otherwise, so a mixed-pin set compares only
where the delta shape permits (since the 2026-12-06 CFI split the condition
families grade as same-class venue pairs; the 2026-11-25 re-stamp's
eleven-lane gate named the full non-default set explicitly).
`--reference` (default `x86_64`) is the lane
every other lane's codes are compared against; `--out` (default
`results/comparison-<UTC>-<pid>`) is where the snapshot's `comparison.json` and
`comparison.md` land.

The classification pin is `env.sh`'s `BENCH_COMMIT`; `--registry-pin` names it
explicitly for the registry-only-delta evidence mode. A pin bump that does not
re-stamp renders every existing stamp non-comparable — unless the bench delta
between the stamps' recorded pin and the registry pin names `configure.json`
and plan archives only (a delta that cannot move a corpus key), in which case
the stamps are accepted and the delta is recorded in the snapshot's
`comparison.json` (`registry.mode: registry-only-delta`, the accepted deltas
listed under `registry.accepted_deltas`); any other delta keeps the refusal.

The tool refuses rather than guesses (exit 2): a mixed pin outside the
registry-only-delta rule, a stamp that is not a completed run (`run-status` missing or failed, an
evidence-only stamp, a missing or unparsable `results.json`), a `bench-tree`
that is absent, `unavailable`, or `-dirty`, a missing reference lane, a pin not
in the submodule's object store, or input past the size cap or malformed. A lane
may be named deliberately absent with `--allow-absent` — recorded in the
snapshot, not gate-failing.

Retired stamps live under `results/<lane>/retired-<pin>/` (the pre-restamp
relocation each lane's run performs). Selection considers only directories that
carry a `versions.txt` at their top, so retirement directories are inert: a
lane whose only entries are retirement directories reads as absent, and a
newest stamp that exists but fails the completeness checks is still a named
exit-2 refusal.

The exit code is the gate: `0` — every selected lane complete and every record
in {`clean`, `declared`, `not-run-skipped`, `class-masked`}; `1` — a gate
failure (`out-of-expect`, `build-failed`, `prerequisite-unsatisfied`,
`missing-from-lane`, `extra-record`, an absent lane without `--allow-absent`, a
stamp whose `run-status` is failed); `2` — a refusal. **A nonzero exit IS the
finding** — disposition it in a report or a deferred issue; it is never bypassed.

Two verdicts need their class spelled out. `not-run` splits by the scheduler's
own two counts: the count without a make status is a declared platform skip
(`not-run-skipped`, benign); the same count with a make status is a build
failure (`build-failed`, and the status is named). `class-masked` is scoped to
the HWASan lane: on the `aarch64-mte` stamp, a `99` on a `set-var` producer is
the calibration producer whose HWASan build aborts before it can measure (the
constant is left undeclared by design); the same code on a producer anywhere
else is `out-of-expect`.

Snapshots are machine-local (`results/` is gitignored and never committed); the
tool under `scripts/common/` is the durable artifact, and this section carries
the command, never a recorded result.

## Pins

All pins live in `env.sh` only — no script hard-codes them.

| Item | Pin |
|---|---|
| bench commit | `21aaef4cd1a2c67e910a62fae6de175c444fa279` — the measured-declarations cycle ("Declare the measured CFI outcomes of the exec-page and unwinding records", 2026-12-10; measured 2026-12-09 from the P3 stamps): the five corpus-unit records gain the measured `expect-results` — 31 (the genuine FCFI catch on the four LP-armed lanes, record-identical across the venue pairs) and 262 (`cheri_riscv64`'s raw signal-6 death) on the two exec-page-gadget records, 30 (the armed-SSE unwinding rejection on the four SS-armed lanes, all three depths) and 99 (the `aarch64-mte` HWASan abort) on the three unwinding records — plus the dated measured-marks annotations (the falsified bti 19 prediction; Morello's staging-denial 5; the unexercised 31 unwind branch). Registry+plans-only delta (`configure.json`, the two plan archives, `plans/content.json`), so the consuming env cycle pinned it and re-graded **all fifteen stamps** in the registry-only-delta evidence mode (2026-12-10, no lane runs): seven invocations (`compare_lanes.py --registry-pin`) — the four same-class venue pairs (plain, =both, =zicfiss, =zicfilp), the pin-uniform seven, and the two CHERI singles — grading green with zero findings everywhere; the four venue pairs record-identical (`divergences` empty — the armed pairs deliver the declared 31s and 30s identically across venues), the CHERI singles single-lane gate-green runs (every record clean, declared, or a declared build skip); the plain seven's documented cross-platform matrix unchanged in shape — every row declared or class-masked, the three new unwind rows carrying `aarch64-mte`'s declared 99. Beneath it, `615f65305b5285857982158de844d0b3de7fae0e` — the corpus-units cycle ("Add the exec-page-gadget and C++ exception-unwinding corpus units", 2026-12-09): two new corpus units (`cfi/exec-page-gadget.cpp`, `cfi/cxx-exception-unwind.cpp`) join as five measure-then-declare records — predictions live in the registry comments, the declared `expect-results` carry only the precondition/completion codes (`4`/`5` on the gadget records, `1`/`4` on the unwinding records) — and `lib/include/exec_page.hpp` is the new link input, corpus-wide. The consuming env cycle ran the bench rule's armed-lane neutrality canary first (GREEN: the offset-consuming records and stack offsets delivery-neutral vs the `b3ccaf1` incumbent) and then re-stamped **all fifteen corpus-carrying lanes** at this pin (2026-12-09, the pins-uniform sweep): every lane's newest stamp is a `615f653` stamp passing the sweep's per-stamp contract — the full tracked registry (251 records at this pin), the five new records present on every lane, the P1 kernel section on the eight riscv64-family stamps, the interpreter pin on the four NEMU stamps, `musl-cfi-pinset` on the four musl lanes and absent on the other eleven. The measured surface (the B2 declaration input, harvested 2026-12-09): the exec-page gadget delivers the genuine FCFI catch (31) on all four LP-armed lanes on both venues — the `defer-issue-lp-forward-edge-catch-unmeasured` demonstration input — 0 on the zicfiss/plain/host lanes, 262 on `cheri_riscv64`, and 5 on `aarch64-morello` (the registry-declared staging-denial outcome: purecap W^X denies the RW→RX staging mprotect; adjudicated 2026-12-09 as the anticipated per-platform measurement, B2 declares); the armed-SSE unwinding records deliver 30 on the two SS-armed classes (`=zicfiss` glibc, `=both` musl) — the `defer-issue-exception-unwinding-cfi-probe-unexercised` measurement input — and 0 on LP-only/plain/host (novel: 99 on `aarch64-mte`); no 4, no 1, no 20 anywhere. Beneath it, `2dbff870178ad38f30516fc64113dada10da994a` — the =both class's registry declaration plus the Phase-3 plan archive's measured retrospective ("Declare the =both class's measured surface in the registry", "Annotate the Phase-3 plan archive with the measured retrospective", 2026-12-07): the amendment set is exactly four `expect-results` 267 texts (`mss-write-spray-cross-page-in-heap` and the mts trio — `mts-double-free`, `mts-write-by-double-free-reallocate`, `mts-access-by-double-free-reallocate`), each reworded in place from "on the LP-enabled build class (enable_riscv64_cfi=zicfilp)" to "on the LP-enabled and armed both-extension build classes (…=zicfilp or =both)" — the rows whose musl-allocator SIGSEGV the =both class delivers identically (the twelve 30 texts were already generic over `enable_riscv64_cfi` and accurate for both armed classes); the reword is text-only (267 was already a declared key — no classification can move), and the Phase-3 bench plan archive gains a dated retrospective noting the unperformable probe mandate and the superseded drafting text. Registry+plans-only delta (four paths: `configure.json`, the two plan archives, `plans/content.json`), so the consuming env cycle pinned it and re-graded the FOUR armed stamps in the registry-only-delta evidence mode — TWO same-class venue-pair comparisons (`--registry-pin` at this pin), both green with zero findings and `divergences` empty: the =both pair reads clean=207/declared=39 and the =zicfiss pair clean=213/declared=33, record-identical across venues (246 records each; the classes' 11-record cross-class code delta is by design and kept out of the divergence artifacts by the separate-invocation grading); at this pin the plain and LP stamps were recorded at `90ce6db` — refused here by the split's source delta (the refusal evidenced by the cycle's probe), their grading retained from the `aea30d4` re-grade, and the host and CHERI lanes kept their `0eb79b6`-era stamps — the per-class record the 2026-12-09 corpus-units sweep superseded by re-stamping all fifteen lanes at `615f653`. Beneath it, `b3ccaf1550e87f003a74c6ede26325caa9975b3c` — the armed-class split ("Split the armed CFI class: =zicfiss keeps glibc, =both arms both edges", 2026-12-06): the `zicfiss` value keeps the armed glibc branch verbatim (byte-identical corpus, bench-proven), while `=yes`/`=both` moves to the shared `=branch` musl staging with both MOP sets and the composed `CSB_CFI_SELF_ARM_BOTH` blob (shadow stack armed, then landing pads — a negative `PR_GET_CFI` is a loud code-20, the class requires the both-extension advertisement); the genuine-31 surface is dead by design on the musl link (NX rodata — the forward `cfi-*rodata` rows deliver 16, the backward `cfi-return-to-instruction-in-*` rows 30 via the shadow-stack return check). A source delta (Makefile, `lib/posix/signal.cpp`, `acc/get-ra-offset.cpp`, docs, plan archives; registry untouched), so the consuming env cycle re-stamped the armed quadruple at the pin: the =both pair record-identical across venues (`{0:207, 1:9, 2:2, 16:12, 30:12, 267:4}`, clean=207/declared=39, zero out-of-expect — zero declaration gaps on this surface), both =zicfiss re-stamps record-identical to their `90ce6db`-era predecessors (0/246 moved — the byte-identity premise proven by measurement), the canary literals all green on the first =both boot (2026-12-07). Beneath it, `aea30d415726fd9c062ad283188f61680953628c` — the registry amendment ("Remove the artifact-era LP outcome declarations from the registry", 2026-12-05): the 228 stale `"31"` entries removed across 228 records (212 T1/T3 merged, 13 misattributed T2, 3 never-delivered trio), removals-only, the true LP measurement `{0:217, 1:7, 2:2, 16:16, 267:4}` staying fully declared — figures dated to this pin (a 2026-12-05 snapshot); registry-only delta (`configure.json` + plan archives — a shape that cannot move a corpus key), so the consuming env cycle pinned it and re-graded all eight riscv64-family stamps in the registry-only-delta evidence mode (`compare_lanes.py --registry-pin`), grading green with zero findings: the LP rows read `217 clean / 29 declared` on both venues, record-identical, zero `31`/`20`/`21` (2026-12-05). Beneath it, `90ce6db55f8d7bd2a73341c2df3ea40ee4a9f6bd` — the LP-enabled corpus class ("Add the LP-enabled (zicfilp-only) corpus class"): `enable_riscv64_cfi=zicfilp` selects a fully static, CFI-instrumented musl/libstdc++ corpus (built with the GCC 16 pin at `-march=rv64gc_zicfilp -fcf-protection=branch`) whose corpus binaries carry landing pads but no shadow-stack ops. A source (non-registry) delta — `lib/posix/signal.cpp` (the LP blob's guard) plus the Makefile's class blocks — so corpus keys are unchanged and the consuming env cycle is a real re-stamp of the riscv64 family (the `--registry-pin` evidence mode refuses a source delta): the 2026-11-29 re-stamp put all six classical riscv64 lanes record-identical to their predecessors (only the carved `cfi-return-to-parent-non-call-site-by-vfunc` moved, 1→0, per its epoch-level carving) and produced the two LP rows of the artifact era — record-identical to each other across the venues; their 31 (`FCFI`) delivery on most records was later measured as the exit-path artifact (the toolchain's unmarked `crtbeginT.o` plus the staging's own class-unflagged `libgcc.a` — see *Known caveats*), and the 2026-12-05 true re-stamp at this same pin supersedes them as the LP measurement. At this pin the non-riscv64 lanes kept their `0eb79b6`-era stamps: the delta is class-conditional and their corpora could not see it (the class-condition argument, plus the x86_64/aarch64 object-identity check at `0eb79b6` vs `90ce6db`) — retention the 2026-12-09 sweep ended, those lanes re-stamped at `615f653`. Beneath it, `8d07b2a5a78638b686919d2c9390b5a7e4dfce99` — the morello-260 declaration ("Declare the held morello cfi-return-without-call outcome (260)"): one `expect-results` entry joins `cfi-return-without-call` — 260 (256+SIGILL) is Morello's own rendering of the pushed-out-frame return family (the sibling ports deliver the declared 16/266 bus-error renderings; this port dies on a raw SIGILL the case's SIGBUS trip-wire does not catch), reproducible across pins and payload generations and named site-neutrally over both stamps (the f4c916a-era `20261024T134855Z` and the 0eb79b6-era `20261124T174337Z`) — the observation the 2026-10-25 intent check held undeclared for exactly one guest-side measurement, now declared as a platform-scoped diagnostic, never a CFI delivery. Registry-only delta (corpus keys hash the macro map alone; catalog unchanged), so the eleven stamps recorded at `0eb79b6` stayed valid: the consuming env cycle pinned the declaration and re-graded all eleven stamps in the registry-only-delta evidence mode (`compare_lanes.py --registry-pin`), grading green with zero findings and exactly one verdict flip — the held row, out-of-expect → declared, whose era-registry teeth re-grade reproduced the pre-declaration grading identically on all eleven lanes (2026-11-26). Closes `declare-aarch64-morello-cfi-return`, delivered bench-side from the env repo's pending-defer envelope. Beneath it, `0eb79b6aaf4ed5b77c5c20ad858ff343f1ae003e` — the deferral-disposition batch ("Resolve six open deferrals: ARCH-forcing hoist, skip-row retirement, evidence closure"): the bench Makefile hoists both flag forcings above the first ARCH consumer (flag-only invocations compose the forced ARCH everywhere — nine mis-compositions fixed, including the morello extractor — with the lane forms verified byte-identical bench-side), and the falsified `acc-get-frame-size` skip row is retired (GET_SP_LOC exists against the pinned purecap sysroot; compile proven bench-side), which puts the record live on `cheri_riscv64` and unlocks its consumer `cfi-return-without-call` from the literal-token `-vframe-size` fallback — the bench's successor-obligation note names both records. Not a registry-only delta (the Makefile changes), so the consuming env cycle re-stamped **all eleven** lanes at the pin: the 2026-11-25 eleven-lane re-stamp — the nine established lanes record-identical to their predecessor stamps (zero result/file-size diffs, variables byte-identical where published), the two CHERI lanes' first full grading at the current registry, and the eleven-lane comparison gate (explicit `--lanes`, same-pin) green except its single pre-declared finding (morello's `cfi-return-without-call`=260 — the held-row observation, reproduced, filed bench-side for the declare-or-fix decision). Beneath it, `83bb545d194d935f655729a4ca5857c07ff8b1c5` — the scheduler-safety batch ("Bound the scheduler's argv pool and initialise read-cross-segment's tc"): `argv_conv`'s copies into the fixed 32×256 argument pool now guard `i >= 32` and `length >= 256` with the named Parse-abnormality fail-fast (exit 1, no result code minted; in-range behavior unchanged), and `mss/read-cross-segment.cpp`'s `tc` is initialised to `'?'` in the `rv = 1` house-sentinel form (it used to be read uninitialised when `des_type` fell outside its switch; scope unchanged) — registry, catalog and result-code contract untouched. Its behavioural evidence is this repository's 2026-11-24 nine-lane re-stamp: every lane record-identical to its predecessor stamp (whole documents equal minus the per-run `run-time`/`make-time` wall-clock timers, every `result` and `file-size` identical, `variables.json` byte-identical where published), the comparison gate green with identical graded counts and an identical divergence table. Beneath it, `04f880b998565138c5697ca769811113914d603b` — the registry-realignment bookkeeping; its `configure.json` is byte-identical to the realignment beneath it, `73747ad` ("Retire the defect-era qemu CFI declarations from the registry"), which retires the declaration layer of `92f7deb` (the 25 armed-qemu declarations), `216da4ee` (the 262 allocator-abort pair) and `eb19132` (the open-ended residue restatement) plus the four `1aa6928`-era sweep-row 30 predictions — 34 entries across 31 records, each proven undelivered across the eleven 2026-11-22 stamps after the healed qemu falsified the defect-era predictions, and `cfi-return-to-peer-func`'s 30/1 reworded to the class-standard truths; registry-only (corpus keys unchanged, declared-30 delivery 12/19 → 12/12), re-graded green at this pin by the evidence-mode gate (`tmp/verification/2026-11-23-env-bench-realign-gate*`). Beneath it, the correctness batch `9645e57` ("Fix five correctness deferrals: sentinel UB, dangling requires, stale declarations, redzone publication") and its adjudication amendment `eb19132` ("Declare the armed-qemu peer-func outcome structural; open the residue set"). The batch restores four `int rv = 1;` sentinels and eight dangling require references, replaces `acc-check-IBT`'s impossible 290 with the observed 99, declares `mts-write-after-free-stack`'s residue space, and makes the redzone calibration publish the matched alignment distance (`rewrite_temp_file` plus the case's match-arm rewrite) — whose behavioural evidence is this repository's 2026-11-20 re-stamp, where the published values certified unchanged on this host. The amendment retracts the qemu-side claim on `cfi-return-to-peer-func` — on qemu the g1 calibration is itself caught and publishes nothing, so the case exits 1 before staging its attack and the prior 30 was an accidental exit-path fault of the old layout (30 stays scoped to the NEMU lane, where the calibration publishes; the qemu-vs-NEMU divergence record stands) — and restates the residue set open-ended, with 120 joining 136/200/248 (a restatement the `73747ad` realignment retired). Beneath them, `92f7deb` is bench cycle 4's registry amendment, "Declare the armed CFI class's observed qemu outcomes in the registry": 25 `expect-results` declarations record what the armed RISC-V ISA-CFI class does under qemu (the calibration chain's SEGV_CPERR exit 30, the corruption families' diagnostic deaths, the rows that collapse to a declared not-demonstrated code), each stated as a qemu-platform observation, never as CFI delivery, with the qemu-vs-NEMU divergence left under adjudication. That delta is registry-only (its plan-archive files ride along): no scheduler, test or source change, so the scheduler's collapse rule leaves every lane's recorded code identical to `182652b`'s. Beneath it, `182652b` is bench cycle 3's class-gap commit: `216da4ee` fixed the CFI-class stack-offset calibration and declared the armed class's allocator aborts, `182652b` anchored that calibration at the call's return site (`lpad 0` plus 4-byte label alignment defeats a label-address scan), and its parent `2aaf895` fixed the Zicfiss self-arm lock argument (the RISC-V `PR_LOCK_SHADOW_STACK_STATUS` takes `0`). Beneath them `cbe3bf9` made the benchmark a portable core: the embedded venue (`platform/riscv64-nemu-linux/`) is gone (this repository stages every system lane's corpus itself and carries the NEMU venue package), and the CHERI/Morello build skips are declared in the tracked registry, whose `skip` rows name the arch token a record does not build on and its cause (the Morello build bakes a distinct token, so its rows cannot collide with the healthy aarch64 lanes). Every executable lane carries stamps on the current pin chain (the 2026-11-20 re-stamp, the riscv64 family re-stamped 2026-11-22 at the healed qemu; the 2026-11-23 evidence-mode gate re-graded the then-nine lanes against the realigned registry, the registry-only deltas between their recorded pins and this one being the gate's audited `accepted_deltas`); the two CHERI lanes kept their previous-pin stamps and were excluded from the pin-uniform comparison by design at that pin (superseded 2026-11-25: the eleven-lane re-stamp at the pin above graded both CHERI lanes into the pin-uniform gate). The 2026-11-26 granular-CFI cycle added the four per-condition riscv64 lanes (see the lane bullets), stamped at this pin |
| NEMU | `../NEMU` @ `6e95564128c3728b551f648a776b12c0c2dd8fb5` — the workspace checkout; `NEMU_DIR`/`NEMU_BIN` are a relative-default pair, and the binary's sha256 is recorded and compared run-to-run, **not** pinned. Since 2026-12-09 both venue pins sit at this ONE upstream source commit — the merge that landed PR #1211 (Zicfiss; Zicfilp was already upstream) — with the plain/CFI split per defconfig build (`riscv64-xs_defconfig` here); stamps predating the 2026-12-09 interpreter re-pin honestly record the old pins (`ae1ec3cd…` plain, `668eb688…` CFI) |
| NEMU-cfi | `../NEMU-cfi` @ `6e95564128c3728b551f648a776b12c0c2dd8fb5` — the same upstream source commit as the plain pin (the merge that landed PR #1211); the CFI-verified split is the defconfig, `riscv64-xs-cfi_defconfig` (corner-for-corner validated by the workspace's CFI research cycles and the 2026-12-09 probe gate at the merge) — the `riscv64-nemu-cfi` lane's interpreter; `NEMU_CFI_DIR`/`NEMU_CFI_BIN` are a relative-default pair and the binary's sha256 **is** pinned (`NEMU_CFI_BIN_SHA256`) |
| NEMU venue inputs | workload-builder `b7c321dec6ad6f4c78abcaefc722b59b4043503c`, OpenSBI `cbf9f6734dd85a982c63e3cb5db7ffe09da839ca`, LibCheckpointAlpha `5169da768d18f4682a489eaabe7c071df6d6ef88` — the absorbed image builder's upstream sources, one pin per input in `env.sh` |
| riscv64 toolchain | `riscv64-linux-gnu-{g++-13,gcc-13,as,objdump}` (Ubuntu gcc-13 cross 13.4.0) — the plain lanes |
| riscv64 CFI toolchain | `riscv64-unknown-linux-gnu-{gcc,g++,as,objdump}` (GCC 16.1.0, `RISCV64_GNU_PREFIX=../riscv/bin/…`) — the guest kernel, every CFI condition's corpus (`zicfiss` armed glibc, `zicfilp` musl LP, `both` musl both-edges) and the LP probe; the GCC source tree for the musl-CFI staging is pinned separately as `GCC_TOOLCHAIN_SRC=../riscv-gnu-toolchain/gcc` (its `gcc/BASE-VER` must equal the cross g++'s reported version) |
| musl-CFI staging | musl `1.2.6` (`MUSL_URL`, sha256 `MUSL_SHA256`, CVE dispositions in the bench Makefile's class block) staged env-side by `scripts/riscv64/stage_musl_cfi.sh` into `build/musl-cfi/` (sysroot + musl-targeted libstdc++/libgcc + the marked crtstuff set, all carrying the class's instrumentation); `MUSL_CFI_BUILD_TIMEOUT=1800` bounds the standalone build (the corrected recipe's cold run measured 508 s, 2026-12-05); the musl-backed deploy legs (=both and =zicfilp) `--verify` the layout and never build (=zicfiss never touches the staging) |
| musl boot memory | `QEMU_MEM_RISCV64_MUSL_CFI=1024` (MB; the qemu musl-backed lanes' (`both`, `zicfilp`) `-m` — the static musl corpus is ~262 MiB against the plain lanes' 256 MiB pin) and `NEMU_VENUE_MUSL_CFI_MEM_SIZE=0x40000000` (the venue musl-backed lanes' guest-RAM DTS node, patched in place through the dtc interposer; NEMU itself models ~8 TB, the node is the only cap; the non-musl venue lanes — plain and =zicfiss — assert the unpatched 128 MiB node; renamed from the `*_ZICFILP_*` pins 2026-12-07 when the both condition joined the raise) — both fit asserts bound `2×corpus + kernel` against 7/8 of the memory |
| aarch64 toolchain / sysroot | `aarch64-linux-gnu-{g++-13,gcc-13,as,objdump}`, `/usr/aarch64-linux-gnu` |
| QEMU (riscv64 system lanes) | source-built **11.1.3** — `QEMU_PIN_VERSION_RISCV64=11.1.3`, `QEMU_SYSTEM_RISCV64=build/qemu-11.1.3/build/qemu-system-riscv64`. Built once from the release tarball (sha256-pinned in `env.sh`'s provenance comment) with `--enable-virtfs --enable-attr` (virtfs/9p is a hard requirement of the lanes' result extraction — see Prerequisites). The binary's sha256 is recorded per stamp (the stamp's `# emulator` section) and compared run-to-run, **not** pinned — build paths embed. Why source-built: QEMU ≤11.1.0's RISC-V translator poisons the translation block's `pc_save` on every *successful* `sspopchk` under CF_PCREL (upstream #4118, fixed by `6187f92`, first carried by 11.1.1), and the distro 10.2.1 package can never receive the fix — the defect produced the entire qemu-side half of the armed class's qemu↔NEMU divergence (see *Known caveats*). Why the split: the defect is riscv-translator-only, so `qemu-aarch64` is untouched and the aarch64 family stays on the distro binary |
| QEMU (aarch64 family) | distro 10.2.1 (`qemu-aarch64` via the qemu-user packages; `QEMU_PIN_VERSION`) — unchanged by the riscv64 pin split |
| QEMU CPU models | riscv64 `rva23s64` (`-M virt`, 256 MiB — the musl-backed lanes boot 1024 MiB per the musl boot memory pin above — the built `build/riscv64/fw_jump.bin`); the riscv64 CFI conditions compose from `QEMU_CPU_RISCV64_CFI_BASE=rva23s64` plus one `,<token>=on` per `CFI_EXTENSIONS` token in carrier order — `zicfiss` → `rva23s64,zicfiss=on`, `zicfilp` → `rva23s64,zicfilp=on`, both → `rva23s64,zicfiss=on,zicfilp=on` (byte-identical to the bare pin it replaced; RVA23 does not include the CFI extensions, and QEMU only advertises them as opt-in properties — measured: the base profile emits a guest DT with zero `zicfiss`/`zicfilp` hits, the property form two); the aarch64 `pa`, `bti` and `mte` lanes each request `QEMU_CPU=max` (under three per-lane names in `env.sh`) — the venue's default model **plus** PAuth (`max` is *not* the default: left unset, this `qemu-aarch64` behaves as `max,pauth=off`, byte-identical HWCAP). The `pa` request is load-bearing (its `retaa` epilogue SIGILLs without FEAT_PAuth) and so is the `bti` request at this pin (the bti class's `-march=armv8.5-a` implies PAuth, and the bench's `STRIP_PAC()` compiles to `xpaci`, which traps without FEAT_PAuth) — see *Known caveats* |
| riscv64 firmware | OpenSBI v1.9 `cbf9f6734dd85a982c63e3cb5db7ffe09da839ca`, built as a generic `fw_jump` into `build/riscv64/fw_jump.bin` and booted by both riscv64 lanes — it advertises the SBI FWFT LANDING_PAD + SHADOW_STACK features user-mode CFI needs, which QEMU's bundled firmware does not |
| guest kernel | Linux 7.3.4 (kernel.org tarball, sha256-verified) — the 7.x line is the first with `CONFIG_RISCV_USER_CFI`; one lane-agnostic config serves every qemu/venue riscv64 lane (each venue lane builds its own per-lane Image from the shared tarball and config) |
| busybox | 1.36.1 (static, sha256-verified) |
| cheribuild | `db2f0360381e5fa2d50379e92ad119bb98db25c4` |
| CHERI QEMU | `CHERI-Alliance/qemu` @ `32bf55e2965dcdcfb0139d209e7a7b9dd1314583` — targets `riscv64xcheri-softmmu,morello-softmmu` (QEMU 7.2.0) |
| CheriBSD | `CTSRD-CHERI/cheribsd` (commit pinned in `env.sh`) — purecap `riscv64` and `morello` disk images, each sha256-pinned |
| CHERI boot firmware | riscv64: `CTSRD-CHERI/riscv-pk` @ `0cb596cf6e49c0014256300b614c5cd30cb90d57` → `bbl-riscv64cheri-virt-fw_jump.bin`; Morello: `edk2-aarch64-code.fd` |
| CHERI CPU pins | riscv64 `rv64,sstc=off` (Sstc workaround — the pinned riscv-pk firmware never sets `menvcfg.STCE`); Morello `morello`, `virt,gic-version=3` |
| CHERI sysroots | `CHERI_SYSROOT_RISCV64`, `CHERI_SYSROOT_MORELLO` — purecap, under two different SDK roots |
| reproducibility | `KBUILD_BUILD_TIMESTAMP/USER/HOST`, `SOURCE_DATE_EPOCH` (unset for the CheriBSD legs); the riscv64 and riscv64-nemu images are byte-reproducible (identity pins, normalized staging, `cpio --reproducible`, and the venue's fixed build timestamp) |
| timeouts | lane run 3600 s, lane deploy 7200 s; CHERI emulator/image legs 86400 s (`CHERI_BUILD_TIMEOUT`); standalone musl-CFI staging 1800 s (`MUSL_CFI_BUILD_TIMEOUT` — the musl-backed deploy legs never build, they `--verify`) |

The riscv64 image is byte-reproducible: the kernel/busybox builds carry the
identity pins above, the rootfs staging normalizes mtimes and sorts entries with
`LC_ALL=C`, the archive is written device-independent (`cpio --reproducible`, so
inode and device numbers stay out of the newc headers — without it a clean
re-stage leaks fresh `st_ino` values and the bytes differ), and the fetches
verify their sha256 before use.

## Trust boundary

The corpus consists of deliberately-attacking binaries built from the pinned
bench: trusted code from a trusted source, but **adversarial by design**. The
host-run lanes (x86_64, aarch64) execute them **unsandboxed with the invoking
user's privileges — deliberately, and only on this workstation**; the
virtual-machine lanes (riscv64, cheri_riscv64, aarch64-morello) are isolated by
their disposable qemu guests, each booted `-snapshot` from its pinned image. The
riscv64-nemu lane sits between the two models: no corpus instruction ever
executes as a host process — every one is interpreted by the pinned NEMU — and
the guest's devices are NEMU's own models over the image the deploy assembles
under `build/`, so its host surface is the NEMU binary and those build files
rather than the corpus. Do not repoint a host lane at an untrusted registry or
corpus without adding isolation first.

## Known caveats

- **The riscv64-nemu lane runs the full tracked registry** (251 records; the
  newest stamps recorded at `615f653`). Its newest stamps are the four 2026-12-09 sweep stamps
  (plain `20261209T090411Z`, `both` `20261209T091218Z`, `zicfiss`
  `20261209T091810Z`, `zicfilp` `20261209T092543Z`) at bench `615f653` with
  the `6e95564` interpreters — full corpus runs that supersede the same-day
  interpreter-repin boot smokes (those boot smokes were record-for-record
  identical to their predecessors, 0/246 moved on each lane — a measurement
  dated to the `2dbff87` pin — and were honestly marked as working evidence,
  never the PR-cited stamp set). The predecessor-era newest stamps recorded
  the per-class pins detailed in the *Pins* table's bench row (armed-class
  stamps at `b3ccaf1` re-graded green at `2dbff87` via the registry-only-delta
  evidence mode, the venue pairs record-identical with `divergences` empty;
  plain and LP-class stamps 90ce6db-era) — dated history since the sweep —
  and on each stamp's recorded pin every record
  classifies `clean` or `declared` — the case-delivery rows the previous pin
  left outside the registry's `expect-results` are declared at the source
  (the bench declares the crash-code classes the two riscv64 venues produce),
  so the comparison gate carries no out-of-expect row for either riscv64
  venue. The two venues agree with each other record for record and diverge
  from the `x86_64` reference where the platforms genuinely differ; the
  divergence matrix is in the lane-comparison snapshot (see *Comparing
  lanes*). Results are extracted by parsing the guest console, so every
  non-timeout stamp carries console evidence as `boot.log` — the run dir's own
  log when one was created, else the lane's platform log copied under that
  name; a run whose completeness gate fails publishes `boot.log` +
  `versions.txt` only, and a timeout publishes nothing.
- **Stamps carry host-local absolute paths.** This lane's `versions.txt`
  `nemu-bin:` line (the binary's `realpath`), the copied metas'
  `nemu_bin.path` / `image.path` / `kernel_image.path`, and the riscv64
  family's `kernel:` line
  name this workstation's directories — scrub a
  stamp before sharing it off the machine.
- **This repository has no permanent test suite.** There is no test catalog and
  no CI gate: the lanes' verification lives in the machine-local plan scripts
  under `tmp/verification/` (step verifiers, acceptance and negative drivers)
  and in the lane runs' own stamps, all uncommitted by design.
- **The riscv64 lane runs the full registry.** Its newest stamps are the
  2026-12-09 sweep stamps at bench `615f653` — see the *Pins* bench row's
  `615f653` paragraph (the pins-uniform sweep); the predecessor-era mixed-pin
  record (plain/LP stamps 90ce6db-era, armed-class stamps `b3ccaf1`) lives
  beneath it there as dated history, the pin-rename epoch in the *musl boot
  memory* row there.
  The independent-assembly translation is in the pinned bench
  commit, so the tracked registry declares no skips for the riscv64 token and
  the corpus stages every unit the registry enumerates — the deployed
  `manifest.json`'s `units` list is the measure-on-demand record, and the
  staging log names the runner's own skip census. On the armed-class stamps
  every record classifies `clean` or `declared` —
  the case-delivery verdicts the previous pin left outside the registry's
  `expect-results` are declared at the source, and the earlier expectation gap
  delivers its declared value under the exit-code contract. The opcode-extraction
  fix stays lane-confirmed: `acc-read-func` exits 0 (before the sweep it
  exited 1 — the extractor matched the translated `assembly_helper` symbol and
  wrote an empty side file), and `mss-write-by-stack-pointer` is declared in
  the registry's `expect-results`.
- **The two lane deviations recorded at the pre-uniform pin are closed.**
  (Measured at `74195c43`, the pin before the `a09f570`/`f4c916a` bumps.) Both
  were bench-side defects in the opcode-extraction path (deferrals
  `cheri-riscv64-opcode-extraction-deploy-abort` and
  `aarch64-func-opcode-extraction-host-objdump`), fixed in the pinned bench: the
  `cheri_riscv64` lane deploys and stamps (its corpus build routes the
  extraction through the SDK's own CHERI `riscv64cheri-objdump`), and the four
  aarch64 host lanes' `acc-read-func` exits 0 — it was recorded not-built
  (`1025`) at the earlier pin — with the extraction tool and the shim's
  bare-`objdump` PATH entry both named in each lane's run log. The fresh
  stamps (most recently the 2026-11-24 uniform re-stamp, see *Pins*) re-confirm it on every
  host lane: `acc-read-func` delivers its declared result in each.
- **The CHERI lanes run the strict corpus at the pinned bench registry.**
  Both boot their pins and run the corpus end-to-end over virtio-9p; the
  2026-11-25 eleven-lane re-stamp moved them to the then-current pin
  (`0eb79b6`) together with
  the nine established lanes, and they join the comparison through
  the gate's explicit `--lanes` argument at their recorded pins (the
  comparison tool's default lane
  set still names seven — variant and CHERI lanes join by argument;
  their `0eb79b6`-era stamps were re-stamped at `615f653` by the 2026-12-09
  sweep — see the *Pins* bench
  row's `615f653` paragraph). The
  independent-assembly translation is in the pinned bench, so the corpus builds
  under strict mode — no `disable_independent_assembly`, no `--bring-up`. The
  remaining not-run records are CHERI-platform build failures declared in the
  tracked registry's `skip` rows with a reason (`mss-write-by-stack-pointer`
  on `cheri_riscv64`; `cfi-call-mid-func` on `aarch64-morello` — the falsified
  `acc-get-frame-size` skip row was retired at `0eb79b6`, and the record
  now runs, delivering clean 0 on both CHERI lanes). Verdicts outside the
  registry's `expect-results` are recorded as handoff rows for the bench, never
  skipped: the one such row these stamps produced — `cfi-return-without-call` =
  260 on `aarch64-morello`, reproduced from the Oct-24 stamp and held by the
  2026-10-25 intent check for exactly this guest-side observation — is declared
  as of pin `8d07b2a` (declared 2026-11-26; the CHERI stamps' recorded chain
  still leads to it): 260 is Morello's own rendering
  of the pushed-out-frame return family, a platform-scoped diagnostic rather
  than a CFI delivery, so the row grades in the declared column and the
  eleven-lane gate carries zero findings (the Oct-24-era `cheri_riscv64`
  `cfi-call-mid-func` = 50 delivery defect is gone at the lanes' recorded pin
  (`0eb79b6`): the
  delivery-block fix reaches the CHERI port and the record now delivers clean
  0). The former *declared but hollow* row is no longer hollow:
  `acc-get-frame-size` publishes `frame-size`, and `cfi-return-without-call`
  attacked with the real `-vframe-size` on `cheri_riscv64`, delivering its
  declared 16 (bus error). The `cheri_riscv64` lane's corpus build routes the extraction
  through the SDK's CHERI objdump (see the closed-deviations caveat above).
  `scripts/cheri/dialect_probe.sh` remains available and still records
  the raw dialect probe into `results/cheri/probe-<date>.json`.
- **The two CHERI lanes do not boot the same way, on purpose.** riscv64 loads
  `bbl-riscv64cheri-virt-fw_jump.bin` into M-mode and jumps to an external
  `-kernel` (the firmware, the kernel and the `rv64,sstc=off` CPU pin are all
  load-bearing — without the pin the guest panics at clock init); Morello is
  UEFI (`edk2-aarch64-code.fd`) and `loader(8)` reads the kernel from the disk
  image — it takes **no** `-kernel`. Do not "simplify" riscv64 to a disk-only
  boot: that path has no transition that can succeed.
- **The riscv64 CPU model is an RVA23 profile, not `rv64`.** The apt cross
  toolchain's glibc is built to the **RVA23U64** profile: its `crt1.o` and
  `libc.so.6` carry that `Tag_RISCV_arch`, and the linker unions input tags —
  so *every* executable this toolchain links declares RVA23U64, whatever
  `-march` the bench compiles with. A narrower qemu model (e.g. `rv64`, the
  lane's original pin) would be a latent illegal-instruction inside the guest's
  own libc. The lane therefore pins `-cpu rva23s64` (the named
  Linux-capable RVA23 profile model, present at both the distro 10.2.1 and
  the source-built 11.1.3 qemu), and the deploy asserts both that pin and that
  no staged ELF's tag exceeds the toolchain's own `crt1.o` baseline.
  The same argument applies to the **guest kernel**: it must support userspace
  vector (RISC-V V landed in Linux 6.5 — the original 6.1.83 pin had no
  `CONFIG_RISCV_ISA_V` and trapped the first `vsetivli` with signal 4), and it
  must *default* vector on (`CONFIG_RISCV_ISA_V_DEFAULT_ENABLE=y` — the kernel
  backs `abi/riscv_v_default_allow` with `IS_ENABLED(…)`), because Ubuntu's
  glibc never issues the V prctl itself. The lane pins 7.3.4 (the 7.x line is
  the first with `CONFIG_RISCV_USER_CFI`) and its kernel fragment forces the
  vector symbols plus the user-CFI symbol.
- **The NEMU / XiangShan venue has its own lane, not a riscv64-lane boot.** The
  riscv64 lane's image is qemu-virt-only by decision, not NEMU-bootable; the NEMU
  route is `riscv64-nemu`, which builds its own image through the absorbed
  venue package under `scripts/riscv64_nemu/venue/`.
- **Every aarch64-family stamp before 2026-10-25 is a non-execution record.**
  `env.sh` used to export `QEMU_VERSION`, and this venue's `qemu-aarch64` reads
  that name itself: for any value it printed its version banner and exited 0
  *before* parsing `-cpu` and before loading a guest. Every case of every stamp
  from 2026-10-13 to 2026-10-24 — all four variants — therefore "ran" as a
  banner print and the scheduler recorded `0` for all of them; those stamps
  carry **no test information** and are not a baseline to compare against. The
  version pin is renamed (`QEMU_PIN_VERSION`) and no longer exported, and the
  deploy smoke now asserts the guest loader's own output instead of an exit
  code, so a zero-execution route fails the deploy rather than publishing a
  stamp. The three variant lanes (`pa`, `bti`, `mte`) each pin a CPU request
  under their own name in `env.sh` (see *Pins*), and the plain lane clears an
  ambient `QEMU_CPU` rather than inheriting one; both scripts drop an
  inherited `QEMU_VERSION`, so the request a stamp records is the one that
  executed. The family's first real executions are the `f4c916a`-era stamps;
  the current evidence base is the 2026-11-24 uniform re-stamp (see *Pins*).
- **The `mte` variant really exercises MTE now.** The old request was spelled
  `max,mte=on`, which this venue rejects outright (`can't apply global
  max-arm-cpu.mte=on: Property 'max-arm-cpu.mte' not found`) and which therefore
  never reached a guest; the request is now `max`, the venue's default model
  **plus** PAuth. Under it the guest reports `HWCAP2_MTE`, a tag check on a
  `PROT_MTE` mapping faults synchronously with `si_code 9` (the
  `RT_SICODE_MTESERR`-class predicate), and the lane's `-fsanitize=hwaddress`
  build aborts with the HWASan runtime's `99` on the tag-touching cases — the
  `aarch64-mte` stamps are the only aarch64 stamps that carry that class. The
  lane's deploy smoke executes the same build class under the request and
  asserts the program's own line — deliberately not a clean exit, because
  qemu-user cannot run the runtime's LeakSanitizer leg and it aborts with `99`
  after the line. A
  tagged `si_addr` is observable as well; on this emulator the tag comes back
  whether or not `SA_EXPOSE_TAGBITS` is installed, which the rider records
  rather than assuming the flag is what exposes it.
- **The `pa` variant's CPU request is what makes it executable at all.** The
  lane builds the corpus with `-march=armv8.3-a+pauth -mbranch-protection=pac-ret`,
  so its function epilogues carry `retaa` — a real instruction, not a hint-space
  NOP like BTI's — and the venue's default model has no FEAT_PAuth. Before the
  request was pinned, that class dominated the lane's first really-executing
  stamp (dated snapshot, 2026-10-25: `256+4` = SIGILL on 226 of 246 records);
  with `QEMU_CPU=max` pinned it is gone. The calibration limitation the
  request's arrival exposed is also closed at this pin: the bench's RA-offset
  producers now derive and store a real offset under PAC-ret (recorded in the
  stamp's `variables.json` as the stack-offset values), the ten return-hijack
  records that used to deliver the shared precondition `1` execute their
  measurement, and `cfi-return-without-call`'s PAuth fault class is declared at
  the source — a stamp whose `variables.json` lacks the offsets, or whose ten
  records read the shared guard again, is evidence of a regression, not of the
  limitation. The deploy smoke executes
  a PAC-ret probe under the lane's request, so a request this venue cannot
  honour fails the deploy instead of poisoning the stamp.
- **The `bti` variant needs the same request, for a different reason.** BTI
  hints themselves execute as NOPs on a model without FEAT_BTI — but the bti
  class builds with `-march=armv8.5-a`, which implies PAuth, and the bench's
  `STRIP_PAC()` compiles to `xpaci` under it: on a PAuth-less model that
  instruction traps, and the return-hijack records that call it die with SIGILL
  before they measure anything. The first uniform-pin stamp caught exactly that
  (a handful of return-hijack rows at `260` that every earlier bti stamp scored
  `0`); the lane now pins `QEMU_CPU=max` like its sibling variants and its
  deploy smoke builds an `xpaci`-bearing binary and requires it to execute —
  the built binary's opcode census must find `xpaci`, so the leg cannot pass
  vacuously. A bti stamp carrying SIGILL-class results on its return-hijack
  records is an execution-venue failure, never a defence observation.
- **The bench-pin record is pins-uniform again (2026-12-09).** Every lane's
  newest stamp is a `615f653` stamp — the corpus-units sweep re-stamped all
  fifteen corpus-carrying lanes in one cycle (see the *Pins* bench row's
  `615f653` paragraph). The per-class record the CFI split created
  (2026-12-06/07) is dated history: the armed-class stamps then carried
  `b3ccaf1` and were re-graded at `2dbff87` in the
  registry-only-delta evidence mode (both venue pairs green, zero findings,
  `divergences` empty); the plain and LP stamps recorded `90ce6db` and were
  refused at `2dbff87` by the split's source delta — their grading retained
  from the `aea30d4` re-grade, the refusal evidenced by the 2026-12-07
  cycle's probe; the host and CHERI lanes recorded `0eb79b6`-era pins,
  untouched by the CFI-condition-scoped deltas until the sweep. The
  pin-uniform form this bullet once
  carried describes the 2026-11-25 state: that re-stamp moved all eleven
  then-executable lanes to `0eb79b6` in one cycle (the
  2026-11-24 cycle did the same for the
  nine then-executable lanes at `83bb545`; the 2026-11-19, 2026-11-20 and
  2026-11-22 cycles
  did the same for the pins before it); the comparison gate names all eleven
  by explicit `--lanes` and graded green except its single pre-declared
  finding (the morello-260 row, declared bench-side at `8d07b2a` — see the
  CHERI caveat above). The 2026-11-26 cycle pinned that declaration: the
  stamps kept their recorded pins, and the gate re-graded all eleven against
  the new registry in the registry-only-delta evidence mode
  (`compare_lanes.py --registry-pin` — the accepted delta names
  `configure.json` and plan archives only), grading green with zero
  findings. The earliest cycles relocated each lane's
  older stamps under `results/<lane>/retired-<pin>/`; the re-stamps since
  2026-11-19 have left
  the previous stamps in place beside the new ones, so the newest stamp per lane
  is the latest re-stamp's stamp (recorded at its own pin) and the older ones
  stay as run-to-run evidence (the
  re-stamp's own R1 delta check against the previous stamps is what identified
  the wild-death jitter record below; a stale-pin `riscv64-cfi` residue from
  the 2026-11-18 cycle corroborated it). Every statement in this file measured
  "at `f4c916a`", "`47d6f9d`" or the pins between has been re-derived or is
  explicitly dated to
  those eras; the lane-comparison snapshot is the measure-on-demand record of
  how the lanes classify at the current pin.
- **The armed class's qemu-side profile was a QEMU translator defect and is
  healed at the 2026-11-22 pin.** Every corpus
  binary of the CFI class arms a shadow stack at startup, so the armed lanes
  legitimately move records outside their plain-lane declared sets. The qemu
  variant's defect-era profile — calibrators caught with 30, backward-edge
  rows stuck at their not-demonstrated codes, the wild-death families
  (260/267/262/216/192/184/136) — is adjudicated (2026-11-22,
  `tmp/research/nemu-divergence-adjudication-2026-11-20.md`) as artifacts of
  QEMU ≤11.1.0's RISC-V translator defect (`trans_sspopchk` skipping the
  PC-sync on the success path under CF_PCREL; upstream #4118, fixed by
  `6187f92`): a successful sspopchk left the translation block's `pc_save`
  stale and derailed every later PC-relative target, so benign calibration
  chains were genuinely caught and corrupted control flow died wild before any
  epilogue check ran. The source-built 11.1.3 (Pins → QEMU) carries the fix,
  and the healed restamp reproduced the adjudicated prediction
  record-for-record: the calibration publishes the same stack values the NEMU
  variant publishes, the declared-30 backward-edge rows deliver on the rows
  whose attacks stage, the wild-death rows complete benignly, and the armed
  lanes' recorded codes became identical (next bullet). The defect-era qemu
  declarations the bench registry carried (`92f7deb`/`eb19132`) were retired
  at the realignment `73747ad` — each proven undelivered across the eleven
  2026-11-22 stamps — and the set re-graded green at the then-current pin
  (`04f880b`) by the
  evidence-mode gate (`tmp/verification/2026-11-23-env-bench-realign-gate*`):
  every removed declaration named a code the healed qemu no longer delivers,
  no delivered code lost its declaration, and the armed lanes' recorded codes
  stayed identical. The `mts-write-after-free-stack` open-ended residue
  allowance retired with them — the wild-return path was the defect's
  derailment; a raw residue value a future run brings home re-enters by
  routine bench amendment, recorded, never a stop. The env-side arming chain itself is
  green on both lanes: platform advertisement, OpenSBI v1.9 FWFT, kernel
  `CONFIG_RISCV_USER_CFI`, the self-arm blob's lock and `ssrdp` readback, and the
  GCC 16 corpus all verify. Compare the armed lanes against each other and
  against their plain counterparts, never as a pass/fail gate against the
  default-lane baseline.
- **Recorded codes are not universally stable run-to-run.** One record
  remains a measured mover: the aarch64 `pa` lane's
  `cfi-return-to-instruction-in-stack`, which delivered the registry's PAuth
  rejection code at one stamp and its generic illegal-call code at the next —
  both codes are declared for the record, so the gate scores it `declared`
  either way, but a code-identity comparison against an older stamp can flag
  it. The 2026-11-20 re-stamp fixed that record's baseline on the PAuth
  rejection (19): every stamp except the 2026-11-19 one carries it — the four
  `eb19132`-pin runs of that cycle and every re-stamp since — with identical
  calibration inputs, and
  the one generic-exception stamp is adjudicated the one-off draw (the aarch64
  lanes pin no ASLR). The qemu armed variant's `mts-write-after-free-stack` —
  the second mover this bullet used to carry — retired at the realignment
  `73747ad`: the wild-return path was the defect's derailment and the healed
  pin lands a benign completion, so a raw residue value a future run brings
  home re-enters by routine bench amendment, recorded, never a stop. The
  scheduler's collapse rule cannot absorb this: a mover is a single-run
  record whose value comes from the death path itself, not from a
  chosen observation. Compare stamps on the gate's classification (per-record
  `clean`/`declared`/out-of-expect), not on raw code equality. The armed
  lanes' `cfi-return-to-parent-non-call-site-by-vfunc` is the second
  exception-class record, carved 2026-11-27 on a measured mechanism: its
  recorded value stepped 1 → 0 at the bench-pin boundary `0eb79b6` →
  `8d07b2a5` — an epoch-level runtime-manifestation step, not jitter (a
  second independent run at the same pin reproduces 0; every pre-boundary
  armed stamp across eight pins reads 1) and not a code change (the executing
  bytes — the vfunc unit, the cross scheduler, `libcfi.so` — are
  sha256-identical across both pins and the bench delta is registry-only).
  The old epoch's payload sizes 1–3 exited 30 (an undeclared BCFI
  shadow-stack catch) and collapsed to the declared 1; the new epoch's size 1
  dies with the declared raw SIGSEGV 267 and size 2 completes. The record's
  own registry comment declares it structurally loose in lane mode (a
  collapse-rule record, the same family as the carve-out above), and
  shadow-stack enforcement stayed intact across the step (the code-30 record
  set unchanged).
- **`riscv64-cfi` and `riscv64-nemu-cfi` stage byte-identical corpus binaries
  and, since the healed 2026-11-22 pin, record identical codes.** The
  defect-era divergence — the qemu variant trapping records the NEMU variant
  completed benignly — is closed: the workspace's adjudication
  (`tmp/research/nemu-divergence-adjudication-2026-11-20.md`) pinned it on the
  QEMU translator defect above (NEMU conformant; the qemu side healed by the
  11.1.3 upgrade), and the healed stamps are record-for-record identical
  across the two lanes. Any future divergence between the two armed lanes is
  a measurement worth investigating, not a lane failure.
- **The zicfilp condition's 2026-11-27 identity was a pre-LP fact.** Measured
  2026-11-27, the zicfilp-only condition ran the plain class and was
  record-identical to its plain lane — a zicfilp-only advertisement does not
  move plain-class records (the measured 2026-11-17 boot panic is scoped to
  an advertisement naming `zicfiss` in front of an interpreter without the
  `ssp` CSR). With the LP-enabled class (2026-11-29) the condition became a
  new measurement surface on both venues. The 2026-11-29 LP rows are now
  **artifact-era records**: their 31 (`FCFI`) delivery on most records was
  later measured (2026-12-05, bench handover + researcher verification +
  the mega-audit's corpus-level correction) as one exit-path artifact — the
  staging shipped no marked crt startfiles and built its own libgcc
  archives without the class flags, so every LP link pulled the toolchain's
  unmarked `crtbeginT.o` and linked the staging's own class-unflagged
  `libgcc.a`, whose `.fini_array` hooks (`__do_global_dtors_aux` and
  `release_registered_frames` — the walker's first call: musl iterates the
  array in reverse) die `SEGV_CPERR` post-arming on every process that
  reaches exit. Those stamps stay in place under `results/` as
  epoch-accurate observations of that era — their `versions.txt` carries no
  `musl-cfi-pinset:` line, which is the era mark. The 2026-12-05 cycle
  fixed the staging (the marked crtstuff set plus the class-built libgcc,
  both asserted `lpad`-entry by the staging itself) and re-stamped the two
  LP lanes at the unchanged pin: the exit-path artifact is closed (the
  corpus-wide array check enumerates every `.init_array`/`.fini_array`
  entry with zero exceptions), and the true measurement carries no `31` and
  no `21` anywhere — most records exit cleanly; the instruction-injection
  family faults `ACCERR` at the non-executable mapping before the
  landing-pad check (the LP compiler prefixes every address-taken label, so
  the mid-func/wrong-func case targets are landing pads themselves — no
  enforcement gap; those records read 0 on every other lane too); and the
  musl allocator renders its allocator-abort records `267` where the
  glibc/jemalloc lanes record the declared `262`. The full enumeration was
  consumed by the Phase-2 bench amendment at `aea30d4` (2026-12-05): the 228
  stale `"31"` declarations removed, the true delivery set declared. The
  LP-readiness probe (qemu lane, `lpprobe.out`) measured **GO(FCFI)** at the
  artifact-era LP stamp `20261128T184546Z` and re-measured it at the true LP
  stamp `20261204T182957Z` — the kernel arms landing pads
  via one `PR_SET_CFI(ENABLE|LOCK)` call on a zicfilp-only advertisement and
  enforces them (the uninstrumented probe child dies `SEGV_CPERR`, code
  `0xa`, at its first lpad-less indirect call — glibc's ifunc'd
  `__strlen_vector` — which is the enforcement proof; no record can follow
  the arming call in an uninstrumented process, so the probe's chain
  fingerprint asserts the reachable lines plus the boot.log code, never the
  post-arm records).
- **The LP rows' corpus does not fit the plain lanes' memory pins.** The
  static musl corpus is ~262 MiB of rootfs (147 fully static units; the
  bench gate's STL probe alone measures 1.75 MB), so the musl-backed lanes
  (`zicfilp`, and `both` since the 2026-12-06 split)
  boot raised memory — the qemu lane at `QEMU_MEM_RISCV64_MUSL_CFI=1024` MB,
  the venue lane with its DTS memory node patched in place to
  `NEMU_VENUE_MUSL_CFI_MEM_SIZE=0x40000000` (NEMU models ~8 TB; the node is
  the only cap; the non-musl venue lanes — plain and =zicfiss — assert the
  unpatched 128 MiB node; the pins were renamed from the `*_ZICFILP_*` forms
  when the both condition joined the raise, 2026-12-07).
  Both deploys carry fit asserts bounding `2×corpus + kernel` against 7/8 of
  the memory (the archive stays resident while the kernel unpacks it), and
  the first LP boots observed the guest kernels at 1 GiB with the initramfs
  freed after unpack. The non-riscv64 lanes kept their `0eb79b6`-era stamps
  across that pin (re-graded green at the `8d07b2a` pin on 2026-11-26 via
  the registry-only-delta evidence mode) — every delta since `90ce6db` was
  CFI-condition-scoped (the `lib/posix/signal.cpp` branch and the
  `acc/get-ra-offset.cpp` condition are guarded by the `CSB_CFI_SELF_ARM_*`
  build macros the host and CHERI corpora never define), so their object
  code could not see it; the x86_64/aarch64 object-identity of the sole changed
  `lib/` unit was measured at `0eb79b6` vs `90ce6db` (2026-11-29, the matrix
  re-stamp cycle), and the
  CHERI lanes claimed the same retention by the class-condition argument —
  retention the 2026-12-09 corpus-units sweep ended, those lanes re-stamped
  at `615f653` (the sweep's per-stamp contract gate verified each stamp).
- **`.claude/` is machine-local and ignored wholesale.** Agent-tooling
  configuration in the repo root is machine-local by the 2026-10-24 policy:
  `.gitignore` covers it alongside `build/`, `results/` and `tmp/`. Unlike the
  sibling bench repository, this repo does not track a `.claude/settings.json`.

### Historical note

An old Ubuntu-18 `libmpfr.so.4` workaround for the former RISC-V Linux SDK
toolchain used to live here; it went away with the `riscv-linux-sdk` submodule
removal — the riscv64 lane now uses the distro cross toolchain.