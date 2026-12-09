# CLAUDE.md

Project-level guidance for Claude Code and its subagents working in this repository.

## Purpose

The lane dispatcher that builds and runs the cpu-sec-bench security benchmark on every
supported architecture from one repository: x86_64 (native host processes — the reference
lane), aarch64 (through the kernel's binfmt handler under qemu-aarch64, with pa/bti/mte
variants), riscv64 (a Linux guest under qemu-system-riscv64, on the built OpenSBI
firmware), riscv64-nemu (the absorbed in-repo NEMU venue package — the workspace's
XiangShan NEMU interpreting a Linux guest) — each of those two families also in three
CFI condition variants selected by the valued flag
`enable_riscv64_cfi=<zicfiss|zicfilp|both>` (the bench's RISC-V ISA-CFI dimension,
three build classes: `zicfiss` is the armed glibc class — dynamic, its `.init_array`
entry arms the Zicfiss shadow stack; `both` keeps the bare `-cfi` name and pairs a
both-extension advertisement with the musl both-edges class — its binaries carry
both MOP sets and its composed `.init_array` blob arms the shadow stack and then
landing pads (LPE); `zicfilp` is the LP-enabled static musl class; a condition fixes
the bench build class, the
platform ISA advertisement and, on the venue, the interpreter pairing — every
condition lane pairs with the CFI-verified NEMU checkout, only the plain lane keeps
the plain interpreter; the two musl-backed classes (both and zicfilp) stage against
the env-owned musl-CFI tree, and the qemu zicfilp lane adds the LP-readiness probe) —
and the two CheriBSD lanes,
cheri_riscv64 and aarch64-morello. The benchmark itself lives
in the `benchmark/` submodule, consumed read-only at the commit pinned in `env.sh`.

## Rules

- **One lane at a time.** Every lane entry point that mutates the bench worktree — the
  run and clean paths, the corpus-staging deploy legs, and the x86_64 and aarch64
  `dump` recipes — takes an advisory flock on
  `build/.lane.lock` and fails fast naming the holder. Every lane run, success or
  failure, collects its artifacts into `results/`,
  cleans the submodule and asserts it is clean; a run that hits its timeout (exit 124)
  publishes nothing.
- **All pins live in `env.sh` only.** The Makefile and the scripts never hard-code a pin,
  and this file never restates pin values — README's "Pins" table is the prose copy, kept
  in sync by the hooks below.
- **`benchmark/` is read-only at the pin.** Never edit inside the submodule from this repo:
  bench-side changes land in the bench repo and are consumed here by bumping
  `BENCH_COMMIT` in `env.sh`. Every system lane's corpus is staged by
  `scripts/common/stage_corpus.sh` in a scratch tree (a private copy of the bench tree
  under the lane's `build/` area) by driving the pinned bench runner's corpus mode —
  keying, skip handling and the registry copy are the runner's, never re-derived here;
  the deploy preflight (worktree HEAD equals `BENCH_COMMIT`) and post-assert
  (`git -C benchmark status --short` empty) stay invariants, and any dirt in the
  submodule is a real edit.
- **The host lanes' collectors treat `results.json` and `results.dat` as required,
  parseable artifacts** (absence, emptiness or malformed JSON fails the collection);
  `variables.json` stays optional (a build class may legitimately not produce it).
  Every collector stamps its run's final rc (`run-status: ok|failed (rc=N)`).
- **The aarch64 `run` recipe holds the lane lock across both legs** (prepare and run),
  passing `LANE_LOCK_INHERITED=1`; the scripts honour that marker only when the
  inherited fd verifiably is the held lane lock, and close it before any lane child
  runs. The lock file is opened append-style everywhere, so a contender never wipes
  the holder's name.
- **Never commit generated or machine-local trees.** `build/` and `results/` are
  generated; `tmp/` (plans, reports, verification scripts) and `.claude/`
  (agent-tooling configuration, ignored wholesale by the 2026-10-24 policy) are
  machine-local. All four are gitignored.
- **Deferred issues live as `./tmp/reports/defer-issue-*.json`** — presence means open.
  Record them with `/defer-issue` and retire them through `/update-and-commit`; never
  create or delete a report by hand.

## Structure

```
Makefile                    the dispatcher — `make ARCH=<lane> <target>`
env.sh                      every pin, URL, timeout and root — the single source of truth
scripts/
  common/                   shared machinery: stage_corpus.sh (the one corpus staging
                            path), corpus_manifest.py, compare_lanes.py, shim.sh,
                            version_stamp.sh, fetch.sh (the shared pinned-tarball
                            fetcher), aarch64_makeflags.sh (the one MAKEFLAGS
                            composer)
  aarch64/                  prepare.sh / run.sh — the binfmt lane (+ pa/bti/mte variants)
  riscv64/                  OpenSBI firmware + kernel + busybox + rootfs image builders;
                            run.sh; the musl classes' CFI staging (stage_musl_cfi.sh)
                            and identity gate (assert_class_identity.sh)
  riscv64_nemu/             prepare.sh / run.sh — the NEMU-venue lane around the absorbed
                            venue package venue/ (image builder, boot driver, guest
                            overlay, CFI DTS interposer)
  cheri/                    source staging, toolchain/emulator/image builds,
                            console driver, dialect probe
  cheri_riscv64/  morello/  prepare.sh / run.sh for the two CheriBSD lanes
benchmark/                  cpu-sec-bench submodule — read-only at the env.sh pin
                            (the venue builds in a scratch tree and never writes
                            the tracked registry — see Rules)
plans/                      archived implementation plans (the design record)
build/  results/            generated lane trees and result stamps (gitignored)
tmp/                        machine-local plans/reports/verification (gitignored)
```

## Commands

```bash
make ARCH=<lane> [enable_aarch64_<pa|bti|mte>=yes] [enable_riscv64_cfi=<zicfiss|zicfilp|both|yes>] <deploy|run|clean|dump>
```

- `enable_riscv64_cfi=<zicfiss|zicfilp|both>` selects a CFI condition variant of a
  riscv64-family lane (`=yes` aliases `both`; `riscv64` → `riscv64-cfi`
  [-`zicfiss`|`-zicfilp`], the same triple on `riscv64-nemu`); it is refused on
  every other lane, on any other value, and alongside `enable_riscv64_cheri`. The
  armed conditions (`zicfiss`/`both`) build the corpus with the bench's CFI class
  and the GCC 16 toolchain, and boot a CFI-advertising platform (the qemu CPU
  request composed from `QEMU_CPU_RISCV64_CFI_BASE` + `CFI_EXTENSIONS`; the venue's
  dtc interposer) — the plain lanes keep an advertisement-free platform, because an
  advertisement naming `zicfiss` in front of an interpreter without the `ssp` CSR is
  a boot panic (measured 2026-11-17). The `zicfiss` condition builds the armed
  glibc class (dynamic; its `.init_array` entry arms the Zicfiss shadow stack); the
  two musl-backed conditions (`zicfilp`, `both`) stage the fully static musl corpus
  against the env-owned `build/musl-cfi/`
  tree (`scripts/riscv64/stage_musl_cfi.sh`: deploys verify its pinset contract, a
  standalone leg builds under `MUSL_CFI_BUILD_TIMEOUT`; identity gated by
  `scripts/riscv64/assert_class_identity.sh` — `--expect-musl-lp` for the LP class,
  `--expect-musl-both` for the both class, `--expect-glibc` for the armed glibc
  class, per the condition) — under their condition's advertisement and raised
  guest memory (`QEMU_MEM_RISCV64_MUSL_CFI` on qemu; the venue interposer's
  in-place memory-node patch, gated on the musl-backed conditions), and the qemu
  zicfilp lane plants the LP-readiness probe
  (`scripts/riscv64/guest/lpprobe.c`, verdict line in the stamp's `lpprobe.out`).
- `ARCH` defaults to the host architecture. The host lanes' `run` does everything;
  riscv64 (every condition), riscv64-nemu (every condition) and the CHERI lanes are
  `deploy` first, then `run`.
- Every lane run carries its own `timeout` (`LANE_RUN_TIMEOUT`); the riscv64-nemu lanes
  are the exception — their run legs carry no outer `timeout` and are bounded by the
  lane's own watchdog (`LANE_RUN_TIMEOUT + 120 s`) over the platform's inner NEMU
  timeout (`LANE_RUN_TIMEOUT`). The system lanes'
  deploy legs carry `LANE_DEPLOY_TIMEOUT`, and the CHERI emulator and image builds carry
  `CHERI_BUILD_TIMEOUT` (a cold CHERI deploy is a world build — hours).
- `deploy` re-checks its pinned items and fails fast when one is missing.
- `dump` delegates to the bench's own dump target; the riscv64 lanes (every
  condition), riscv64-nemu (every condition) and both
  CHERI lanes refuse by design — every system lane's corpus is staged corpus-keyed
  (the riscv64 and CHERI binaries live inside their guest images), so there are no
  in-tree `test/<program>` builds to disassemble.

## Architecture

- The Makefile reads the few `env.sh` values its recipes need and dispatches to
  `scripts/<lane>/` (the x86_64 lane is implemented inline in the Makefile). Every
  system lane's deploy stages the corpus through one orchestrator
  (`scripts/common/stage_corpus.sh`), which drives the pinned bench runner's corpus
  mode — the runner owns keying and skip handling, and the staged tree carries the
  bench's tracked `configure.json` verbatim; `scripts/common/corpus_manifest.py`
  verifies the staged set against the tracked registry and writes `manifest.json`.
  The host lanes build only their scheduler and compile the corpus on demand during
  the run. The riscv64-nemu lane stages through the same orchestrator and boots the
  image the absorbed venue package (`scripts/riscv64_nemu/venue/`) assembled; its
  completeness gate compares against the staged verbatim registry. The musl-backed
  conditions (both and zicfilp) stage the static musl class against the env-owned
  `build/musl-cfi/`
  tree and gate its identity through `assert_class_identity.sh` (`--expect-musl-lp`:
  fully static, zicfilp-tagged, lpad-present/sspush-free per unit; `--expect-musl-both`:
  both ISA tags, the aggregated lpad/sspush/sspopchk census) on both venues' deploys,
  and the zicfiss condition's deploy runs the `--expect-glibc` gate (dynamic
  ld-linux, NEEDED present, zicfiss-tagged, the SS census) — the structural half of
  the mislink guard.
- The aarch64 lanes execute the host-built corpus through the kernel's binfmt handler
  under qemu-aarch64; `scripts/common/shim.sh` puts the lane-appropriate tool shim
  (notably the objdump the bench's opcode extraction calls) first on `PATH`.
- The riscv64 lane boots a byte-reproducible guest image under qemu-system-riscv64 and
  extracts results over a virtio-9p share; the CHERI lanes boot pinned CheriBSD images
  (riscv64: bbl firmware plus an external kernel; Morello: UEFI and `loader(8)` — no
  `-kernel`) and hand the corpus in over virtio-9p. The riscv64-nemu lane boots the image
  its deploy assembled under the pinned `../NEMU` interpreter and parses the guest console
  for results (there is no share). Per-lane mechanics: [doc/lanes.html](doc/lanes.html).
- The arming chain of the armed conditions (`zicfiss`/`both`): the platform must
  **advertise** exactly the condition's extension list (the qemu CPU request composed
  from `QEMU_CPU_RISCV64_CFI_BASE` + `CFI_EXTENSIONS`; the venue's `dtc-cfi.sh`
  interposer appends them to the generated DTS in its canonical zicfilp-first order —
  and, gated on the musl-backed conditions (both and zicfilp), rewrites the DTS memory node in
  place for the raised guest memory — and the image builder asserts the
  compiled DTB carries exactly the condition's list and, for plain and =zicfiss, the unpatched
  memory node; the plain lanes assert an advertisement-free DTB), OpenSBI v1.9
  advertises the SBI FWFT LANDING_PAD and
  SHADOW_STACK features, the kernel's `CONFIG_RISCV_USER_CFI` enables the per-thread
  interface, and the corpus self-arms: the armed glibc class's `.init_array` entry
  arms the Zicfiss shadow stack, and the musl both class's composed
  `CSB_CFI_SELF_ARM_BOTH` blob arms the shadow stack and then landing pads via the
  measured `PR_SET_CFI`
  chain over the staged CFI-built static musl libc (the LP class's
  `CSB_CFI_SELF_ARM_LP` blob arms landing pads alone). Each link has a distinct failure
  signature — a code-20 record means the self-arm failed, never a measurement. An
  advertisement naming `zicfiss` in front of an interpreter without the `ssp` CSR
  panics at boot (measured 2026-11-17), which is why the plain lanes keep an
  advertisement-free platform.
- **The lane cleanup clears the parent make's `MAKEFLAGS`.** The venue builds its guest
  scheduler inside the tracked submodule, and a variant recipe's inherited
  `ARCH`/class flag makes the bench Makefile's guard kill a plain `make -C benchmark
  clean`; all three cleanup sites therefore run `env -u MAKEFLAGS -u MFLAGS -u ARCH -u
  enable_riscv64_cfi make -C benchmark clean`, fail the lane on a non-zero rc, and
  assert `benchmark/run-test` is absent — a gitignored RISC-V runner left behind is
  otherwise executed by the next host lane through binfmt.
- Provenance: every stamp's `versions.txt` is the host record (pins, dpkg versions,
  `uname`); on the riscv64 lane the guest-side truth is the guest's own
  `test/sys_info.txt`; the riscv64 family's stamps add the firmware identity and
  the guest-kernel Image sha256 (the `# kernel` section, 2026-12-09 onward — the
  qemu family's `-kernel` input, the NEMU venue's bundled padded Image), the
  NEMU lanes add the interpreter's commit and binary sha256, and the musl-backed
  condition lanes (both and zicfilp) add the staging fingerprint (`musl-cfi-pinset:` —
  the =zicfiss glibc stamps correctly carry none, their corpora never seeing the
  staging; on the LP class its absence marks the
  pre-2026-12-05 artifact-era stamps).
- Trust boundary: the corpus is adversarial by design. The host lanes run it unsandboxed
  with the invoking user's privileges — deliberately, and only on this workstation; the
  VM lanes are isolated by disposable `-snapshot` guests. The riscv64-nemu lane executes
  no corpus instruction as a host process — NEMU interprets every one, and the guest's
  devices are its models over the assembled image, so the host surface is the NEMU binary
  and the lane's build files. Do not repoint a host lane at an untrusted corpus without
  adding isolation first.

## Documentation

- [README.md](README.md) — user-facing reference: prerequisites, per-lane usage, output
  layout, pins, trust boundary, known caveats. **(keep in sync — see Update and Commit)**
- [doc/content.html](doc/content.html) — documentation landing page.
- [doc/architecture.html](doc/architecture.html) — how the lane dispatcher works.
  **(keep in sync with the Makefile and `scripts/`)**
- [doc/lanes.html](doc/lanes.html) — the per-lane reference.
  **(keep in sync with `env.sh` and `scripts/`)**
- [doc/style.css](doc/style.css) — the shared stylesheet for the tree.
- [plans/](plans/) — archived implementation plans — the design record for every cycle.

## Update and Commit

- **Pins changed in `env.sh`** (bench commit, NEMU commit/location, toolchains, qemu, kernel,
  busybox, cheribuild): update README's "Pins" table, any pin/stamp claims in its "Known
  caveats" — stamps that predate a bump must stay honestly marked — and the pin
  rationale in `doc/lanes.html`.
- **Lane set, variant flags or make targets changed:** update README's lane bullets and
  Usage table, this file's Structure and Commands sections, and the matching text in the
  keep-in-sync pages (`doc/architecture.html`, `doc/lanes.html`, and `doc/content.html`'s
  lane table).
- **Before concluding any commit:** `git -C benchmark rev-parse HEAD` equals `env.sh`'s
  `BENCH_COMMIT`, and `git -C benchmark status --short` is empty.
- **Deferred issues:** record with `/defer-issue`; retire through `/update-and-commit` —
  presence of `./tmp/reports/defer-issue-*.json` means open.

## Subagents

Lane boundaries for the rounds working this repo (the repo's product is the lane harness,
not a source tree):

- **Coder — the harness:** `scripts/`, `Makefile`, `env.sh`.
- **Tester — verification:** `./tmp/verification/` scripts, lane runs and their evidence,
  session reports.
- **Planner — documentation:** `README.md`, `CLAUDE.md`, `doc/**`, `plans/`.
- Anything inside `benchmark/` belongs to the bench repo's own cycles, never this repo's
  rounds.