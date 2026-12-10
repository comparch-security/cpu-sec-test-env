# env.sh - the single source of truth for pins, URLs, timeouts and roots.
#
# Sourced by every shell script (scripts/**) and read by the Makefile through
# `$(shell . ./env.sh && echo $$VAR)`.  POSIX sh only: keep every line
# sourceable from plain /bin/sh (no bashisms, no side effects).  All version
# pins, URLs and timeouts live HERE - no script hard-codes them.
#
# This file is embedded VERBATIM (`cat env.sh`) into every published stamp's
# versions.txt by scripts/common/version_stamp.sh, so it must stay
# credential-free: no tokens, secrets, passwords, API keys or authorization
# material ever go here.

# ---- bench pin (submodule commit; prerequisite for the whole lane set) ----
# 21aaef4 is the measured-declarations commit, "Declare the measured CFI
# outcomes of the exec-page and unwinding records": the five corpus-unit
# records gain the measured expect-results (31, the genuine FCFI catch, and
# 262, cheri_riscv64's raw signal-6 death, on the exec-page records; 30, the
# armed-SSE unwinding rejection, and 99, the aarch64-mte HWASan abort, on the
# unwinding records; the falsified 19 prediction annotated).  Registry +
# plans only (configure.json, the two plan archives, plans/content.json), so
# the fifteen stamps recorded at 615f653 re-grade at this pin in the
# --registry-pin evidence mode (no lane runs).
# 615f653 is the corpus-units commit, "Add the exec-page-gadget and C++
# exception-unwinding corpus units": cfi/exec-page-gadget.cpp (an indirect
# call/jump into an exec page -- the one shape reaching the Zicfilp
# landing-pad check) and cfi/cxx-exception-unwind.cpp add five
# measure-then-declare records (case-local 4/5 keep a W^X denial visible per
# lane; class predictions stay comments).  lib/include/exec_page.hpp is a link
# input every test pulls through the wildcard header set, so the delta is
# registry + units and the consuming env cycle canaries an armed lane first.
# 2dbff87 is the =both class's registry declaration plus the Phase-3 plan
# archive's measured retrospective, "Declare the =both class's measured surface
# in the registry; annotate the Phase-3 plan archive with the measured
# retrospective": the amendment set is exactly four expect-results 267 texts
# (mss-write-spray-cross-page-in-heap and the mts trio -- mts-double-free,
# mts-write-by-double-free-reallocate, mts-access-by-double-free-reallocate),
# each reworded in place to name the armed both-extension class beside the LP
# class -- the musl-allocator SIGSEGV the =both class delivers identically (the
# twelve 30 texts were already generic over enable_riscv64_cfi).  The delta is
# registry + plans only (configure.json, the two plan archives,
# plans/content.json), so the four armed stamps recorded at b3ccaf1 re-grade at
# this pin in the --registry-pin evidence mode (no lane runs), while the
# plain/LP stamps stay recorded at 90ce6db -- refused at this pin by the
# split's source delta.
# Beneath it, b3ccaf1 is the armed-class split, "Split the armed CFI class: =zicfiss keeps
# glibc, =both arms both edges": a NEW `=zicfiss` value keeps the pre-split
# armed glibc branch verbatim (dynamic, -march=rv64gc_zicfilp_zicfiss
# -fcf-protection=full -DCSB_CFI_SELF_ARM -fPIE -pie, the three conflict guards
# preserved), while `=yes`/`=both` moves to the shared `=branch` musl staging
# (marked crtstuff + class-marked libgcc) with both MOP sets in the corpus and
# the composed CSB_CFI_SELF_ARM_BOTH blob (SS chain, then the LPE chain; the
# class REQUIRES the both-extension advertisement - a =both corpus on a
# zicfiss-only platform is a configuration error and dies loudly).  The genuine
# forward-edge 31 surface is dead by design: the static musl link has NX rodata,
# so the three FORWARD cfi-*rodata rows measure 16 (ACCERR fetch fault
# pre-empting the landing-pad check) and the backward
# cfi-return-to-instruction-in-rodata member measures 30 (the SS return check
# fires before any target fetch).  Registry untouched: the delta is source
# (Makefile, lib/posix/signal.cpp, acc/get-ra-offset.cpp, docs, plan archives),
# so the consuming env cycle is a real re-stamp of the four armed lanes - the
# two =both lanes (the first forward-edge-armed measurement) and the two
# =zicfiss lanes (byte-identical corpus, record-identity expected against their
# predecessors) - while the plain/LP/host/CHERI stamps are kept.
# Beneath it, aea30d4 is the registry amendment, "Remove the artifact-era LP outcome
# declarations from the registry": 228 stale "31" entries removed across 228
# records, removals-only; registry-only, so the eight riscv64-family stamps
# at 90ce6db re-grade in the --registry-pin evidence mode.
# Beneath it, 90ce6db is the LP-enabled corpus class, "Add the LP-enabled (zicfilp-only)
# corpus class": `enable_riscv64_cfi=zicfilp` selects a fully static,
# CFI-instrumented musl/libstdc++ corpus (built with the GCC 16 pin at
# -march=rv64gc_zicfilp -fcf-protection=branch) whose corpus binaries carry
# landing pads but no shadow-stack ops.  A source (non-registry) delta -
# lib/posix/signal.cpp (the LP blob's -fcf-protection=branch guard) plus the
# Makefile's class blocks - so corpus keys are unchanged and the consuming env
# cycle is a real re-stamp of the riscv64 family (the --registry-pin evidence
# mode refuses a source delta).  The non-riscv64 lanes keep their 0eb79b6-era
# stamps: the delta is class-conditional and their corpora cannot see it (the
# class-condition argument, plus the x86_64/aarch64 object-identity check).
# Beneath it, 8d07b2a declares the held morello outcome, "Declare the held morello
# cfi-return-without-call outcome (260)": one expect-results entry joins
# cfi-return-without-call -- 260 (256+SIGILL) is Morello's own rendering
# of the pushed-out-frame return family (the sibling ports deliver the
# declared 16/266 bus-error renderings; this port dies on a raw SIGILL
# the case's SIGBUS trip-wire does not catch), reproducible across pins
# and payload generations and named site-neutrally over both stamps (the
# f4c916a-era 20261024T134855Z and the 0eb79b6-era 20261124T174337Z) --
# the observation the 2026-10-25 intent check held undeclared for exactly
# one guest-side measurement, now declared as a platform-scoped
# diagnostic, never a CFI delivery.  Registry-only delta: corpus keys
# hash the macro map alone (no binary moves; catalog unchanged), so the
# eleven stamps recorded at 0eb79b6 stay valid and the consuming env
# cycle is an evidence-mode re-grade (compare_lanes --registry-pin
# 8d07b2a, no lane runs): the held row joins the declared column and the
# eleven-lane gate's single finding dissolves.  Closes
# declare-aarch64-morello-cfi-return, delivered bench-side from this
# repo's pending-defer envelope.
# Beneath it, 0eb79b6 is the deferral-disposition batch, "Resolve six open deferrals:
# ARCH-forcing hoist, skip-row retirement, evidence closure": two behavioural
# changes.  The Makefile hoists both flag forcings above the first ARCH
# consumer, so flag-only invocations compose the forced ARCH everywhere (lane
# forms byte-identical).  The falsified `acc-get-frame-size` skip row is
# retired -- GET_SP_LOC exists against the pinned purecap sysroot, compile
# proven bench-side -- which puts the record live on `cheri_riscv64`.  Both
# affected records are named per the bench's successor-obligation note: the
# producer `acc-get-frame-size` now publishes `frame-size`, and its consumer
# `cfi-return-without-call` (which takes `-vframe-size`) has its recorded
# outcome unlocked from the literal-token fallback.  The delta is not
# registry-only (the Makefile changes), so the consuming cycle re-stamps ALL
# ELEVEN lanes at the pin.
# Beneath it, 83bb545 is the scheduler-safety batch, "Bound the scheduler's argv pool and
# initialise read-cross-segment's tc": two latent scheduler defects carried as
# filed deferrals.  argv_conv copied every argument into the fixed 32x256
# arg_pool with unchecked strcpy (no bound on count or length) - guards before
# each pool copy now reject i >= 32 or length >= 256 with the named Parse
# abnormality fail-fast (exit 1, no result code minted), in-range behavior
# unchanged; mss/read-cross-segment.cpp read its tc uninitialised when
# des_type fell outside its switch - it is initialised to '?' in the rv = 1
# house-sentinel form, scope unchanged.  Registry, catalog and result-code
# contract untouched.  The batch brushes the lib-batch canary rule's letter
# (read-cross-segment IS a link input of its own case binaries), so the
# consuming env cycle's re-stamp opens with the armed-lane canary leg -
# riscv64-cfi asserted byte-identical to its predecessor before any other lane
# starts - and this cycle's nine-lane re-stamp is the batch's behavioural
# evidence.
# Beneath it, 04f880b is the registry realignment, "Flip cfi-require-names-absent-from-registry
# to Resolved": bookkeeping over 73747ad, "Retire the defect-era qemu CFI
# declarations from the registry" (its `configure.json` byte-identical -- the
# archived realignment plan's Issue Log row flip), and 73747ad reverses the
# declaration layer of 92f7deb (the 25 armed-qemu declarations), 216da4ee (the
# 262 allocator-abort pair) and eb19132 (the open-ended residue restatement),
# plus the four 1aa6928-era sweep-row 30 predictions: 34 entries retired across
# 31 records, registry-only -- corpus keys unchanged, declared-30 delivery
# 12/19 to 12/12.
# Beneath it, eb19132 is the adjudication amendment over the correctness batch beneath,
# "Declare the armed-qemu peer-func outcome structural; open the residue set":
# the restamp surfaced that `cfi-return-to-peer-func`'s qemu-side attack was
# never staged -- the g1 calibration is itself caught (exit 30) and publishes
# nothing, the scheduler's `-v` fallback passes the literal token, and the case
# returns 1 before `helper()` corrupts anything -- so the prior 30 is retracted
# as an accidental exit-path fault of the earlier layout's instrumented frames
# and scoped to the NEMU lane, where the calibration publishes (the retracted
# 30's firing site is the env follow-up's in-guest probe).  The known-jitter
# record's wild-return status is restated open-ended, 120 joining 136/200/248
# under one shared text, so the env side treats it exception-class: a newly
# observed raw value is recorded, never a stop.  The bench CLAUDE.md gains the
# lib-batch canary rule -- a source-level neutrality claim needs a one-run
# armed-lane canary before a consuming env cycle plans its re-stamp.  The delta
# is registry-only plus that guidance note: no scheduler, test or source change.
# Beneath it, 9645e57 is the correctness-deferral batch, "Fix five correctness
# deferrals: sentinel UB, dangling requires, stale declarations, redzone
# publication": the four mss out-of-range rv sentinels initialised to the
# shared 1; the eight dangling require references restored after the 1afd435
# renames (fast-run regains the eight records it could never gate);
# `acc-check-IBT`'s impossible 290 removed in favour of the observed
# aarch64-mte HWASan 99;
# `mts-write-after-free-stack`'s residue space declared as {99, 136, 200, 248};
# and the calibration's match arm (`rewrite_temp_file`, trunc) publishing the
# matched redzone alignment distance.  Four of the five are delivery- and
# gate-neutral; only the redzone publication is code-moving, and only for its
# 20 dependent records - it changes which offset they attack, so its
# behavioural evidence is this environment's re-stamp at the pin.
# Beneath it, 92f7deb is bench cycle 4's registry amendment, "Declare the
# armed CFI class's observed qemu outcomes in the registry": 25 `expect-results`
# declarations
# (plus four row comments) record what the armed RISC-V ISA-CFI class actually
# does under qemu -- the calibration chain's SEGV_CPERR exit 30, the corruption
# families' diagnostic deaths (260/267 and raw wild-return exit statuses) and
# the rows that collapse to a declared not-demonstrated code -- each stated as
# a qemu-platform observation, never as CFI delivery, with the qemu-vs-NEMU
# divergence left under adjudication.  The delta is registry-only (its plans/
# archive files alongside): no scheduler, test or source change, so the
# scheduler's collapse rule (0 wins, else the smallest declared code, else the
# smallest observed) leaves every lane's recorded code identical to 182652b's.
# Beneath it, 182652b is bench cycle 3's class-gap commit, completing the
# stack-offset calibration: 216da4ee had tried to capture the call's return
# site from `ra` after the call, but the helper has already scanned by then
# and the value was dead -- the armed class still matched nothing and exited 2
# on the NEMU lane.
# 182652b anchors a link-time symbol in the instruction slot the call returns
# to (`lpad 0` plus the 4-byte label alignment makes the label itself the wrong
# address), so the helper receives the true return site.  216da4ee also declares
# code 262 on the two large-count data rows (the allocator aborts).  Its
# parent 2aaf895 fixed the self-arm lock argument: the arm blob passed
# a1 = -1 (a status-bit mask) to PR_LOCK_SHADOW_STACK_STATUS, but the RISC-V
# lock interface requires argument 0 and returns -EINVAL otherwise, so every
# record on an armed lane exited 20 at startup before running any test body;
# the lock step now passes 0 and the mask comment states the RISC-V
# all-or-nothing truth.  Its parent d9cc4cd is bench cycle 2 (self-arm): every
# corpus binary of the enable_riscv64_cfi class arms Zicfiss at startup
# (-DCSB_CFI_SELF_ARM), the SIGSEGV/SEGV_CPERR delivery path reports 30
# (backward) / 31 (forward), and the tracked registry carries the 19 CFI rows.
# Beneath it cbe3bf9 made the benchmark a portable core: the embedded venue
# (platform/riscv64-nemu-linux) is gone - this repository stages every system
# lane's corpus itself, in a scratch tree, and carries the NEMU venue package -
# and the CHERI/Morello build skips are declared in the tracked registry, where
# a record's `skip` list names the arch token it does not build on with its
# cause.  The Morello build bakes a distinct arch token (aarch64-morello), so
# its rows cannot collide with the healthy aarch64 lanes.  Beneath it: the
# aarch64 result classes the stamps produce (f9e4ba7), self-contained delivery
# blocks (47d6f9d), declared expect-results with F2/267 fixed at source
# (f4c916a), the scheduler's corpus mode (a09f570) and the opcode-extraction
# fix (74195c4).  The tracked registry is never swapped, so the submodule stays
# clean through a deploy and any dirt in it is a real edit.
BENCH_COMMIT=21aaef4cd1a2c67e910a62fae6de175c444fa279

# Every lane run's preflight: `git -C benchmark status --short` must be empty
# (the deploy legs, the run legs and each lane's post-clean assert all read
# it).  Dirt there is a real edit to the submodule, never staging residue -
# the corpus is built in a scratch tree.  Measured 2026-11-17: nine foreign
# untracked entries in the submodule root (.bash_profile .bashrc .gitconfig
# .mcp.json .profile .ripgreprc .zprofile .zshrc .gitmodules) blocked every
# lane until they were moved out of the tree; they are the user's files, not
# workflow artifacts, so no lane script removes them.

# ---- NEMU venue pins (the riscv64-nemu lane) ----
# NEMU_DIR/NEMU_BIN are a pair, overridden TOGETHER: NEMU_DIR defaults to the
# sibling checkout of the workspace layout, RELATIVE to this repository root
# (never an absolute machine path), and NEMU_BIN defaults under it.  A
# checkout elsewhere overrides both (absolute paths included); the lane
# scripts resolve relative values against the repository root.  NEMU_COMMIT
# is a plain hard pin.  The binary's sha256 is recorded per stamp and
# compared run-to-run, not pinned - an unpinned local rebuild stays possible
# and is disclosed by the `-dirty` marker in the stamp's `# nemu` section.
: "${NEMU_DIR:=../NEMU}"
: "${NEMU_BIN:=$NEMU_DIR/build/riscv64-nemu-interpreter}"
NEMU_COMMIT=6e95564128c3728b551f648a776b12c0c2dd8fb5

# The guest image's upstream inputs, driven by the absorbed venue package
# (scripts/riscv64_nemu/venue/build-image.sh): workload-builder's assembler
# scripts, and the two bootloader sources they build.  The kernel and busybox
# tarballs are the KERNEL_* / BUSYBOX_* pins below - one pin per input, here.
NEMU_WB_COMMIT=b7c321dec6ad6f4c78abcaefc722b59b4043503c
NEMU_WB_URL=https://github.com/OpenXiangShan/workload-builder
# v1.9.  One pin per input: this commit feeds BOTH the NEMU venue's firmware
# (venue/build-image.sh) and the qemu lane's fw_jump build
# (scripts/riscv64/build_sbi.sh) - it is the OpenSBI that advertises the SBI
# FWFT LANDING_PAD + SHADOW_STACK features user-mode CFI needs, which QEMU's
# bundled firmware does not.
NEMU_OPENSBI_COMMIT=cbf9f6734dd85a982c63e3cb5db7ffe09da839ca
NEMU_OPENSBI_URL=https://github.com/riscv-software-src/opensbi
NEMU_LCA_COMMIT=5169da768d18f4682a489eaabe7c071df6d6ef88
NEMU_LCA_URL=https://github.com/openxiangshan/LibCheckpointAlpha

# ---- CFI variant NEMU pins (the riscv64-nemu-cfi lane only) ----
# The workspace's CFI-verified checkout.  Since 2026-12-09 both venue pins
# sit at ONE upstream source commit: the merge that landed PR #1211
# (Zicfiss; Zicfilp was already upstream), so NEMU_COMMIT above and
# NEMU_CFI_COMMIT below name the same tree, and the plain/CFI split is per
# defconfig build: riscv64-xs_defconfig from NEMU_DIR for the plain lane,
# riscv64-xs-cfi_defconfig from NEMU_CFI_DIR for every condition lane
# (corner-for-corner validation: the four CFI cycles, plus the 2026-12-09
# probe gate at the merge).  Overridable as one pair like NEMU_DIR/NEMU_BIN,
# and resolved against the repository root by the lane scripts.  The
# binary's sha256 is a hard pin here (unlike the plain lane's run-to-run
# record): an interpreter that is not the CFI-verified build must not
# publish an armed stamp, and a HEAD check alone says nothing about the
# binary - with one source tree behind both pins, the defconfig is what
# makes the CFI build.
: "${NEMU_CFI_DIR:=../NEMU-cfi}"
: "${NEMU_CFI_BIN:=$NEMU_CFI_DIR/build/riscv64-nemu-interpreter}"
NEMU_CFI_COMMIT=6e95564128c3728b551f648a776b12c0c2dd8fb5
NEMU_CFI_BIN_SHA256=d2517fbb47584320bf5397db8f6e5ba10dc24c8058b3de77637fc71e7ef64a13

# ---- cross toolchains (Ubuntu gcc-13 cross packages) ----
RISCV64_CXX=riscv64-linux-gnu-g++-13
RISCV64_CC=riscv64-linux-gnu-gcc-13
RISCV64_AS=riscv64-linux-gnu-as
RISCV64_OBJDUMP=riscv64-linux-gnu-objdump
AARCH64_CXX=aarch64-linux-gnu-g++-13
AARCH64_CC=aarch64-linux-gnu-gcc-13
AARCH64_AS=aarch64-linux-gnu-as
AARCH64_OBJDUMP=aarch64-linux-gnu-objdump
AARCH64_SYSROOT=/usr/aarch64-linux-gnu

# ---- GCC 16.1.0 riscv64 toolchain (kernel CC, every condition class, LP probe) ----
# Installed by the workspace's riscv-gnu-toolchain build; the prefix ENDS in
# `-` (append `gcc`/`g++`/`as`/`objdump` directly, never another dash).  Like
# NEMU_DIR/NEMU_BIN it defaults to a REPO-RELATIVE sibling and is resolved
# against the repository root by its consumers (a pre-set absolute value
# wins).  Load-bearing for three things: the guest kernel CC (the
# CONFIG_RISCV_USER_CFI Kconfig gate is a cc-option probe that gcc-13 fails, so
# the symbol silently vanishes); every condition lane's corpus toolchain (the
# =zicfiss armed glibc class, the =both musl both-edges class AND the zicfilp
# LP class - gcc-13 emits no lpad/sspush and cannot build the
# -fcf-protection=branch musl-CFI class); and
# the LP-readiness probe.  Only the plain lanes keep the apt gcc-13 pins
# (RISCV64_CXX/CC/AS/OBJDUMP above), so busybox and the plain-class corpus do
# not move.
: "${RISCV64_GNU_PREFIX:=../riscv/bin/riscv64-unknown-linux-gnu-}"

# ---- musl-CFI staging (the musl-backed classes' static libc/libstdc++) ----
# scripts/riscv64/stage_musl_cfi.sh builds build/musl-cfi/ from the pinned musl
# tarball and the GCC 16 toolchain source, under the house artifact model:
# tracked pins + shas here, the build cache untracked there, invalidated
# wholesale by any pinset move.  The GCC source check is
# $GCC_TOOLCHAIN_SRC/gcc/BASE-VER, which must equal the cross g++'s reported
# version (16.x); GCC_TOOLCHAIN_SRC is the GCC source ROOT (a directory whose
# own gcc/ sub-tree carries BASE-VER), repo-relative like NEMU_DIR.  The
# musl-backed deploys (the =both musl both-edges and zicfilp LP lanes) never
# build it - they call `stage_musl_cfi.sh --verify` and fail fast;
# the standalone leg (wrapped in timeout "$MUSL_CFI_BUILD_TIMEOUT") builds it
# cold, and the pin carries headroom over the measured cold staging (508 s on the corrected recipe, 2026-12-05).
MUSL_VERSION=1.2.6
MUSL_URL=https://musl.libc.org/releases/musl-${MUSL_VERSION}.tar.gz
MUSL_SHA256=d585fd3b613c66151fc3249e8ed44f77020cb5e6c1e635a616d3f9f82460512a
MUSL_CFI_BUILD_TIMEOUT=1800
GCC_TOOLCHAIN_SRC=../riscv-gnu-toolchain/gcc

# ---- qemu pins ----
# The emulator-version pin is deliberately NOT called QEMU_VERSION: qemu-user
# reads that exact variable from its environment and, for ANY value, prints its
# version banner and exits 0 before parsing -cpu and before loading a guest.  An
# exported QEMU_VERSION in a lane child therefore turned every aarch64 case into
# a banner print (21 void stamps, 2026-10-13..24, derived from the `# LIBC:`
# banner census).  This pin is consumed by scripts/aarch64/prepare.sh's version
# assertion only - never export it.
# The aarch64 pin stays on the distro qemu-user binary (the aarch64 lanes via
# binfmt) and is untouched by the riscv64 source-build split below.
QEMU_PIN_VERSION=10.2.1
# The riscv64 system lanes' source-built qemu.  qemu <=11.1.0's riscv
# translator skips the PC-sync on trans_sspopchk's success path (upstream #4118,
# fixed by 6187f92, first carried by release 11.1.1) - under CF_PCREL a matching
# sspopchk poisons pc_save for the TB and corrupts later PC-relative targets -
# so no distro point update can carry the fix.  Built once per this pin from the
# release tarball (sha256
# 5a8289c7940dc77d3873c81a6c29ba3afe1446fc9d36e77fa1658cdbecb84b22) into
# build/qemu-11.1.3/ with the recipe's `--enable-virtfs --enable-attr` (both
# lanes hard-require the 9p share).  The built binary's sha256 is recorded per
# stamp in the `# emulator` section and compared run-to-run, never pinned -
# build paths embed.  Repo-relative like the other generated-tree pins.
QEMU_PIN_VERSION_RISCV64=11.1.3
QEMU_SYSTEM_RISCV64=build/qemu-11.1.3/build/qemu-system-riscv64
QEMU_AARCH64=qemu-aarch64
# rva23s64: qemu's named RVA23 Linux-capable hart profile (present across the
# distro and the source-built riscv64 binary).  Ubuntu's
# riscv64 cross glibc is built to the RVA23U64 profile (crt1.o/libc.so.6 carry
# that Tag_RISCV_arch and the linker unions input tags), so every executable
# this toolchain links declares RVA23U64 - a narrower model (rv64) is a latent
# illegal-instruction in the guest's own libc.  rva23u64 is the whitelisted
# fallback if the guest kernel mishandles an S-mode extension of rva23s64.
QEMU_CPU_RISCV64=rva23s64
# The CFI condition lanes' CPU request BASE (riscv64-cfi and its condition
# variants riscv64-cfi-zicfiss / riscv64-cfi-zicfilp).  RVA23 does not include
# the CFI extensions, so the base profile advertises neither; they are opt-in
# CPU properties, measured 2026-11-17: `-M virt -cpu rva23s64
# -machine dumpdtb=...` emits a guest DT with zero zicfiss/zicfilp hits, while
# the property form advertises them.  Without the advertisement the kernel and
# OpenSBI are blind to CFI and every armed record dies at the self-arm blob's
# fail path (exit 20).  The condition's extension list rides CFI_EXTENSIONS
# (composed by the Makefile from the valued flag); the lane scripts append one
# `,<token>=on` per token in carrier order, so the both condition reproduces the
# former both-form request byte-for-byte.  The plain lane's pin above is
# unchanged.
QEMU_CPU_RISCV64_CFI_BASE=rva23s64
# The mte lane's CPU request: "max" is the venue's default model PLUS PAuth,
# pinned explicitly so the lane's claim is legible.  max is NOT the default:
# the unset default's HWCAP is byte-identical to QEMU_CPU=max,pauth=off
# (hwcap=0x12ffffffb, paca=0 pacg=0), while max and any both give
# hwcap=0x1effffffb (paca=1 pacg=1) - which is why the pa and bti pins
# below are load-bearing and this one is not (probe matrix 2026-10-25:
# tmp/verification/2026-10-25-hwcap-pauth-probe).  It already
# advertises HWCAP2_MTE and enforces tag checks (probe 2026-10-25).  The former
# spelling max,mte=on is rejected outright by qemu 10.2.1 - no CPU model
# accepts the mte property ("can't apply global max-arm-cpu.mte=on: Property
# 'max-arm-cpu.mte' not found") - so it never reached a guest.
QEMU_CPU_AARCH64_MTE=max
# The pa lane's CPU request, and it is load-bearing: the corpus is built with
# -march=armv8.3-a+pauth -mbranch-protection=pac-ret (bench Makefile), whose
# epilogue retaa is a real instruction - on a CPU model without FEAT_PAuth it
# raises SIGILL.  qemu-aarch64's default model has no PAuth (HWCAP_PACA=0);
# "max" advertises it (paca=1 pacg=1) and executes the lane's build (probe
# 2026-10-25).  Without this request 226 of 246 records of the lane's first
# really-executing stamp were 256+SIGILL (2026-10-25).  prepare.sh additionally
# smoke-executes a PAC-ret build under this request, so a request the venue
# cannot honour fails the deploy instead of every case.
QEMU_CPU_AARCH64_PA=max
# The bti lane's CPU request, and it is load-bearing: the lane builds with
# -march=armv8.5-a -mbranch-protection=bti (bench Makefile), and armv8.5-a
# implies PAuth - so __ARM_FEATURE_PAUTH is defined and bench f9e4ba7's
# STRIP_PAC() emits `xpaci`, which raises SIGILL on a model without FEAT_PAuth.
# qemu-aarch64's default model has none (HWCAP_PACA=0); "max" advertises it,
# so the lane executes the class it builds.  Without this request five RA-hijack
# records of the 2026-10-27 bti stamp read 256+SIGILL (code 260) and the
# comparison gate exited 1.  prepare.sh additionally smoke-executes an
# xpaci-bearing build under this request.
QEMU_CPU_AARCH64_BTI=max
# The riscv64 lanes' -bios: a repo-relative path to the fw_jump.bin built from
# the pinned OpenSBI by scripts/riscv64/build_sbi.sh (run.sh runs with the
# repo root as cwd, so the relative form is what QEMU receives).  One firmware
# pin per platform: BOTH riscv64 lanes boot it - a stamp must name the
# firmware it booted, and QEMU's bundled blobs do not advertise the SBI FWFT
# features user-mode CFI needs.  The literal keyword `default` (QEMU's own
# bundled firmware) is still accepted by run.sh's preflight for backward
# compatibility, but it is not this pin's value.
QEMU_BIOS_RISCV64=build/riscv64/fw_jump.bin
QEMU_MACH_RISCV64=virt
QEMU_MEM_RISCV64=256
# The musl-backed classes' boot memory, per venue (the zicfilp LP class and the
# =both musl both-edges class).  The static corpus is ~147 fully static units
# (the bench gate's STL probe measures 1.75 MB) -> an archive of ~150-260 MB,
# which does not fit the plain pins (qemu -m 256 MB; the venue guest's 128 MiB
# DTS memory node) - the boot would die in the initramfs load/unpack path.
# STRICTLY musl-gated: the plain and =zicfiss lanes keep the unpatched 128 MiB
# node (and the plain 256 MB -m), so their memory configuration is unchanged.
# The qemu lane composes -m from QEMU_MEM_RISCV64_MUSL_CFI (MB) on the two musl
# conditions only; the venue interposer (venue/dtc-cfi.sh) patches the DTS
# memory node to NEMU_VENUE_MUSL_CFI_MEM_SIZE (bytes; NEMU models ~8 TB of DRAM
# lazily, so the DTS node is the only cap) only when CFI_EXTENSIONS is
# `zicfilp` or `zicfiss,zicfilp`.  Each fit assert bounds 2x corpus + Image
# against 7/8 of the pin.
QEMU_MEM_RISCV64_MUSL_CFI=1024
NEMU_VENUE_MUSL_CFI_MEM_SIZE=0x40000000


# ---- kernel pin (guest kernel for the riscv64 system lane) ----
# 7.3 LTS line, for CONFIG_RISCV_USER_CFI: user-mode CFI has no kernel symbol
# at all before 7.0 (6.18.56 carries none), so the CFI lanes cannot arm on it.
# The 6.18 rationale still holds and is why the vector pair stays pinned: the
# apt cross glibc is RVA23U64 machine code whose memcpy executes vector
# instructions, so the guest kernel must support userspace vector (landed in
# 6.5) and default it on (the fragment forces RISCV_ISA_V +
# RISCV_ISA_V_DEFAULT_ENABLE).  One lane-agnostic config serves both riscv64
# lanes and both NEMU lanes.  CONFIG_RISCV_USER_CFI arms nothing by itself:
# arming is gated on the PLATFORM's ISA advertisement, so the guest DT decides
# (both qemu lanes: the CPU pin; both NEMU lanes: the venue's dtc interposer).
# An advertising DT plus an interpreter without the ssp CSR is a boot panic
# (measured 2026-11-17, plain riscv64-nemu on the NEMU master pin), which is why
# both advertisements - the qemu CPU request (the CFI_BASE pin plus one
# `,<token>=on` per condition extension) and the venue interposer - are scoped
# to the condition lanes.  Every venue condition pairs the CFI-verified
# NEMU-cfi checkout; only the plain lane keeps plain NEMU.
KERNEL_VERSION=7.3.4
KERNEL_URL=https://cdn.kernel.org/pub/linux/kernel/v7.x/linux-7.3.4.tar.xz
KERNEL_SHA256=b11b6df8295e8e991ff040b71aaa4994a8b55caa23b6b092907f195b5840fd1f

# ---- busybox pin (static guest userspace) ----
BUSYBOX_VERSION=1.36.1
BUSYBOX_URL=https://busybox.net/downloads/busybox-1.36.1.tar.bz2
BUSYBOX_SHA256=b8cc24c9574d809e7279c3be349795c5d5ceb6fdf19ca709f80cde50e47de314

# ---- reproducibility pins (kernel build identity + generic SOURCE_DATE_EPOCH) ----
KBUILD_BUILD_TIMESTAMP="Tue Oct 12 00:00:00 UTC 2026"
KBUILD_BUILD_USER=cpu-sec-test-env
KBUILD_BUILD_HOST=cpu-sec-test-env
SOURCE_DATE_EPOCH=1791763200

# ---- cheribuild pin (CHERI dialect probe toolchains) ----
CHERIBUILD_COMMIT=db2f0360381e5fa2d50379e92ad119bb98db25c4
CHERIBUILD_URL=https://codeload.github.com/CTSRD-CHERI/cheribuild/tar.gz
CHERIBUILD_NAME=cheribuild

# ---- lane timeouts (seconds); empty values are rejected by the Makefile ----
# Overridable form (plan 2026-10-14-cheri-lanes-bringup): a pre-set value in
# the environment survives this source, so the CHERI run recipe's forwarded
# LANE_RUN_TIMEOUT=$(LANE_RUN_TIMEOUT) can exercise the timeout-killed (124)
# no-publish path.  Defaults are unchanged; no other lane's behavior moves.
: "${LANE_RUN_TIMEOUT:=3600}"
: "${LANE_DEPLOY_TIMEOUT:=7200}"

# ---- roots (relative to the repository root) ----
BUILD_DIR=build
RESULTS_DIR=results

# ---- host packages recorded into versions.txt by version_stamp.sh ----
STAMP_PACKAGES="qemu-system-riscv qemu-user qemu-user-binfmt gcc-13-riscv64-linux-gnu g++-13-riscv64-linux-gnu gcc-13-aarch64-linux-gnu g++-13-aarch64-linux-gnu binutils-riscv64-linux-gnu libhwasan0-arm64-cross"

export BENCH_COMMIT
export NEMU_DIR NEMU_BIN NEMU_COMMIT
export NEMU_CFI_DIR NEMU_CFI_BIN NEMU_CFI_COMMIT NEMU_CFI_BIN_SHA256
export NEMU_WB_COMMIT NEMU_WB_URL NEMU_OPENSBI_COMMIT NEMU_OPENSBI_URL
export NEMU_LCA_COMMIT NEMU_LCA_URL
export RISCV64_CXX RISCV64_CC RISCV64_AS RISCV64_OBJDUMP RISCV64_GNU_PREFIX
export MUSL_VERSION MUSL_URL MUSL_SHA256 MUSL_CFI_BUILD_TIMEOUT GCC_TOOLCHAIN_SRC
export AARCH64_CXX AARCH64_CC AARCH64_AS AARCH64_OBJDUMP AARCH64_SYSROOT
# QEMU_PIN_VERSION is deliberately absent: exporting it would be harmless only
# until qemu-user grew a matching variable, and the version pin is a
# prepare.sh-only consumer.
export QEMU_SYSTEM_RISCV64 QEMU_AARCH64 QEMU_CPU_RISCV64 QEMU_CPU_RISCV64_CFI_BASE
export QEMU_CPU_AARCH64_MTE QEMU_CPU_AARCH64_PA QEMU_CPU_AARCH64_BTI
export QEMU_BIOS_RISCV64 QEMU_MACH_RISCV64 QEMU_MEM_RISCV64
export QEMU_MEM_RISCV64_MUSL_CFI NEMU_VENUE_MUSL_CFI_MEM_SIZE
export KERNEL_VERSION KERNEL_URL KERNEL_SHA256
export BUSYBOX_VERSION BUSYBOX_URL BUSYBOX_SHA256
export KBUILD_BUILD_TIMESTAMP KBUILD_BUILD_USER KBUILD_BUILD_HOST SOURCE_DATE_EPOCH
export CHERIBUILD_COMMIT CHERIBUILD_URL CHERIBUILD_NAME
export LANE_RUN_TIMEOUT LANE_DEPLOY_TIMEOUT
export BUILD_DIR RESULTS_DIR
export STAMP_PACKAGES

# ---- CHERI lanes pins (plan 2026-10-14-cheri-lanes-bringup, Step 1) ----
# Pinned source trees, staged by scripts/cheri/stage_sources.sh as REAL git
# repositories at the pinned commits (design A 2026-10-15: git init + fetch
# --depth 1 + detached checkout) into build/cheri/sources/; the staged
# commits' tree hashes are TOFU-recorded in build/cheri/versions-stage.txt.
# A tarball extract cannot satisfy cheribuild (ensure_cloned runs before
# skip_update and clones whenever .git is absent), so the *_URL pins are
# git remotes, not codeload routes.
CHERI_QEMU_COMMIT=32bf55e2965dcdcfb0139d209e7a7b9dd1314583
CHERI_QEMU_URL=https://github.com/CHERI-Alliance/qemu
CHERIBSD_SRC_COMMIT=88f39900c32928d807dba245fba138808c666f34
CHERIBSD_SRC_URL=https://github.com/CTSRD-CHERI/cheribsd
# riscv-pk - the source of the riscv64 lane's BBL boot firmware (the CHERI
# riscv64 machine loads the BBL into M-mode and jumps to the -kernel payload
# from there, so -kernel alone cannot boot the lane).  Cheribuild's directory
# name for this tree is "bbl", so stage_sources.sh stages it at sources/bbl
# - the *_URL pin is the git remote, same design-A staging as the two trees
# above.  BBL_SRC_COMMIT is the resolved cheri_purecap tip (2026-10-16).
BBL_SRC_URL=https://github.com/CTSRD-CHERI/riscv-pk
BBL_SRC_COMMIT=0cb596cf6e49c0014256300b614c5cd30cb90d57

# makefs: NO pins - the fork route was removed 2026-10-15 (user decision
# "remove it fully").  The disk-image leg uses makefs to build the EFI FAT
# partition (-t msdos), and the previously pinned Engil/makefs fork (last
# upstream commit 2021-10-15, i.e. exactly the old pin) has NO msdos
# support at all - hosted Step 6 attempt 5 died with
# `makefs: Unknown fs type 'msdos'`.  disk_image.py reads MAKEFS_CMD only
# as an OPTIONAL override and otherwise discovers the FreeBSD host-tools
# makefs that the world build itself produces (tmp/legacy/bin or
# tmp/usr/sbin) - that one has msdos and was verified producing a real
# FAT12 image.  So cheribuild needs no makefs pin, no makefs source tree
# and no CPPFLAGS waiver; MAKEFS_CMD, MAKEFS_SRC_{COMMIT,URL} and
# CHERI_MAKEFS_CPPFLAGS are deliberately absent.

# Emulator binaries and the narrowed cheribuild target list (the FINAL
# configure names - the pin's riscv64cheri-softmmu -> riscv64xcheri-softmmu
# rewrite is bypassed when --qemu/targets is set explicitly).
QEMU_RISCV64XCHERI=qemu-system-riscv64xcheri
QEMU_MORELLO=qemu-system-morello
QEMU_TARGETS_CHERI=riscv64xcheri-softmmu,morello-softmmu

# Host glibc 2.43 C23 shim for the CheriBSD world builds.  glibc 2.43
# declares strchr etc. as C23 _Generic macros returning const char * for
# a const argument, and FreeBSD's bootstrap makefile promotes the
# const-discard to an error (tools/build/mk/Makefile.boot:41), so stage
# 1.1's getopt.c/getopt_long.c fail on this host.  A make-variable waiver
# (CHERI_CROSS_BUILD_OPTIONS) was tried first and proved INEFFECTIVE:
# FreeBSD's build does not propagate an arbitrary command-line variable
# into the tools/build sub-make, which recomputes CWARNFLAGS.clang from
# scratch, and Makefile.boot's += wins last - so no externally supplied
# value can ever win, and the dead pin was removed (a pin that does
# nothing reads as a working control).  The shim #undef's the macro layer
# above glibc's own C17 declarations, restoring the pre-C23 return types;
# it reaches the compile via CPATH, which the compiler reads directly (no
# make cooperation) and which is searched after every -I, so the FreeBSD
# sysroot's headers still win in the cross stages - self-scoping to the
# host-tools stage that needs it.  Repo-relative, ONE space-free token
# (cheribuild splits list options on whitespace); build_image.sh passes
# it as --cheribsd/extra-env=CPATH=... on the CheriBSD legs ONLY.
CHERI_CROSS_CPATH="scripts/cheri/glibc-c23-shim"

# Per-lane disk-image pins - filled by scripts/cheri/build_image.sh after
# the image build (path repo-relative; sha256 of the pristine post-build
# artifact).  A rebuild re-fills them; a hand-edited image is never the
# supported way to change the pinned artifact.
CHERI_DISK_IMAGE_RISCV64=build/cheri/output/cheribsd-riscv64-purecap.img
CHERI_DISK_IMAGE_RISCV64_SHA256=afdcb05d293c9228b77b0cd50cc7e7f0471d74e3616ec96c5ac3d67f9a4e9121
CHERI_DISK_IMAGE_MORELLO=build/cheri/output/cheribsd-morello-purecap.img
CHERI_DISK_IMAGE_MORELLO_SHA256=00437fdd5258bfe05dc737142059e16f64905a592bdcb258995f34a2f49a9215

# Per-lane boot parameters - no script hard-codes them.  The riscv64 lane
# boots with -kernel (a disk-only riscv virt boot leaves kernel_entry = 0
# and the pin ships no RISC-V S-mode firmware); the morello lane boots UEFI
# (edk2-aarch64-code.fd, shipped with the pinned QEMU) and reaches its
# kernel through loader(8) from the disk.  Memory sizes start at
# cheribuild's own default and are re-sized from the measured image in
# Step 7.
#
# QEMU_CPU_CHERI_RISCV64 = rv64,sstc=off, NOT empty: QEMU advertises Sstc
# (its CPU property defaults on, so the guest DT claims it) while gating
# S-mode stimecmp on menvcfg.STCE, and the pinned BBL never writes menvcfg
# - so the kernel's first csrw stimecmp trapped (Illegal instruction
# 0x14d51073).  Not advertising Sstc pushes the kernel onto its own
# sbi_set_timer fallback, which this BBL does implement.  The spelling is
# the machine's own default model (virt's default_cpu_type is the concrete
# rv64), so it is one property, not a CPU swap - CHERI lives in the xcheri
# binary.
QEMU_MACH_CHERI_RISCV64=virt
QEMU_MACH_CHERI_MORELLO=virt,gic-version=3
QEMU_CPU_CHERI_RISCV64=rv64,sstc=off
QEMU_CPU_CHERI_MORELLO=morello
QEMU_MEM_CHERI_RISCV64=2048
QEMU_MEM_CHERI_MORELLO=2048
QEMU_BIOS_CHERI_MORELLO=edk2-aarch64-code.fd
# riscv64 -bios firmware: a BARE datadir filename with no path separators,
# exactly like the Morello pin above - QEMU resolves it through its datadir
# (hw/riscv/boot.c qemu_find_file), the same lookup the working Morello boot
# already uses.  Built by build_image.sh (cheribuild target
# bbl-baremetal-riscv64-purecap) and read back from output/sdk/share/qemu/,
# where that target installs it.
QEMU_BIOS_CHERI_RISCV64=bbl-riscv64cheri-virt-fw_jump.bin
# riscv64 -kernel input - filled by build_image.sh, read back from the
# built world (output/rootfs-riscv64-purecap/boot/kernel/kernel).
QEMU_KERNEL_CHERI_RISCV64=build/cheri/output/rootfs-riscv64-purecap/boot/kernel/kernel

# Per-lane netdev pins (guest egress containment): QEMU's default slirp
# netdev has restrict=off, so every CHERI boot pins its netdev explicitly.
# Default = -net none for the non-network delivery winner; Step 7 replaces
# these with the restrict=on user netdev + loopback hostfwd only if the SSH
# candidate wins.
QEMU_NET_CHERI_RISCV64="-net none"
QEMU_NET_CHERI_MORELLO="-net none"

# Per-lane purecap sysroot pins - filled by build_image.sh with the path
# OBSERVED from the built tree (usr/include/stdio.h + lib/libc.so.7 under
# the xtarget dir), never an assumed layout.  Every CHERI cross-compile
# must pass --sysroot=<the lane's pin> explicitly: without it the SDK
# clang resolves #include <stdio.h> against the host include root.
CHERI_SYSROOT_RISCV64=build/cheri/output/sdk/sysroot-riscv64-purecap
CHERI_SYSROOT_MORELLO=build/cheri/output/morello-sdk/sysroot-morello-purecap

# Generous bound on a full hosted scripts/cheri/build_emulator.sh or
# build_image.sh run (the shared LANE_DEPLOY_TIMEOUT cannot wrap a
# multi-hour world build; the CHERI Makefile recipes wrap only the cheap
# legs in LANE_DEPLOY_TIMEOUT).
CHERI_BUILD_TIMEOUT=86400

export CHERI_QEMU_COMMIT CHERI_QEMU_URL
export CHERIBSD_SRC_COMMIT CHERIBSD_SRC_URL
export BBL_SRC_URL BBL_SRC_COMMIT QEMU_BIOS_CHERI_RISCV64
export QEMU_RISCV64XCHERI QEMU_MORELLO QEMU_TARGETS_CHERI
export CHERI_CROSS_CPATH
export CHERI_DISK_IMAGE_RISCV64 CHERI_DISK_IMAGE_RISCV64_SHA256
export CHERI_DISK_IMAGE_MORELLO CHERI_DISK_IMAGE_MORELLO_SHA256
export QEMU_MACH_CHERI_RISCV64 QEMU_MACH_CHERI_MORELLO
export QEMU_CPU_CHERI_RISCV64 QEMU_CPU_CHERI_MORELLO
export QEMU_MEM_CHERI_RISCV64 QEMU_MEM_CHERI_MORELLO
export QEMU_BIOS_CHERI_MORELLO QEMU_KERNEL_CHERI_RISCV64
export QEMU_NET_CHERI_RISCV64 QEMU_NET_CHERI_MORELLO
export CHERI_SYSROOT_RISCV64 CHERI_SYSROOT_MORELLO
export CHERI_BUILD_TIMEOUT
