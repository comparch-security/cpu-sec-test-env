# Plan: Env — granular CFI platform conditions (zicfiss-only / zicfilp-only / both), the LP-readiness probe, and the condition-aware stamps

**Plan ID:** 2026-11-26-env-granular-cfi-platforms
**Created:** 2026-11-26

## Issue Log

| Issue | Status | Found | Resolved | Resolved By |
|-------|--------|-------|----------|-------------|
| [identity-divergence-zicfiss-vfunc-epoch](./tmp/reports/2026-11-26-env-granular-cfi-platforms-identity-divergence-zicfiss-vfunc-epoch.json) | Resolved | 2026-11-27 | 2026-11-27 | **User adjudication 2026-11-27 on the measured mechanism** (tester round 3's investigation: byte-identical vfunc unit/scheduler/libcfi across pins; 13 pre-8d07b2a5 armed stamps across 8 pins = 1 vs all six post-Step-1 samples = 0 — an epoch-level runtime-manifestation step, not jitter; the registry entry declares the record structurally loose; console signature changed from an undeclared 30-collapse to raw declared codes; SS enforcement intact). Disposition: the record joins the **exception-class set** (identity exempt, any raw value recorded) alongside mts-write-after-free-stack; the gate amendment executes it; the Step-3 caveat carries the full story. |
| [lpprobe-chain-post-arm-unreachable](./tmp/reports/2026-11-26-env-granular-cfi-platforms-lpprobe-chain-post-arm-unreachable.json) | Resolved | 2026-11-27 | 2026-11-27 | Measurement: the armed child cannot emit any libc-mediated record after the SET (the fatal indirect call is glibc's ifunc'd `__strlen_vector` — an lpad-less ifunc target), so the 4-part chain fingerprint is unsatisfiable as specified. Resolution: plan/gate re-scope (this revision) — the fingerprint asserts the reachable lines (GET(pre), child-outcome, verdict, exit 0) with boot.log's `SEGV_CPERR code 0xa` as the enforcement proof (the plan's own second acceptance channel); the tester's gate amendment executes the re-scope. |
| [lpprobe-cperr-verdict-blindness](./tmp/reports/2026-11-26-env-granular-cfi-platforms-lpprobe-self-faults-on-lp-enable.json) | Resolved | 2026-11-27 | 2026-11-27 | [coder round 5](./tmp/reports/2026-11-26-env-granular-cfi-platforms-coder-2026-11-27-5.json) — the reachable verdict landed on the waitpid wstatus path (SIGSEGV → GO(FCFI) including no-record; SIGSEGV+record-set_rc≠0 → NO-GO(STATE) as the real-fault discriminator); gate 51/51; one source file touched; the D0 re-run in tester round 3 carries the readiness fact. |
| [probe-uninstrumented-lp-suicide](./tmp/reports/2026-11-26-env-granular-cfi-platforms-probe-uninstrumented-lp-suicide.json) | Resolved | 2026-11-27 | 2026-11-27 | [coder round 3](./tmp/reports/2026-11-26-env-granular-cfi-platforms-coder-2026-11-27-3.json) — the fork-isolated rework landed (parent GET-only + pipe-record from the armed child + raw `write(2)` prints + raw `exit_group` + the full verdict vocabulary); the frozen gate stays 51/51; only `lpprobe.c` touched; the D0 re-run in the tester retry carries the readiness fact. |
| [busybox-timeout-applet-path](./tmp/reports/2026-11-26-env-granular-cfi-platforms-busybox-timeout-applet-path.json) | Resolved | 2026-11-27 | 2026-11-27 | [coder round 1 + planner revision](./tmp/reports/2026-11-26-env-granular-cfi-platforms-busybox-timeout-applet-path.json) — the plan mandated `$BUSYBOX_ROOT/bin/timeout`, but the pinned busybox 1.36.1 installs the applet at `usr/bin/timeout` (measured; the coder blocked before touching any file). The probe leg's assert now names `$BUSYBOX_ROOT/usr/bin/timeout`; the guest hook's bare `timeout` resolves via the guest's `/usr/bin` on PATH. |
| *(design cycle — no filed defects)* | — | — | — | Motivated by the XiangshanLab release matrix (default / zicfiss / zicfilp / both): the platform conditions decompose into string pins + the venue interposer's extension list; one kernel serves every advertisement; the zicfilp-only corpus class is the bench successor plan (`tmp/plans/2026-11-26-bench-lp-enabled-class.md`), so this cycle's zicfilp-only variant runs the **plain class** plus an LP-readiness probe payload — measuring the kernel-side gating fact without any bench change. |

## Guidance for Coder

**The valued flag.** `enable_riscv64_cfi=zicfiss|zicfilp|both`, with `=yes`
kept as an alias for `both` (every existing invocation form keeps working).
The flag selects four things that today are hard-wired pairs:

1. **The qemu CPU request** — composed from the base pin
   `QEMU_CPU_RISCV64_CFI_BASE=rva23s64` plus the condition's extension
   suffixes: `CPU_REQ="$QEMU_CPU_RISCV64_CFI_BASE"`, then `,<token>=on`
   appended per `CFI_EXTENSIONS` token in carrier order (unknown token =
   fail-fast). The carrier's both-form is `zicfiss,zicfilp`, so the both
   composition reproduces today's CPU pin byte-for-byte
   (`rva23s64,zicfiss=on,zicfilp=on`). **The bare `QEMU_CPU_RISCV64_CFI`
   pin is REMOVED** (assignment and export): after this change it would
   have zero consumers, and a dead pin reads as a working control. The
   env.sh comment block that describes the GCC 16 toolchain as serving
   "the two CFI variants" is re-scoped in the same edit: the GCC 16 pin now
   serves the guest kernel, the armed-class conditions (zicfiss/both), and
   the LP-readiness probe; the zicfilp-only conditions' corpus stays on the
   apt gcc-13 pins.
2. **The venue interposer's extension list** — `dtc-cfi.sh` takes the list
   from the environment (`CFI_EXTENSIONS`, exported by the Makefile recipes
   for the riscv64 family and by `scripts/riscv64_nemu/prepare.sh` for the
   venue legs, cross-checked against the lane name by each lane script)
   instead of hard-appending both. **Canonical append order: the
   interposer's own — `zicfilp` before `zicfiss`** (today's compiled-DT
   spelling `"zicfilp", "zicfiss"` / `_zicfilp_zicfiss`), regardless of
   carrier order, so the both-condition venue DTB stays byte-stable with
   the boot-proven artifact. (The venue DT and the qemu CPU advertisement
   are independent channels and already spell in different orders today;
   each keeps its own.) Its venue-side DTB assertion becomes list-aware
   (asserts exactly the condition's list, neither more nor less, over the
   known CFI tokens `zicfiss` and `zicfilp`).
3. **The interpreter pairing (NEMU)** — a condition containing `zicfiss`
   pairs with the NEMU-cfi interpreter (the measured panic rule: `NEMU_CFI_*`
   pins + the binary sha256 hard pin). A **zicfilp-only condition pairs with
   the plain pinned interpreter and is a guarded probe**: the pairing is
   unprobed (the recorded 2026-11-17 panic was ssp-CSR-specific under a
   BOTH-advertising DT; a zicfilp-only write on the plain interpreter is
   unknown) — the boot either panics or works, and both outcomes are
   recorded findings, not failures. The venue must not hard-refuse this
   pairing; it boots and reports (a panic publishes the boot.log-only
   evidence stamp per the publish policy; a mid-boot hang takes the 124
   nothing-published path, and the lane's own `run.log` is then the
   evidence).
4. **The corpus class forwarded to the bench** — `zicfiss`/`both` forward the
   existing class flag `enable_riscv64_cfi` (unchanged); `zicfilp` forwards
   **no class flag** (the plain bench class — no bench change exists yet;
   the LP-enabled class is the successor plan's contract) plus the
   LP-readiness probe payload (below). Consequence, load-bearing for D0's
   identity claim: the zicfilp-only corpus is **gcc-13-built** (the plain
   toolchain), so its records are comparable to the plain lane's stamp;
   only the probe is GCC 16-built.

The condition travels as **`CFI_EXTENSIONS`** (comma-form: `zicfiss`,
`zicfilp`, or `zicfiss,zicfilp` for both), composed once in the Makefile
from the valued flag and **forwarded only when non-empty**
(`$(if $(CFI_EXTENSIONS),CFI_EXTENSIONS=$(CFI_EXTENSIONS))` — the plain
lane's recipe output must stay free of the name, which the scripted gate
asserts). `ENABLE_FLAG` keeps its existing meaning — the bench class flag —
and is empty (but still printed, exactly as today's recipes print it) for
the zicfilp-only lanes. Every script that today keys variant behavior on
`ENABLE_FLAG` alone decomposes into the two orthogonal knobs.

**The raw flag is sanitized out of every bench child make.** GNU make
exports command-line variables into every recipe child's environment, so
`make enable_riscv64_cfi=zicfilp deploy` puts the raw flag (valued form!)
into the environment of every build child. The class flag must reach the
bench ONLY through stage_corpus.sh's explicit `--enable-flag`; the
scheduler/libcfi cross-builds must never see it — on the zicfilp-only
lanes a leaked value would silently arm the bench CFI class in the guest
scheduler build of a plain-class lane. Therefore: `prepare.sh`'s
`unset ARCH MAKEFLAGS MFLAGS` gains `enable_riscv64_cfi`; the scheduler
cross-build in `scripts/riscv64/build_image.sh` (the `env -u MAKEFLAGS -u
MFLAGS make -B ...` line) and the venue's scheduler cross-build in
`venue/build-image.sh` gain `-u enable_riscv64_cfi`; the same four-name
`env -u` set that every clean site already uses becomes the standard for
every bench make. `stage_corpus.sh`'s scratch runner build is already free
of the raw flag (verified, coder round 1) — no change there.

**`CORPUS_TOOLCHAIN` is a NEMU-side carrier only.** `prepare.sh` exports it
for every venue lane (`gcc13` for `riscv64-nemu` and
`riscv64-nemu-cfi-zicfilp`, `gcc16` for `riscv64-nemu-cfi` and
`riscv64-nemu-cfi-zicfiss`); `venue/build-image.sh` reads it for the
closure directory and dies on unset/invalid (prepare.sh is its only
caller). The qemu lane's `build_image.sh` needs no carrier: it derives the
same identity from its own lane case (`CORPUS_TOOLCHAIN=gcc16` for
`riscv64-cfi`/`riscv64-cfi-zicfiss`, `CORPUS_TOOLCHAIN=gcc13` for
`riscv64`/`riscv64-cfi-zicfilp`) and keys `CLOSURE_DIR`/`LOADER_SEARCH`
and the shim argument on it instead of the lane equality.

**Lane names** (stamps and the gate compare per lane, so conditions are
lanes): `riscv64-cfi` = both (unchanged), plus `riscv64-cfi-zicfiss`,
`riscv64-cfi-zicfilp`, `riscv64-nemu-cfi-zicfiss`,
`riscv64-nemu-cfi-zicfilp`. `KNOWN_LANES` in `compare_lanes.py` gains the
four names (the gate itself stays invocation-level — explicit `--lanes`).
Every touched script's `usage:` line and every `EXPECT_FLAG` mismatch
message gains the new names; the four die messages' remediation hints
compute the ARCH with `${LANE%%-cfi*}` (correct for all six lane names —
`riscv64-cfi-zicfiss` → `riscv64`, `riscv64-nemu-cfi-zicfilp` →
`riscv64-nemu`), replacing today's `${LANE%-cfi}`, which leaves the new
names unchanged.

**The LP-readiness probe payload** (`scripts/riscv64/guest/lpprobe.c`, NEW —
user decision 2026-11-26, matching the tracked `nemu-trap.c` precedent):
a small static C program, built by the qemu lane's deploy with the **GCC 16
pin** and no CFI flags (the readiness fact is measured under the toolchain
the successor's LP class will use). **The measured kernel interface**
(pinned kernel `linux-7.3.4`, verified in the built tree at
`build/riscv64/kernel/include/uapi/linux/prctl.h:405-419` and implemented
in `kernel/sys.c:2895-2911` + `arch/riscv/kernel/usercfi.c:445-502`;
there are NO `PR_{SET,GET,LOCK}_INDIRECT_BR_LP_STATUS` prctls anywhere in
this kernel — the draft's 77/78/79 numbers were a fabrication that would
have collided with live prctls: `prctl(77, 1)` is
`PR_TIMER_CREATE_RESTORE_IDS(ON)` and would SUCCEED, printing a false
readiness GO):

- `prctl(PR_GET_CFI, PR_CFI_BRANCH_LANDING_PADS, &out, 0, 0)` — arg3 is a
  **user pointer**; on success `out` receives `PR_CFI_ENABLE | (locked ?
  PR_CFI_LOCK : 0)` (or `PR_CFI_DISABLE | ...`). Returns `-EINVAL` exactly
  when `is_user_lpad_enabled()` is false — i.e. zicfilp not advertised.
  That is the readiness NO-GO signature, cleanly separable from
  refused-by-state.
- `prctl(PR_SET_CFI, PR_CFI_BRANCH_LANDING_PADS, PR_CFI_ENABLE |
  PR_CFI_LOCK, 0, 0)` — enable+lock in ONE call (a LOCK-only call is
  `-EINVAL` by design: the mask check requires exactly one of
  ENABLE/DISABLE; the sys.c wrapper locks when LOCK rides with ENABLE).
- Canary: `prctl(PR_SET_CFI, PR_CFI_BRANCH_LANDING_PADS, PR_CFI_DISABLE,
  0, 0)` after the lock → expected `-EINVAL` (refused-by-state).
- Final GET → expect the `ENABLE|LOCK` bit pattern.

**Execution shape (revised after the 2026-11-27 D0 boot — see the Issue
Log): arming is isolated in a forked child; every print is unbuffered.**
The measured D0 fact: SET succeeds on a zicfilp-only advertisement — and
an UNINSTRUMENTED process that arms LP dies at its own next indirect call
(FCFI SIGSEGV, exit 139), taking a stdio-buffered rc chain with it (the
boot's lpprobe.out carried only the shell's `Segmentation fault` line;
the host-side repro of the same binary is clean — the crash is the armed
process's own enforcement death, i.e. the GO proof, not a probe-binary
defect). Therefore:

- The process prints through **unbuffered output only** (`setvbuf(stdout,
  NULL, _IONBF, 0)` first thing, or raw `write(2)` helpers) so a mid-chain
  death leaves the chain prefix in the file.
- The **parent** does GET(pre) only (read-only — it never arms): prints
  rc (+errno on failure) and the dereferenced status on success.
  GET(pre) failing → verdict `NO-GO(ADVERT)`, exit 0 (the interface is
  unknown on this platform).
- The parent **forks**; the **child** does the armed chain —
  SET(ENABLE|LOCK) (print rc via raw `write(2)` — no stdio in the armed
  path: stdio's own vtable indirect calls die under freshly-armed LP),
  canary SET(DISABLE) (print rc), GET(post) (print rc + status) — then
  exits via the raw `syscall(SYS_exit_group, 0)` (no libc exit machinery:
  its atexit/unbuffer-flush path indirect-calls under armed LP).
- The parent waitpids and verdicts from the child's outcome: child exit 0
  → `GO(CLEAN)` (armed and survived to the raw exit); child killed
  SIGSEGV **after** the child printed `SET ... rc=0` → `GO(FCFI)` (the
  kernel accepted and armed LP; the uninstrumented child died on its own
  first indirect call — expected for this build, and the enforcement
  proof; the successor's lpad-instrumented class arms without dying);
  child SET rc≠0 → `NO-GO(SET-FAIL)` (record errno); any other shape →
  `NO-GO(STATE)` recorded.
- Every print carries **rc and, for GETs, the dereferenced status, and
  for failures the errno** (`<errno.h>`), so a reader can distinguish
  EINVAL-before-any-SET (LP unknown/not advertised) from
  EINVAL-on-the-canary (lock-by-state, expected). Exits 0 always.
  The GCC 16 sysroot's
`../riscv/sysroot/usr/include/linux/prctl.h` does NOT define the CFI
prctls (measured) — the probe carries `#ifndef PR_SET_CFI`-style fallback
`#define`s sourced from the pinned kernel header, with a comment naming
that header as the source of truth. Exit code 0 from the probe never means
GO — only the printed chain does.

**Probe delivery and guards**: `build_image.sh` compiles it into
`$BUILDD/lpprobe` for the `riscv64-cfi-zicfilp` lane (GCC 16 prefix,
`-O2 -static`, no CFI flags; the deploy fails fast if the prefix is not
installed); the probe leg runs `assert_rva23_fit` on the binary (it is
outside `$STAGE`, so the staged-ELF loop does not cover it) and asserts
the busybox root carries the timeout applet at `$BUSYBOX_ROOT/usr/bin/timeout`
(the measured install path — busybox 1.36.1 links it under `usr/bin`, not
`bin`; the guest hook's bare `timeout` resolves through the guest's
`/usr/bin` on PATH).
`run.sh` plants it on the 9p share and **adds `lpprobe.out` to the
collector's file list** (the existing loop skips absent files, so no other
lane changes behavior) — the durable host-side copy of the readiness fact
is the stamp, not the share (which the next run wipes). The guest init
hook (see below) runs it under `timeout 30` so a kernel-hang on the prctl
costs 30 seconds, not the lane: the corpus still runs and publishes, and
`lpprobe-exit: 124` in `lpprobe.out` IS the hang evidence. The NEMU venue
needs no payload (its zicfilp-only finding is the pairing probe).

**The guest init hook** (`scripts/riscv64/guest/init`): inserted
immediately before the `cd "$BENCH"` line (the header comment also
mentions `./run-test`, so ordering checks anchor on the real call site),
an `if [ -x /host/lpprobe ]` guard — inert on every lane whose share
carries no payload (run.sh plants nothing on any other lane) — running
`timeout 30 /host/lpprobe > /host/lpprobe.out 2>&1`, then
`echo "lpprobe-exit: $?" >> /host/lpprobe.out` and a `cat` of the output
to the console (boot.log evidence, cross-checking the guest-rendered
file), under `set +e`/`set -e` so a probe failure never stops the corpus
run. A header comment names the lane (`riscv64-cfi-zicfilp` only) and the
bound rationale.

**Stamp identity**: `version_stamp.sh` gains a condition line —
`echo "cfi-extensions: ${CFI_EXTENSIONS:-}"` when the variable is
non-empty (`set -u`-safe form), printed right after the `# lane:` line —
so every condition stamp declares its matrix cell; the flag line stays
`enable_riscv64_cfi=yes` (the bench class flag name — unchanged format;
the zicfilp-only lanes carry no flag line, only the condition line). Both
stamp call sites per lane pass the variable through: `run.sh`'s collector
and `build_image.sh`'s `/bench/versions.host.txt` staging call (which
`guest/init` folds into the guest's `test/sys_info.txt`).

**Scope guards**: the bench submodule is untouched by this cycle; `bash -n`
every edited script; the Makefile's flag validation refuses unknown values
with the established fail-fast form; the `enable_riscv64_cheri` mutual
exclusion keeps firing on every non-empty value (message text drops the
`=yes` spelling).

1. **Step 1:** The valued flag, the per-condition pins, `CFI_EXTENSIONS`
   forwarding, the lane names, the pairing rules, the probe payload, the
   init hook, and the stamp line — across the thirteen files below.
   **Files to modify:**
   - `./env.sh` — insert `QEMU_CPU_RISCV64_CFI_BASE=rva23s64` where the
     old assignment sat and **delete** the bare
     `QEMU_CPU_RISCV64_CFI=rva23s64,zicfiss=on,zicfilp=on` line (zero
     consumers after the change); update the surrounding comment blocks to
     the condition story and re-scope the GCC 16 toolchain comment (armed
     conditions + kernel + probe; the zicfilp-only corpus stays gcc-13);
     the export line swaps `QEMU_CPU_RISCV64_CFI` for
     `QEMU_CPU_RISCV64_CFI_BASE`. **Comment caution (coder round 1):** the
     scripted gate fails any env.sh line that contains the substring
     `export` together with a standalone bare `QEMU_CPU_RISCV64_CFI`, so
     the narration of the swap must not spell the bare pin on such a
     line — name the base pin in comments, not the removed one.
   - `./Makefile` — replace the `enable_riscv64_cfi` block (lines 121-127)
     with the valued-flag block: validate `zicfiss|zicfilp|both|yes` (map
     `yes`→`both`; anything else = the `$(error )` fail-fast naming the
     accepted values), set `CFI_COND`, then `ENABLE_FLAG`
     (`enable_riscv64_cfi` for zicfiss/both, empty for zicfilp),
     `CFI_EXTENSIONS` (`zicfiss`, `zicfilp`, or `zicfiss,zicfilp`), and
     `LANE_NAME` (`$(ARCH)-cfi` for both, `$(ARCH)-cfi-<cond>` otherwise);
     update the CHERI guard's error text (lines 37-42) to drop the `=yes`
     spelling; forward `ENABLE_FLAG=$(ENABLE_FLAG)` (unchanged shape) and
     `$(if $(CFI_EXTENSIONS),CFI_EXTENSIONS=$(CFI_EXTENSIONS))` in the
     four riscv64-family recipes (deploy/run for `ARCH=riscv64` and
     `ARCH=riscv64-nemu`) — the plain lane's recipe output must stay free
     of the name; update the header comment (lines 12-17) to the condition
     matrix. No `CORPUS_TOOLCHAIN` forwarding — the qemu scripts derive it
     themselves; the venue legs get it from prepare.sh.
   - `./scripts/riscv64/run.sh` — lane whitelist (line 26) and `usage:`
     line gain the two new qemu names; `EXPECT_FLAG` case (44-49) gains
     `riscv64-cfi-zicfiss) EXPECT_FLAG=enable_riscv64_cfi ;;` and
     `riscv64-cfi-zicfilp) EXPECT_FLAG="" ;;`; add the
     `CFI_EXTENSIONS`↔lane cross-check (a `case` pairing `riscv64` with
     empty, `riscv64-cfi` with `zicfiss,zicfilp`, the `-zicfiss` lane with
     `zicfiss`, the `-zicfilp` lane with `zicfilp`, else
     `die "CFI_EXTENSIONS='...' does not match lane ..."`); replace the
     CPU selection (line 162) with the composition rule (BASE + one
     `,<token>=on` per `CFI_EXTENSIONS` token in carrier order, unknown
     token = fail-fast); after the share mkdir (lines 80-82), plant the
     probe for the zicfilp-only lane (`cp -f "$BUILDD/lpprobe"
     "$SHARE/lpprobe"`, with a die if the deploy did not build it); add
     `lpprobe.out` to the collector's file list (line 91); pass
     `CFI_EXTENSIONS="${CFI_EXTENSIONS:-}"` into the `version_stamp.sh`
     invocation at line 94; the die hints become `${LANE%%-cfi*}`.
   - `./scripts/riscv64/build_image.sh` — lane whitelist (line 42) and
     `usage:` line gain the two new names; `EXPECT_FLAG` case (61-66) gains
     the two new pairings; decompose the toolchain switch (74-82): corpus
     toolchain GCC 16 only for `riscv64-cfi` / `riscv64-cfi-zicfiss` (the
     armed class), **gcc-13 corpus for `riscv64-cfi-zicfilp`** (D0's
     identity requirement) — set `CORPUS_TOOLCHAIN` from the same case;
     key `CLOSURE_DIR`/`LOADER_SEARCH` (107-113) and the shim argument
     (176-181) on `CORPUS_TOOLCHAIN` instead of the lane equality; key
     `CLASS_EXTS` (220-221) on the class (armed → ` zicfilp zicfiss zimop `,
     plain → empty); replace the CPU selection (211) with the same
     composition rule as run.sh; add the probe leg for the zicfilp-only
     lane — resolve the GCC 16 prefix (`RISCV64_GNU_PREFIX`,
     repo-relative resolution as the variant branch does it today),
     compile `$BUILDD/lpprobe` from `scripts/riscv64/guest/lpprobe.c` with
     `-O2 -static` and no CFI flags, fail the deploy if the prefix is not
     installed, run `assert_rva23_fit` on the binary, and assert
     `$BUSYBOX_ROOT/usr/bin/timeout` exists; add a corpus-toolchain post-assert
     for the plain-class conditions (the staged manifest's toolchain line
     names the gcc-13 triple `riscv64-linux-gnu`, mirroring prepare.sh's
     GCC 16 assert) so an accidentally-armed corpus cannot pass as plain;
     pass `CFI_EXTENSIONS="${CFI_EXTENSIONS:-}"` into the stamp call at
     line 200; the scheduler cross-build's `env -u` set gains
     `enable_riscv64_cfi`; die hints become `${LANE%%-cfi*}`.
   - `./scripts/riscv64/guest/init` — insert the inert probe hook
     immediately before `cd "$BENCH"` (the real call site, not the header
     comment's mention): the guarded `timeout 30` run, the
     `lpprobe-exit:` line, the console `cat`, the `set +e`/`set -e`
     bracket, and the lane-scoping header comment.
   - `./scripts/riscv64/guest/lpprobe.c` — NEW; the probe payload per the
     block above: the measured `PR_GET_CFI`/`PR_SET_CFI` interface with
     `#ifndef` fallback defines sourced from the pinned kernel header,
     rc+status+errno prints, the readiness verdict line, the kernel-header
     anchor comment, and the GCC 16/no-CFI-flags build contract.
   - `./scripts/riscv64_nemu/prepare.sh` — lane whitelist (line 38) and
     `usage:` line gain the two venue names; `EXPECT_FLAG` case (56-61)
     gains `riscv64-nemu-cfi-zicfiss) EXPECT_FLAG=enable_riscv64_cfi ;;`
     and `riscv64-nemu-cfi-zicfilp) EXPECT_FLAG="" ;;`; add the same
     `CFI_EXTENSIONS`↔lane cross-check (riscv64-nemu pairs with empty);
     decompose the interpreter pairing (86-94) on the condition —
     `riscv64-nemu-cfi-zicfiss` keeps the CFI trio + the sha256 hard-pin
     assertion (232-247, re-keyed to the cfi pairing),
     `riscv64-nemu-cfi-zicfilp` takes the plain
     `NEMU_DIR`/`NEMU_BIN`/`NEMU_COMMIT` pins with NO sha hard pin (the
     guarded probe); key the cross-knob toolchain selection (258-274) on
     the class (GCC 16 only for the armed condition); export
     `CFI_EXTENSIONS` and `CORPUS_TOOLCHAIN` for the venue legs; the
     corpus-toolchain post-assert (302-312) gains the plain-class arm (the
     zicfilp-only lane's staged manifest toolchain line must name
     `riscv64-linux-gnu`); the raw flag leaves the venue legs' environment
     via a **standalone `unset enable_riscv64_cfi` line** (alongside the
     existing `unset ARCH MAKEFLAGS MFLAGS` — the gate asserts the exact
     standalone form; as implemented, coder round 2); die hints become
     `${LANE%%-cfi*}`.
   - `./scripts/riscv64_nemu/run.sh` — lane whitelist (42) and `usage:`
     line, `EXPECT_FLAG` case (60-65), the same cross-check, and the
     interpreter pairing (94-102) decomposed on the condition exactly as
     in prepare.sh; pass `CFI_EXTENSIONS="${CFI_EXTENSIONS:-}"` into the
     stamp invocation (223); die hints become `${LANE%%-cfi*}`.
   - `./scripts/riscv64_nemu/venue/dtc-cfi.sh` — the python patch block
     (57-86) reads `CFI_EXTENSIONS` from the environment: unset/empty or a
     value outside `zicfiss|zicfilp|zicfiss,zicfilp` = fail-fast exit
     (`dtc-cfi: CFI_EXTENSIONS must name zicfiss/zicfilp (got '<v>')`);
     the append composes the missing listed tokens in the interposer's
     canonical venue order (`zicfilp` before `zicfiss` — today's compiled
     spelling `, "zicfilp", "zicfiss"` / `_zicfilp_zicfiss` is preserved
     for the both condition byte-for-byte), returns the text unchanged
     when the list is already fully present; update the header comment
     (the advertisement is the condition's list; the canonical order and
     the two-channel note).
   - `./scripts/riscv64_nemu/venue/build-image.sh` — replace the
     `ENABLE_FLAG`→`CFI_VARIANT` case (120-124) with the
     `CFI_EXTENSIONS`→`CFI_ADV`/`CFI_LIST` case (empty → no advertisement;
     the three valid lists; anything else = die) and read the closure
     directory (304-312) from `CORPUS_TOOLCHAIN` (`gcc16` → `/lib64/lp64d`
     dirs, `gcc13` → `/lib` dirs; **die on unset/unexpected** — prepare.sh
     is the only caller and always exports it); key the interposer install
     (448-453) on `CFI_ADV`; make the compiled-DTB assertion (471-483)
     list-aware over the known tokens (`zicfiss zicfilp`): listed → assert
     present, unlisted → assert absent; the scheduler cross-build's env
     gains `-u enable_riscv64_cfi`; update the header comments (the
     advertisement story and the pairing note: the zicfilp-only venue lane
     pairs the plain pinned interpreter and is a guarded probe — boots and
     reports, never refuses).
   - `./scripts/common/version_stamp.sh` — lane whitelist (line 35) gains
     the four names; after the `# lane:` line, print
     `cfi-extensions: ${CFI_EXTENSIONS:-}` when the variable is non-empty
     (`set -u`-safe).
   - `./scripts/common/compare_lanes.py` — `CFI_VARIANT_LANES` (76-77)
     gains the four names; update the tuple's comment (the armed variants
     and the condition variants alike stay out of the default `LANES`
     tuple; an explicit `--lanes` names them).
   - `./scripts/common/stage_corpus.sh` — lane whitelist (the `case` at
     73-76) and the lane→token/toolchain case (183+) gain the four names;
     the flag-pairing case (80) accepts `enable_riscv64_cfi` for the
     zicfiss-pairing lanes and the absent flag (the `none` arm — never an
     empty `--enable-flag` value, which stays a usage error) for the
     zicfilp-only lanes; the scratch runner build's raw-flag sanitize is
     already present (verified, coder round 1) — no change there; update
     the header's lane table (the doc comment) and the `usage:` line.

   → coder verify (auto): each file's edits match the anchors above (grep
     each pinned literal: the BASE pin + bare-name absence in env.sh, the
     four lane names in each whitelist, the conditional
     `CFI_EXTENSIONS=$(CFI_EXTENSIONS)` forwarding, the
     `${LANE%%-cfi*}` hints, the `CFI_EXTENSIONS` cross-check + composition
     rule in the qemu pair, the probe leg + init hook + collector entry,
     the pairing case in the NEMU pair, the list-aware assertion and
     canonical-order composition in the venue, the `${CFI_EXTENSIONS:-}`
     stamp line, the six-name tuple, the stage_corpus pairings); `bash -n`
     on all ten edited `.sh` files;
     `python3 -m py_compile scripts/common/compare_lanes.py`;
     `make -n ARCH=riscv64 enable_riscv64_cfi=zicfiss run` prints
     `CFI_EXTENSIONS=zicfiss` and `run.sh riscv64-cfi-zicfiss`;
     `make -n ARCH=riscv64 enable_riscv64_cfi=zicfilp run` prints
     `ENABLE_FLAG=` (empty, as today's recipes print it),
     `CFI_EXTENSIONS=zicfilp` and `run.sh riscv64-cfi-zicfilp`;
     `make -n ARCH=riscv64 enable_riscv64_cfi=yes run` prints
     `CFI_EXTENSIONS=zicfiss,zicfilp` and `run.sh riscv64-cfi` (no
     `-zic` suffix);
     `make -n ARCH=riscv64 enable_riscv64_cfi=bogus run` exits non-zero
     with the fail-fast text naming the accepted values;
     `make -n ARCH=riscv64 enable_riscv64_cheri=yes enable_riscv64_cfi=zicfiss
     deploy` exits non-zero with the combined-with error;
     `make -n ARCH=riscv64 run` still exits 0 and prints no
     `CFI_EXTENSIONS` (its `ENABLE_FLAG=` prefix is today's shape and
     stays).
   → coder verify (scripted):
     `./tmp/verification/2026-11-26-env-granular-cfi-platforms-step1.py`
     — exit 0, `PASS` on every assertion (calibrated RED against the
     pre-change tree on 2026-11-27, after the post-audit assertion
     corrections: 37 FAIL / 14 PASS — the 14 PASS are the two stability
     probes, the kernel-header fact, the interposer's canonical-order
     stability, and ten `bash -n` syntax checks; the script was
     corrected once after the mega-audit and re-calibrated RED; it is
     frozen from this baseline through the coder's run).

   **Step 2 amendment (coder, 2026-11-27 — the CPERR verdict fix,
   corrected after coder round 4's block):** touch ONLY
   `./scripts/riscv64/guest/lpprobe.c`. The measured D0 fact: the armed
   child dies `SEGV_CPERR` (kernel code 0xa, boot.log `unhandled signal
   11 code 0xa`) at its own first indirect call BEFORE its SET record
   reaches the pipe — CPERR is unreachable in an unarmed process, so
   that death IS the arming proof. The previously mandated
   `waitid` + `si_code == SEGV_CPERR` mechanism is **unreachable**: at
   the pinned kernel, waitid synthesizes si_code to
   CLD_EXITED/CLD_KILLED/CLD_DUMPED (kernel/exit.c:1294-1306), never
   the child's fault sub-code (coder round 4's measurement). The
   reachable verdict logic, on the existing `waitpid` wstatus path:
   when GET(pre) returned rc=0 and the child was killed by SIGSEGV,
   verdict `GO(FCFI)` — **including when no pipe record arrived**
   (the round-3 `set_seen=0` → NO-GO(STATE) fall-through is the defect;
   the boot.log's `code 0xa` line is the corroborating second channel,
   already a plan acceptance channel). The one exception stays:
   SIGSEGV **with** a record carrying set_rc≠0 → `NO-GO(STATE)`
   (SET failed → the child was unarmed → a segfault then is a real
   platform/probe fault — record it, never a GO). The record's
   set_rc==0 + SIGSEGV keeps GO(FCFI); exit 0 keeps GO(CLEAN)/
   NO-GO(SET-FAIL) per the record. Keep every frozen Step-1 gate
   assertion green (the gate must still exit 0); no other file moves.
   → coder verify (auto): the gate exits 0 after the edit; the SIGSEGV
     verdict branch no longer requires set_seen; no other file modified
     (`git status --porcelain` names only `lpprobe.c` among changes).
   → tester verify: the D0 re-run's lpprobe.out carries
     `GO(FCFI)` (or `GO(CLEAN)`) with the GET(pre) line intact — the
     gate's lpprobe-chain fingerprint passes.

## Guidance for Tester

**Four boots + the gate + fingerprint assertions, one lane at a time (lock
discipline), detached with logs (the repo's round pattern: setsid + log,
poll, append verdicts as earned).** Deploys may proceed in any order; the
shared qemu inputs (`build/riscv64/{Image,fw_jump.bin,busybox-root}`) and
the NEMU seed (`build/riscv64-nemu/platform/src`) already exist on this
machine — a plain-lane clean between deploys would remove the shared qemu
inputs and force a fresh `make ARCH=riscv64 deploy`, so don't run one.

- **D0 (canary leg — `riscv64-cfi-zicfilp`, qemu):** deploy + run the
  plain class on the zicfilp-only advertising platform. Two independent
  assertions: **(i) the readiness fact, either way = cycle-green** — the
  probe hook ran and its chain is recorded: `$STAMP/lpprobe.out` (the
  collector copies it — the durable copy is the stamp, not the share,
  which the next run wipes) AND the same prints visible in
  `$STAMP/boot.log` (the console cross-check; the guest renders its own
  telemetry — the same trust model as every system-lane record, noted in
  the report). The verdict vocabulary (post the 2026-11-27 probe rework):
  the child's `SET ... rc=0` line = the kernel LP prctl works with only
  zicfilp advertised (GO for the bench successor), whether the child then
  survives to the raw exit (`GO(CLEAN)`) or dies on its own first indirect
  call after arming (`GO(FCFI)` — expected for an uninstrumented build,
  and the enforcement proof); the pre-SET GET failing = the recorded
  `NO-GO(ADVERT)` fact (the successor stops at its own gate);
  `NO-GO(SET-FAIL)`/`NO-GO(STATE)` = recorded with errno;
  `lpprobe-exit: 124` = the kernel hung on the prctl — hang evidence,
  cycle-green, corpus still published. A probe that never ran (no
  lpprobe.out, nothing in boot.log) is cycle-RED. One deploy-time
  anticipation: the probe is a GCC 16 STATIC binary measured against the
  gcc-13 crt1 baseline, so if the zicfilp-only deploy dies at the
  ISA-fit gate, the static libc.a tag union exceeded the baseline — a
  measured finding about the probe's build contract; record it and
  stop-and-diagnose, never relax the gate or re-run blind. **(ii) record-identity**
  — the plain-class outcomes are **record-identical** to the plain lane's
  newest stamp `results/riscv64/20261124T183353Z`: advertisement alone
  changes nothing, measured, not inferred. If identity FAILS, that
  falsifies the inertness assumption — stop-and-diagnose, never re-run.
- **D1 (`riscv64-cfi-zicfiss`, qemu):** the SS class on the zicfiss-only
  platform. Assertion: **record-identical** to `riscv64-cfi`'s
  `20261124T184614Z` (the registration's identity claim — zicfilp adds
  nothing measurable, and `lpad` executes as a HINT/no-op wherever LPE is
  not enabled — measured); `versions.txt` names
  `cfi-extensions: zicfiss`. **The known-jitter carve-out, encoded in the
  gate script**: `mts-write-after-free-stack`'s wild-return status is
  exception-class (open-ended per the registry restatement; README's
  recorded-codes caveat) — the identity assertion treats that one record
  as exempt: a differing raw value there is accepted and RECORDED (the
  report names the new raw value), never a FAIL; any other record
  difference is an identity failure. If compare_lanes then reports a
  single OOE finding on exactly that record (a raw value outside the
  declared set), the invocation's exit 1 is dispositioned in the report
  as the documented exception-class case (the 2026-11-19 adjudication
  pattern) — never silently bypassed.
- **D2 (`riscv64-nemu-cfi-zicfiss`):** the venue variant; expected
  record-identical to `riscv64-nemu-cfi`'s newest stamp `20261124T185709Z`
  (same carve-out); the interposer's compiled-DTB assertion (deploy-time)
  verifies exactly `zicfiss` (no `zicfilp`); `versions.txt` names
  `cfi-extensions: zicfiss` and the `# nemu` section names the CFI
  interpreter + its pinned sha256.
- **D3 (`riscv64-nemu-cfi-zicfilp`, the pairing probe):** boots the plain
  class under the **plain pinned interpreter** with a zicfilp-only
  advertisement. Either outcome is a recorded finding: boots = the plain
  pairing is viable on zicfilp-only (a simplification discovery — record
  it in the report; expected record-identical to `riscv64-nemu`'s
  `20261124T185123Z`, same carve-out); panics = the zicfilp-only
  advertisement also needs the CFI interpreter (record; the boot.log-only
  evidence stamp + the lane `run.log` are the evidence). A mid-boot hang
  takes the 124 nothing-published path — `build/<lane>/run.log` is then
  the evidence; record it, never re-run blind. Not a stop either way —
  the guard is only against *silent* wrong classification.

**Verification scripts to create:**
- `./tmp/verification/2026-11-26-env-granular-cfi-platforms-gate.py` —
  the tester's gate: (a) runs `compare_lanes.py --lanes` naming the
  eleven existing lanes + the new variants **that produced stamps** (D3 is
  named only when it booted; on a D3 panic or hang the gate runs without
  it — its finding lives in the report, not the gate) with
  `--registry-pin <env.sh BENCH_COMMIT>` (the four new stamps land at the
  current pin, while every reference stamp sits at `0eb79b6` — accepted
  only via the registry-only-delta evidence mode, verified registry-only
  at the morello-260 close) and `--stamp` pinning the four reference
  stamps (`riscv64=results/riscv64/20261124T183353Z`,
  `riscv64-cfi=results/riscv64-cfi/20261124T184614Z`,
  `riscv64-nemu-cfi=results/riscv64-nemu-cfi/20261124T185709Z`,
  `riscv64-nemu=results/riscv64-nemu/20261124T185123Z`) so the comparison
  is deterministic; (b) asserts per-record identity between each new
  stamp and its reference stamp's results.json directly — with the
  `mts-write-after-free-stack` carve-out above (the divergence matrix is
  informational, the identity assertion is the tooth); (c) asserts the
  fingerprints: every new stamp's `versions.txt` carries its
  `cfi-extensions:` line; each qemu lane's deploy manifest
  (`build/<lane>/manifest.json`) records `cpu_model` matching the
  composed request (`rva23s64,zicfilp=on` for D0, `rva23s64,zicfiss=on`
  for D1); the venue lanes' deploys passed their list-aware DTB assertion
  (deploy log); D2/D3 stamps' `# nemu` sections name the correct
  interpreter; D0's stamp carries `lpprobe.out` with a complete rc chain.
  Zero OOEs expected apart from the carved-out record.

**Tests to investigate for retirement** (planner candidates — stale
closed-cycle batteries whose pinned literals Step 1 breaks; verify, then
delete per the retirement procedure or document why they stay):
- `tmp/verification/2026-11-17-env-riscv64-cfi-armed-observation.py` —
  reads `QEMU_CPU_RISCV64_CFI` from env.sh (line 162), which Step 1
  removes.
- `tmp/verification/2026-11-17-env-riscv64-cfi-static.py` and
  `tmp/verification/2026-11-17-env-riscv64-cfi-round7-closure.py` —
  assert CFI literals of the closed 2026-11-17 cycle.
- `tmp/verification/2026-11-23-env-nemu-paired-probe-run.py` — drives
  `venue/dtc-cfi.sh` directly as the firmware DTC; after Step 1 the
  interposer fail-fasts without `CFI_EXTENSIONS`.

**Retirement procedure:** for each candidate, verify it exercises
code/behavior being changed. If obsolete: delete and note in the session
report. If still valid: document why in the session report.
(Round 2 dispositioned all four as obsolete; the deletions ride the
plan-close retire hand-off, not the tester.)

**The epoch-move investigation (Step 2 amendment, user-directed
2026-11-27):** the D1/D2 identity failure on
`cfi-return-to-parent-non-call-site-by-vfunc` (new=0, 0eb79b6-era
reference=1) is investigated for MECHANISM before any gate change.
Existing evidence to build on: the same-pin diagboth
(`results/riscv64-cfi/20261126T182836Z`) reads 0; both 0eb79b6-era armed
references (qemu AND NEMU) read 1; the bench delta 0eb79b6..8d07b2a5 is
registry-classified as registry-only (no binary moves).

- **I1 (static, planner- or tester-run):** read the record's registry
  entry + collapse-rule text at both pins (`git -C benchmark show
  <pin>:configure.json`); enumerate the full non-registry delta
  (`git -C benchmark diff --name-only 0eb79b6 8d07b2a5`); state what
  could move the record's runtime inputs (the 0eb79b6 Makefile hoist's
  effect on the scheduler/corpus builds being the prime suspect — its own
  commit message claims "lane forms byte-identical", which is itself a
  testable claim for the ARMED lane form).
- **I2 (build-level):** determine whether the bytes that execute the
  record are identical across the two pins. Cheapest correct mechanics:
  clone the submodule's object store into a scratch tree, check out
  0eb79b6 there, drive the pinned runner's corpus mode in that scratch
  (the runner owns keying — never re-derived), and hash the vfunc unit
  AND the scheduler binary at both pins. Byte-identical → the flip is
  runtime-side; different → the pin correlation is explained (the delta
  moved a binary) and the registry-only classification has a hole worth
  naming to the bench.
- **I3 (runtime, conditional on I2):** if the executing bytes are
  identical, measure runtime stability at ONE pin: one additional armed
  both-condition run at 8d07b2a5 (the diagboth already gives one
  same-pin sample = 0) — a differing value across the two same-pin runs
  proves temporal jitter; a stable 0 with identical binaries leaves the
  0eb79b6-era 1s attributed to the only remaining delta surface, to be
  named precisely.
- **Deliverable:** the mechanism (jitter / binary-delta /
  inexplicable-historical), recorded in the tester report and the plan's
  Final Results. The gate's vfunc disposition returns to the user with
  these facts — no gate change before that.

2. **Step 2:** The four boots + the identity/readiness assertions + the
   gate + fingerprint checks + the retirement investigation; amended
   2026-11-27: the probe CPERR verdict fix (coder) + the epoch-move
   investigation + the D0 re-run (tester); **amended again 2026-11-27
   after the user's carve adjudication — the final gate amendment
   (tester round 4):** (i) the
   `cfi-return-to-parent-non-call-site-by-vfunc` record joins the
   exception-class set in the gate's identity assertions (exempt like
   `mts-write-after-free-stack`; any raw value recorded, never a FAIL);
   (ii) the lpprobe-chain fingerprint is re-scoped to the reachable
   lines — GET(pre) with rc+status, child-outcome, the verdict line
   (`GO(FCFI)`/`GO(CLEAN)`), lpprobe-exit: 0 — plus boot.log's
   `unhandled signal 11 code 0xa` as the enforcement proof; the
   SET/GET(post) chain parts are dropped as unreachable-by-construction
   (the armed child's first libc-mediated call faults at the ifunc'd
   `__strlen_vector`). The final gate run is expected 20/20.
   → tester verify: the final gate run exit 0 with every assertion PASS;
     the readiness fact (GO(FCFI) — measured), the D3 outcome (booted),
     the investigation deliverable, and the retirement dispositions
     recorded in the tester session report.

## Summary

Turns the CFI platform dimension from a boolean into the release matrix.
The valued flag (`enable_riscv64_cfi=zicfiss|zicfilp|both`, `=yes` alias
for both) composes the qemu CPU request (from a new
`QEMU_CPU_RISCV64_CFI_BASE` pin; the old bare both-form pin is removed —
zero consumers, and a dead pin reads as a working control) and the venue
interposer's extension list (`CFI_EXTENSIONS`) per condition; the lane
names carry the condition; stamps declare it (`cfi-extensions:`); the
gate compares conditions as lanes. `ENABLE_FLAG` keeps its meaning — the
bench class flag — and the two knobs decompose everywhere that today
conflates them (five scripts); the raw flag name is sanitized out of
every bench child make (a leaked valued flag would silently arm the bench
CFI class in a plain-class lane's guest scheduler build); the venue legs
get the corpus-toolchain identity from prepare.sh's `CORPUS_TOOLCHAIN`
export, the qemu scripts derive their own.

The cycle measures two things that have only ever been inferred:
**zicfiss-only ≡ both** (record-identical — the registration's identity
claim) and **the kernel's LP prctl on a zicfilp-only advertisement** (the
bench successor's gating fact, via the tracked probe payload calling the
measured `PR_GET_CFI=80`/`PR_SET_CFI=81` interface). The zicfilp-only
NEMU pairing is a guarded probe with both outcomes recorded — the venue
boots and reports, never refuses; the init hook and the probe are inert
on every other lane (the share carries no payload there).

One kernel version/config serves every advertisement — the per-lane venue
images rebuild from the shared tarball cache (no re-pin, no config
change); the zicfilp-only qemu corpus is the gcc-13 plain class (D0's
identity requirement), with only the probe built by the GCC 16 pin (the
toolchain the successor's LP class will use). The only lib regeneration
in the whole design is the bench successor's one-time musl-CFI build,
machine-cached and sha-pinned per the house artifact model.

Alternatives considered and rejected: separate boolean flags per
condition (`enable_riscv64_cfi_zicfiss=yes` …) — more flags, no single
axis, and the valued flag plus the `=yes` alias keeps every existing
invocation valid; per-condition kernel configs — the kernel is
advertisement-independent; keeping the bare both-form pin as a
"compatibility" export — zero consumers, dead-pin-as-control; conditions
as `--stamp` overrides on the existing lanes — stamps and the gate
compare per lane, so conditions are lanes (the house model).

Out of scope: the LP-enabled corpus class (the bench successor's
contract), any bench-side change (the submodule is untouched), the
release-matrix registration (the researcher session carries it), and the
workspace-level CLAUDE.md update (outside this repo's write scope).

## Repo Mode

Private. Commit messages carry no tooling attribution; no plan/tmp artifacts
staged. Single consolidated commit at close per the standing doctrine.

## Document Overrides

| Document | Rule Overridden | Reason |
|----------|----------------|--------|

*(empty — zero tolerance; the bench-side release registration named in the
draft is not this repo's document and needs no override row.)*

## Risks

| Risk | Impact | Mitigation |
|------|--------|------------|
| The zicfilp-only NEMU pairing is unprobed (D3) | panics or works — both recorded; a mid-boot hang publishes nothing (124 path) | the venue boots and reports, never refuses; `build/<lane>/run.log` is the hang's evidence; never re-run blind |
| The probe's prctl interface vs the sysroot headers | the GCC 16 sysroot's prctl.h lacks the CFI prctls (measured); a hand-guessed number collides with live prctls and can print a false GO (prctl(77,1) succeeds as PR_TIMER_CREATE_RESTORE_IDS) | the probe carries `#ifndef` fallbacks sourced from the pinned kernel header; the scripted gate greps the kernel tree's prctl.h for the exact names/values; the probe prints rc+status+errno |
| Plain-class record-identity on an advertising platform (D0) | if the advertisement alone perturbs any record, a load-bearing assumption falls | stop-and-diagnose, never re-run; the kernel enables LP/SSE per-thread via prctls, so nothing arms — but the measurement is the point |
| The raw flag leaking into bench child makes | `enable_riscv64_cfi=zicfilp` in the recipe environment silently arms the guest scheduler build of a plain-class lane | the sanitize contract: prepare.sh unsets it; both scheduler cross-builds `env -u` it; the corpus toolchain post-asserts catch a wrong-class corpus at deploy |
| Lane-name sprawl (four new names across every accept-list, usage string and die hint) | a missed site = a silent lane refusal or a stamp that never publishes | the scripted gate asserts every whitelist + pairing + hint form; `version_stamp.sh`'s refused-stamp exit-2 is silent by design (run wrappers run under `set +e`), so the gate checks `compare_lanes.py` would report the lane absent |
| The `=yes` alias surface | an old boolean invocation must keep working | `=yes` maps to `both`; the scripted gate asserts the alias lane name and the unchanged plain-lane recipe shape |
| Rollback | a bad Step 1 lands in the tree | single-commit revert of the cycle's commit; lane trees under `build/` are generated (a stale lane tree is removed by its `clean`); no stamps or pins move; the removed `QEMU_CPU_RISCV64_CFI` line is one env.sh line to restore |

## Proposed Changes

Each step includes verification checks tagged per Prime Directive 4.
`(auto)` = mechanical, coder self-verifies. `(scripted)` = deterministic
multi-step, coder runs the provided script.

1. **Step 1:** The valued flag, the per-condition pins and forwarding, the
   lane names, the pairing rules, the probe payload, the init hook, and
   the stamp line (thirteen files; full per-file anchors in Guidance for
   Coder).
   → coder verify (auto): the anchor greps, `bash -n` × 10, py_compile,
     and the seven `make -n` composition/refusal probes listed above.
   → coder verify (scripted):
     `./tmp/verification/2026-11-26-env-granular-cfi-platforms-step1.py`
     — exit 0 (RED baseline 2026-11-27, post-audit recalibration: 37 FAIL
     / 14 PASS against the pre-change tree; the PASS set is the two
     stability probes, the kernel-header fact, the interposer
     canonical-order stability, and ten `bash -n` checks; script frozen
     since).

2. **Step 2:** The four boots (D0 canary, D1 zicfiss-identity, D2 venue
   zicfiss, D3 pairing probe) + the identity/readiness assertions + the
   `--registry-pin` gate + fingerprint checks + the stale-battery
   retirement investigation (one lane at a time, detached with logs).
   → tester verify: the gate script
     `./tmp/verification/2026-11-26-env-granular-cfi-platforms-gate.py`
     exit 0 with every assertion PASS (the carved-out record exempt); the
     readiness fact, the D3 outcome, and the retirement dispositions
     recorded in the tester session report either way they land.

3. **Step 3:** Documentation sync and close-out (planner-owned; carries
   the measured D3 outcome and the readiness fact into README + doc/ +
   this repo's CLAUDE.md).
   → Evidence: the doc-sync sweep's grep output + the five-file diff; the
     caveat text quotes the measured D3 outcome and the readiness fact
     verbatim from the tester report.

## Guidance for Planner

**Documentation sync and close-out (Step 3, after the tester round — the
caveat text carries D3's measured outcome and the readiness fact):**

- **Files to modify:** `./README.md`, `./doc/lanes.html`,
  `./doc/architecture.html`, `./doc/content.html`, `./CLAUDE.md`.
- `./README.md` — the lane bullets + Usage synopsis
  (`[enable_riscv64_cfi=<zicfiss|zicfilp|both|yes>]` replacing the
  boolean `[enable_riscv64_cfi=yes]`) + Usage table rows for the four new
  lanes; the Pins table gains `QEMU_CPU_RISCV64_CFI_BASE` and drops the
  bare `QEMU_CPU_RISCV64_CFI` row; the **present-tense lane-set claims**
  the audit named (the default-lane-set and gate-enumeration sentences,
  the "two armed variants" phrasing, the output-layout per-lane
  enumerations) are re-written to the condition matrix; the CFI-variant
  caveat text re-scopes from a boolean to conditions, carrying the
  measured D3 outcome and the readiness fact; the "advertising DT plus a
  non-Zicfiss interpreter is a boot panic" claim is re-scoped to its
  measured scope (both-advertisement panic measured 2026-11-17;
  zicfilp-only outcome = D3's finding); `versions.txt`'s
  `cfi-extensions:` line is a documented output change; exact lane-count
  sentences are rewritten behavior-first (the doc rule: no maintained
  counts).
- `./doc/lanes.html` — per-lane reference for the four new lanes; the pin
  rationale (BASE pin replacing the both-form; `CFI_EXTENSIONS`; the
  pairing rules incl. the probe; the two-channel canonical-order note);
  the condition matrix.
- `./doc/architecture.html` — the valued flag in the dispatch story; the
  empty/absent `--enable-flag` wording for the zicfilp-only lanes
  (absent ≠ the usage-error empty value).
- `./doc/content.html` — lane table.
- `./CLAUDE.md` (this repo) — Purpose (lane set + valued flag), Rules and
  Commands (`enable_riscv64_cfi=<value>` spelling; the zicfilp-only
  plain-class + probe note), Structure (the venue/lane text the lane-set
  rule names), the arming-chain paragraph re-scoped to conditions.
- **Doc-sync sweep:** `git grep` every changed identifier
  (`enable_riscv64_cfi=yes` invocations, `QEMU_CPU_RISCV64_CFI` mentions,
  lane-name literals, GCC-16-serves-which-lane phrasings) across doc
  surfaces and archived-plan claims; no exact lane counts introduced.
- The workspace-level `../CLAUDE.md` (outside this repo) carries the
  lane-set growth too — out of this plan's write scope; surface it to
  the researcher session at close-out.
- The bench successor (`tmp/plans/2026-11-26-bench-lp-enabled-class.md`,
  same pass) is gated twice: on this cycle's D0 readiness fact and on its
  own musl-CFI Step-1 gate. Do not schedule its corpus re-runs before
  both. The readiness fact and the D3 outcome ride this plan's Final
  Results. Its Step-2 blob must use the SAME measured interface this
  plan's probe uses (`PR_SET_CFI`/`PR_GET_CFI` with
  `PR_CFI_BRANCH_LANDING_PADS`) — the corrected interface note has been
  added to that draft.
- The release-matrix registration (default / zicfiss / zicfilp / both) is
  the consumer of this cycle + the bench successor; the researcher
  session carries it with the user.

## Commit Log

- cd0ffc0 — 2026-11-27 — Select CFI platform conditions per lane instead of a single armed variant

## History

| Date | Event | Conclusion | Dismissed |
|------|-------|------------|-----------|
| 2026-11-26 | Drafted v1 | Researcher session, from the release-matrix discussion, the pin/interposer reads, and the kernel-independence analysis | — |
| 2026-11-26 | Restructured v2 (planner) | Exploration verified every draft claim against code; folded in seven findings incl. stage_corpus.sh as a ninth+ source file, the `CFI_EXTENSIONS`/`CORPUS_TOOLCHAIN` decomposition, gcc-13 corpus for D0's identity, the `--registry-pin` gate topology, D3's outcome-conditional gate, the tracked probe location (user decision on open question Q1), and the init-hook mechanics; plan restructured to the template | — |
| 2026-11-27 | Mega-audit (pre-implementation, 1 iteration) | 58 findings: 7 High / 27 Medium / 24 Low; report at [./tmp/reports/2026-11-26-env-granular-cfi-platforms-mega-audit-2026-11-27.json](./tmp/reports/2026-11-26-env-granular-cfi-platforms-mega-audit-2026-11-27.json); all 7 High + 25 Medium fixed in the v3 rewrite (the probe re-specified against the measured PR_GET_CFI=80/PR_SET_CFI=81 interface — no INDIRECT_BR_LP prctls exist in kernel 7.3.4 and the guessed 77/78/79 collide with live prctls (false-GO hazard); the make-flag-export sanitization contract; the unsatisfiable gate assertions fixed and re-calibrated; the forwarding shape made conditional; the canonical interposer order pinned; the D1 jitter carve-out armed in the gate spec; the CORPUS_TOOLCHAIN contract unified NEMU-side; the dead both-form pin removed; twelve-vs-thirteen file count and the duplicate planner section fixed); 2 Medium re-classified into the fixes' scope (stage_corpus wording, CLAUDE.md Structure); 0 High remain — no re-audit | [stamp-layer-validation](./tmp/reports/2026-11-26-env-granular-cfi-platforms-mega-audit-2026-11-27.json), [stderr-interpolation](./tmp/reports/2026-11-26-env-granular-cfi-platforms-mega-audit-2026-11-27.json) |
| 2026-11-27 | Step-1 gate re-calibrated | Post-audit script corrections (trailing-space assertion, init-order anchor, prctl interface, canonical-order flip, sanitize/corpus-assert/env.sh shape assertions, timeout/collector/ISA-fit checks) re-proven RED: 37 FAIL / 14 PASS against the pre-change tree, exit 1; the PASS set is all stability/environment facts; script frozen from here | — |
| 2026-11-27 | Implementation round 1 (coder) — blocked before implementation; retry not consumed (exit 0 with report, a legitimate pre-implementation block) | The coder verified the plan's measured facts (kernel CFI interface, sysroot header gap, GCC16-crt1 ISA subset, stage_corpus sanitize presence, bare-pin consumer census), reproduced the gate calibration exactly (14/51), then blocked on the mandated `$BUSYBOX_ROOT/bin/timeout` literal — the pinned busybox installs the applet at `usr/bin/timeout` (measured); zero files touched; [issue filed and resolved in this revision](./tmp/reports/2026-11-26-env-granular-cfi-platforms-busybox-timeout-applet-path.json) (probe-leg literal → `usr/bin/timeout`, env.sh comment caution added, stage_corpus sanitize bullet simplified, gate literal tightened — RED re-proven 37 FAIL / 14 PASS, counts unchanged) | — |
| 2026-11-27 | Implementation round 2 (coder) — SUCCESS | Step 1 complete across all thirteen files; the frozen gate exits 0 (51/51 PASS, was 14/51 RED); the seven make -n probes and py_compile verified; the CPU composition verified standalone (zicfiss / zicfilp / both forms byte-correct, the both form byte-identical to the removed pin); benchmark submodule untouched and clean at the pin; no new issues — the report's two notes folded into this revision (the standalone-unset wording now matches the gate; the ISA-fit anticipation added to tester D0); [report](./tmp/reports/2026-11-26-env-granular-cfi-platforms-coder-2026-11-27-2.json) | — |
| 2026-11-27 | Implementation round (tester) — failed round; retry used (1) | Launcher timeout: killed after 3600s (launched without --timeout; cap default applied) — but the round had landed the substance: all four boots published stamps (run-status ok, correct cfi-extensions lines; D3 BOOTED — the pairing probe is viable) and the gate script exists; killed before the gate run, the retire dispositions and the report; fault check: launcher timeout, transcript normal; the relaunch is sequenced after the probe fix (the gate must read the fresh D0 stamp), consuming this retry then | — |
| 2026-11-27 | Revision (planner): probe rework + the D0 crash adjudication | The D0 crash is the measurement's own success — SET(ENABLE\|LOCK) SUCCEEDED on zicfilp-only (GO in substance) and the uninstrumented probe died at its next indirect call, stdout buffer lost; host repro of the same binary clean (probe-binary defect ruled out); Issue [probe-uninstrumented-lp-suicide](./tmp/reports/2026-11-26-env-granular-cfi-platforms-probe-uninstrumented-lp-suicide.json) filed Fix Planned; the probe spec gains the fork-isolated arming shape (parent GET-only, child arms via raw write(2) prints, raw exit_group, GO(CLEAN)/GO(FCFI)/NO-GO verdicts); tester D0 bullet carries the verdict vocabulary; the tester retry waits for the coder fix so the gate reads the fresh D0 stamp | — |
| 2026-11-27 | Implementation round 3 (coder) — SUCCESS | The probe rework landed per the revised execution shape, one file touched; the frozen gate stays 51/51 PASS; the coder's pipe-record addition is a sound necessity (the child always exits 0 on the SET-fail path, so exit status alone cannot carry SET rc/errno past an enforcement death); issue probe-uninstrumented-lp-suicide flipped Resolved; [report](./tmp/reports/2026-11-26-env-granular-cfi-platforms-coder-2026-11-27-3.json) | — |
| 2026-11-27 | Implementation round 2 (tester, the retry) — gate 17/20, two blocking findings, all carrier work VERIFIED | D0 re-run clean (new stamp 20261126T185417Z, 246 records); D3 BOOTED (the plain pairing on zicfilp-only is viable — record-identical to riscv64-nemu/20261124T185123Z); every fingerprint PASS; compare_lanes --registry-pin gate exit 0 with zero findings; D0/D3 identity exact; two escalations: (1) D1/D2 identity fails on cfi-return-to-parent-non-call-site-by-vfunc (new=0 vs 0eb79b6-era 1) — proven an armed-lane EPOCH change, NOT advertisement (the same-pin diagboth at 8d07b2a5 reads 0 too, so zicfiss-only ≡ both HOLDS); (2) the probe's armed child still dies SEGV_CPERR before its SET record — GO in substance, verdict NO-GO(STATE); all four retire candidates confirmed obsolete (deletions ride the close-out hand-off); [report](./tmp/reports/2026-11-26-env-granular-cfi-platforms-tester-2026-11-27.json) | — |
| 2026-11-27 | User adjudication + revision: investigate the epoch move; probe CPERR fix | The vfunc epoch flip goes to MEASUREMENT before any gate change (user decision 2026-11-27, rejecting both the exception-class carve and the same-pin re-baseline for now); the investigation (I1 registry/delta read, I2 binary-identity hash across pins, I3 runtime stability) rides the tester's next round; the probe verdict fix (waitid + si_code==SEGV_CPERR → GO(FCFI)) rides the coder's; both blocked findings now carry Fix Planned / Investigating rows | — |
| 2026-11-27 | Implementation round 4 (coder) — blocked before implementation; retry not consumed (exit 0 with report) | The mandated `waitid`+`si_code==SEGV_CPERR` mechanism is unreachable: at the pinned kernel waitid synthesizes si_code to CLD_EXITED/CLD_KILLED/CLD_DUMPED (kernel/exit.c:1294-1306, fault sub-codes never surface), so the amendment verbatim would re-produce NO-GO(STATE) while its own token-grep would still pass — a measured plan defect; zero files touched (the tree stays at the round-3 verified-green state); the amendment corrected to the reachable wstatus-path verdict (SIGSEGV → GO(FCFI) incl. no-record; SIGSEGV+record-set_rc≠0 stays NO-GO(STATE)); [report](./tmp/reports/2026-11-26-env-granular-cfi-platforms-coder-2026-11-27-4.json) | — |
| 2026-11-27 | Implementation round 5 (coder) — SUCCESS | The corrected verdict logic landed on the waitpid wstatus path exactly per the amended shape (SIGSEGV → GO(FCFI) including the no-record case, with the armed/unarmed discriminator comment; SIGSEGV+record-set_rc≠0 → NO-GO(STATE)); one source file; the frozen gate stays 51/51 PASS; [report](./tmp/reports/2026-11-26-env-granular-cfi-platforms-coder-2026-11-27-5.json) | — |
| 2026-11-27 | Implementation round 3 (tester) — the readiness fact measured GO; the epoch mechanism delivered; two plan-level findings | D0 re-run clean (stamp 20261126T232958Z; lpprobe.out verdict **GO(FCFI)** — the kernel LP prctl works on a zicfilp-only advertisement; boot.log SEGV_CPERR at glibc's ifunc'd __strlen_vector); the epoch investigation: bytes byte-identical across pins (I2 sha256), the delta registry-only (I1), all six post-Step-1 armed samples 0 vs all 13 pre-8d07b2a5 stamps across 8 pins 1 (I3 + census) — an epoch-level runtime-manifestation step, not jitter; the disposition returned to the user; second finding: the 4-part lpprobe-chain fingerprint is unsatisfiable as specified (no libc-mediated record can follow the armed SET) — filed lpprobe-chain-post-arm-unreachable; gate 17/20 (the two vfunc identity rows + the chain fingerprint); all four retire candidates confirmed obsolete; [report](./tmp/reports/2026-11-26-env-granular-cfi-platforms-tester-2026-11-27-2.json) | — |
| 2026-11-27 | User adjudication + revision: exception-class carve; fingerprint re-scope; provenance deferral | The vfunc record joins the exception-class set (user decision 2026-11-27, on the measured mechanism — bytes excluded, epoch-level step, registry-declared structural looseness); the lpprobe-chain fingerprint re-scoped to the reachable lines (GET(pre), child-outcome, verdict, exit 0) with boot.log's code 0xa as the enforcement proof (the 4-part chain is unreachable by construction); the kernel-Image stamp-provenance gap filed as a standalone deferral [defer-issue-kernel-image-stamp-provenance](./tmp/reports/defer-issue-kernel-image-stamp-provenance.json) (not adopted — a stamp-format change is a separate harness cycle); both issues flipped Resolved; the final gate amendment rides tester round 4. Resolved 2026-12-09 by plan 2026-12-09-env-stamp-kernel-provenance: the '# kernel' stamp section landed in both riscv64-family run legs (fail-loud, NEMU deploy-meta anchored); T1/T2 proved it end-to-end on both venues | — |
| 2026-11-27 | Implementation round 4 (tester) — SUCCESS, 20/20 | The gate amendment landed exactly as mandated, no source file touched: (i) `cfi-return-to-parent-non-call-site-by-vfunc` carved into both identity rows (the epoch flip accepted and RECORDED, never a FAIL); (ii) the lpprobe fingerprint re-scoped to the reachable chain + boot.log's `code 0xa`. Full gate over the four newest stamps: 20/20 PASS, exit 0 (was 17/20) — compare_lanes `--registry-pin` zero findings, all four identity rows PASS with exactly the carved divergence recorded, every carrier fingerprint PASS, re-scoped chain PASS (D0: GO(FCFI), boot.log 0xa at 0x1ef54); the frozen Step-1 gate stays 51/51; [report](./tmp/reports/2026-11-26-env-granular-cfi-platforms-tester-2026-11-27-3.json) | — |
| 2026-11-27 | Step 3 (planner): documentation sync landed; doc-sync sweep run | Five surfaces updated: README (lane bullets → the condition matrix + the LP-probe bullet; Usage synopsis/flag paragraph/table rows; output layout; `cfi-extensions:` documented; Pins — CPU-models row composed from `QEMU_CPU_RISCV64_CFI_BASE`, CFI-toolchain row re-scoped, guest-kernel row de-counted, bench-row lane claims de-counted/dated; caveats — the vfunc epoch carve paragraph, the new condition-matrix bullet carrying D3 boots-not-panics + readiness GO(FCFI) + the chain re-scope); doc/lanes.html (condition-matrix section rewrite: the three-thing decomposition, per-extension advertisement safety, the LP probe's full contract, the two-channel canonical-order note, the sanitize contract; the venue variant paragraph re-scoped to CORPUS_TOOLCHAIN; lane table row; dates); doc/architecture.html (valued-flag dispatch paragraph; absent-vs-empty `--enable-flag` wording; armed-condition phrasing; dates); doc/content.html (two condition-lane table rows; dates); ./CLAUDE.md (Purpose condition-matrix text; Commands valued-flag paragraph + re-scoped panic claim; dump/deploy-first de-counted; arming-chain bullet re-scoped). Sweep: stale `enable_riscv64_cfi=yes`, bare `QEMU_CPU_RISCV64_CFI`, "two armed variants", "both variants" all cleared from live surfaces (archived 2026-11-17 plan's mentions are its own era's record, untouched); no new exact lane counts introduced; post-doc both gates re-run green (51/51, 20/20); HTML tag-balance verified on all three pages. Accepted residual: stage_corpus.sh's two sanitize comments keep the `=yes` spelling — a still-valid alias form, and the planner profile denies scripts/** edits | — |
| 2026-11-27 | Review (Phase 6) — verdict "Issues found — non-blocking" (0 Critical, 4 Warning, 6 Suggestion); both gates re-run green during review | [Report](./tmp/reports/2026-11-26-env-granular-cfi-platforms-review-2026-11-27.json). All four adjudicated dispositions verified faithfully implemented; the mega-audit's six hunches confirmed/refuted with measurement (A confirmed-with-residual: the probe execs off the 9p share, two clean boots, novel path kept; B/C/D/E refuted; F confirmed landed with a theoretical fit residual); report-status drift reconciled post-review (all seven plan-scoped issue reports flipped Resolved; the two orphan intermediate reports annotated to their canonical Issue Log rows); doc-side findings fixed immediately by the planner (W4: the venue zicfilp Usage row's probe clause dropped; S1: the `cfi-extensions` stamp-line claim scoped to condition lanes in README + lanes.html — plain stamps carry no line, measured; S6: lanes.html's sanitize sentence narrowed to the sites that hold, corpus build named as the LANE_FLAG channel); gates re-run green post-fix (51/51, 20/20) | [warning-selects-both-lane](./tmp/reports/2026-11-26-env-granular-cfi-platforms-review-2026-11-27.json) W1 — a trailing-space value (`enable_riscv64_cfi="zicfiss "`) passes the word-split validation and silently selects the both lane (measured: `make -n` shows `riscv64-cfi`, `CFI_EXTENSIONS=zicfiss,zicfilp`); needs one `$(strip …)`; [warning-stage-corpus-raw-flag-leak](./tmp/reports/2026-11-26-env-granular-cfi-platforms-review-2026-11-27.json) W2 — the [3/5] corpus build's `unset MAKEFLAGS MFLAGS ARCH` does not clear the raw `enable_riscv64_cfi`, so make's command-line export rides into the child makes; inert only because the bench guard's check is exact `==yes` (contract gap, measured); [warning-lpprobe-set-record-lost](./tmp/reports/2026-11-26-env-granular-cfi-platforms-review-2026-11-27.json) W3 — child_set_line mirrors before emitting the pipe record and the mirror's strlen is the fatal libc call, so the SET record never reaches the parent (the pipe's die-proof purpose undelivered for the SET stage; verdict unaffected — GO(FCFI) comes from the wstatus path); [suggestion] S3 stage_corpus `none:*` accepts the absent flag on armed lanes too; S4 lpprobe wr() drops short writes (a truncated SET-failure record degrades to GO(FCFI)); S5 stale rec_emit comment; S2 env.sh blanket boot-panic comment not scoped to zicfiss (env.sh is code surface — planner cannot edit). Warnings/Suggestions acknowledged as non-blocking observations; fix-or-defer is the user's call at approval |

| 2026-11-27 | User approval: accept and commit | The four code-side Warnings are accepted as recorded observations (no final coder round) — user decision 2026-11-27 at the Final Results presentation; the implementation is approved for commit via `/update-and-commit` (13 source files + the new tracked probe + 5 doc surfaces; the retire hand-off sweeps `retire_inventory` and the seven Resolved issue reports; the standalone deferral stays on disk) | — |

## Plan Metadata

```json
{
  "plan_id": "2026-11-26-env-granular-cfi-platforms",
  "created": "2026-11-26",
  "status": "draft",
  "steps": ["Step 1: The valued flag, per-condition pins, forwarding, lane names, pairing rules, probe payload, init hook, stamp line", "Step 2: The four boots + identity/readiness assertions + gate + fingerprints + retirement investigation", "Step 3: Documentation sync and close-out"],
  "coder_files": ["./env.sh", "./Makefile", "./scripts/riscv64/run.sh", "./scripts/riscv64/build_image.sh", "./scripts/riscv64/guest/init", "./scripts/riscv64/guest/lpprobe.c", "./scripts/riscv64_nemu/prepare.sh", "./scripts/riscv64_nemu/run.sh", "./scripts/riscv64_nemu/venue/dtc-cfi.sh", "./scripts/riscv64_nemu/venue/build-image.sh", "./scripts/common/version_stamp.sh", "./scripts/common/compare_lanes.py", "./scripts/common/stage_corpus.sh"],
  "tester_files": ["./tmp/verification/2026-11-26-env-granular-cfi-platforms-gate.py", "./tmp/verification/2026-11-26-env-granular-cfi-platforms-step1.py"],
  "doc_files": ["./README.md", "./doc/lanes.html", "./doc/architecture.html", "./doc/content.html", "./CLAUDE.md"],
  "verification_scripts": ["./tmp/verification/2026-11-26-env-granular-cfi-platforms-step1.py", "./tmp/verification/2026-11-26-env-granular-cfi-platforms-gate.py"],
  "retire_inventory": [
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-step1.py",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-gate.py",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-boots.sh",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-boots.log",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-boots.log.done",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-d0.log",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-d0rerun.sh",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-d0rerun.log",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-d0rerun.log.done",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-d0rerun3.sh",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-d0rerun3.log",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-d0rerun3.log.done",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-d1.log",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-d2.log",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-d3.log",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-diag.py",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-diagboth.sh",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-diagboth.log",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-diagboth.log.done",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-epoch-census.py",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-epoch-i1.py",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-epoch-i2.py",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-identity-probe.py",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-i3.sh",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-i3.log",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-i3.log.done",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-gate-comparison/",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-grep.mk",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-probe.mk",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-runboots.mk",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-rund0rerun.mk",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-rund0rerun3.mk",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-rundiag.mk",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-runi3.mk",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-runpy.mk",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-wait.mk",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-wait3.mk",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-waitdiag.mk",
    "./tmp/verification/2026-11-26-env-granular-cfi-platforms-waiti3.mk",
    "./tmp/reports/2026-11-26-env-granular-cfi-platforms-mega-audit-2026-11-27.json",
    "./tmp/reports/2026-11-26-env-granular-cfi-platforms-review-2026-11-27.json",
    "./tmp/reports/2026-11-26-env-granular-cfi-platforms-coder-2026-11-27.json",
    "./tmp/reports/2026-11-26-env-granular-cfi-platforms-coder-2026-11-27-2.json",
    "./tmp/reports/2026-11-26-env-granular-cfi-platforms-coder-2026-11-27-3.json",
    "./tmp/reports/2026-11-26-env-granular-cfi-platforms-coder-2026-11-27-4.json",
    "./tmp/reports/2026-11-26-env-granular-cfi-platforms-coder-2026-11-27-5.json",
    "./tmp/reports/2026-11-26-env-granular-cfi-platforms-tester-2026-11-27.json",
    "./tmp/reports/2026-11-26-env-granular-cfi-platforms-tester-2026-11-27-2.json",
    "./tmp/reports/2026-11-26-env-granular-cfi-platforms-tester-2026-11-27-3.json"
  ],
  "repo_mode": "Private",
  "document_overrides": [],
  "flag": "enable_riscv64_cfi=zicfiss|zicfilp|both (=yes alias -> both)",
  "condition_carriers": {"CFI_EXTENSIONS": "zicfiss|zicfilp|zicfiss,zicfilp (Makefile-composed, recipe-forwarded when non-empty)", "CORPUS_TOOLCHAIN": "gcc13|gcc16 (NEMU-side only: prepare.sh exports, venue build-image consumes)"},
  "new_lanes": ["riscv64-cfi-zicfiss", "riscv64-cfi-zicfilp", "riscv64-nemu-cfi-zicfiss", "riscv64-nemu-cfi-zicfilp"],
  "lane_runs": 4,
  "kernel": "one pinned version/config; the two new venue lanes rebuild their per-OUT images from the shared tarball cache (no re-pin, no config change)",
  "probe_interface": "PR_GET_CFI=80 / PR_SET_CFI=81 with PR_CFI_BRANCH_LANDING_PADS (measured: kernel/sys.c + arch/riscv/kernel/usercfi.c of the pinned 7.3.4 tree; NO INDIRECT_BR_LP prctls exist)",
  "measures": ["zicfiss-only == both (record identity)", "kernel LP prctl on zicfilp-only advertisement (readiness fact)", "zicfilp-only NEMU pairing (guarded probe)"],
  "reference_stamps": {"riscv64": "results/riscv64/20261124T183353Z", "riscv64-cfi": "results/riscv64-cfi/20261124T184614Z", "riscv64-nemu": "results/riscv64-nemu/20261124T185123Z", "riscv64-nemu-cfi": "results/riscv64-nemu-cfi/20261124T185709Z"},
  "gate_mode": "--registry-pin <env.sh BENCH_COMMIT> (reference stamps at 0eb79b6, new stamps at the current pin); mts-write-after-free-stack exception-class carve-out",
  "successor": "tmp/plans/2026-11-26-bench-lp-enabled-class.md (gated on D0 readiness + its own musl gate; its blob uses the same measured CFI prctl interface)",
  "free_mode_assessment": "Operable non-free; free-mode Uncertain on the guest-boot class (D0 is a boot and fails fast)"
}
```

## Immediate Actions

**User (close-out):**
- ~~Approve or amend~~ **APPROVED 2026-11-27 — "Accept and commit"**: the four
  code-side Warnings stay recorded observations (no final coder round).
- `/update-and-commit` (now running): 13 source files + the new tracked
  `scripts/riscv64/guest/lpprobe.c` + 5 doc surfaces; the plan archives;
  the retire hand-off sweeps `retire_inventory` and the seven Resolved
  issue reports; `defer-issue-kernel-image-stamp-provenance.json` stays on
  disk (open, standalone).
- Researcher-session hand-offs at close-out: the workspace-level `../CLAUDE.md`
  carries the lane-set growth (outside this repo's write scope); the bench
  successor (`tmp/plans/2026-11-26-bench-lp-enabled-class.md`) is unblocked by
  the measured readiness GO(FCFI) but still gated on its own musl Step-1 gate.

**Tester:** none — all rounds complete. **Coder:** none — the review Warnings
are accepted as recorded (user decision 2026-11-27).

## Audit Accumulation

| Counter | Value | Last Updated |
|---------|-------|--------------|
| issues_resolved_since_audit | 5 | 2026-11-27 |
| steps_changed_since_audit | 7 | 2026-11-27 |
| files_changed_since_audit | 0 | 2026-11-27 |

## Documentation

Doc surfaces this plan owns: `README.md`, `doc/lanes.html`,
`doc/architecture.html`, `doc/content.html`, `./CLAUDE.md` — see Guidance
for Planner (Step 3, after the tester round; the caveat text carries the
measured D3 outcome and the readiness fact).

## Final Results

**COMPLETED 2026-11-27** — awaiting user approval to commit. All three steps
landed; every Issue Log row Resolved; both frozen gates green on the final
tree; Phase 6 review verdict non-blocking.

**What landed (Step 1):** the CFI platform dimension is a valued flag —
`enable_riscv64_cfi=<zicfiss|zicfilp|both>` (`=yes` alias → both), refused
elsewhere — decomposed at dispatch into the lane name (`riscv64-cfi` keeps the
both name; four new condition lanes `-cfi-zicfiss`/`-cfi-zicfilp` on both
families), the bench-class carrier `ENABLE_FLAG` (absent, not empty, on the
zicfilp-only lanes) and the advertisement carrier `CFI_EXTENSIONS` (forwarded
only when non-empty). The qemu CPU request composes from the new
`QEMU_CPU_RISCV64_CFI_BASE=rva23s64` pin (the bare both-form pin removed); the
venue interposer takes the same carrier in its canonical zicfilp-first order;
the venue's image builder asserts the compiled DTB carries exactly the
condition's list; the venue's zicfilp-only condition pairs the plain pinned
interpreter and derives `CORPUS_TOOLCHAIN` (gcc13) while the armed conditions
keep NEMU-cfi and gcc16. Every bench-side make is sanitized against make's
command-line-variable export. Thirteen files + the new tracked probe
`scripts/riscv64/guest/lpprobe.c` (fork-isolated arming, raw-write reporting,
waitpid-wstatus verdict, exit-0-always).

**What was measured (Step 2):** four condition boots, all run-status ok, 246
records each. (1) *zicfiss-only ≡ both* — record-identical on both venues at
the same pin. (2) *zicfilp-only ≡ plain* — record-identical; and the venue
zicfilp lane **booted cleanly** under the plain pinned interpreter (D3): the
2026-11-17 boot panic is scoped to an advertisement naming `zicfiss` in front
of an interpreter without the `ssp` CSR, not to a zicfilp-only advertisement.
(3) **The readiness fact: GO(FCFI)** — the kernel LP prctl
(`PR_GET_CFI=80`/`PR_SET_CFI=81`, selector `PR_CFI_BRANCH_LANDING_PADS`) arms
and enforces landing pads on a zicfilp-only advertisement (D0 stamp
`20261126T232958Z`; the uninstrumented probe child died SEGV_CPERR code 0xa at
glibc's ifunc'd `__strlen_vector` — the enforcement proof). This unblocks the
bench successor `tmp/plans/2026-11-26-bench-lp-enabled-class.md` (still gated
on its own musl Step-1 gate; its blob must use this same measured interface).
(4) *The vfunc epoch step:* `cfi-return-to-parent-non-call-site-by-vfunc`
stepped 1→0 at the bench-pin boundary — bytes excluded (I2), delta
registry-only (I1), not jitter (I3 + census: 13 pre-boundary stamps across 8
pins = 1, all six post-Step-1 samples = 0); adjudicated by the user into the
gate's exception-class carve alongside `mts-write-after-free-stack`.

**Gates:** Step-1 frozen gate 51/51 PASS (RED-calibrated 37 FAIL / 14 PASS
pre-change); Step-2 gate 20/20 PASS over the four newest stamps
(`compare_lanes --registry-pin 8d07b2a5…`, per-record identity with the two
exception-class carves, carrier fingerprints, the re-scoped lpprobe chain +
boot.log enforcement proof).

**Documentation (Step 3):** README, doc/lanes.html, doc/architecture.html,
doc/content.html and this repo's CLAUDE.md re-scoped to the condition matrix;
the panic claim narrowed to its measured scope; the readiness fact, D3
outcome, vfunc mechanism + carve and chain re-scope carried into the caveats;
stale identifiers swept; no maintained lane counts introduced.

**Review (Phase 6):** [non-blocking](./tmp/reports/2026-11-26-env-granular-cfi-platforms-review-2026-11-27.json)
— 0 Critical, 4 Warning, 6 Suggestion. Doc-side findings (W4, S1, S6) fixed
immediately and the gates re-certified green; report-status drift reconciled
(all seven issue reports Resolved; two orphan intermediates annotated to their
canonical rows). The four code-side Warnings ride as recorded observations in
the review History row (the `$(strip …)` trailing-space-lane-selection gap;
the stage_corpus `[3/5]` build's unset not naming the raw flag — inert via the
bench guard's exact `==yes` check; the lpprobe SET record lost to the
mirror-first order — verdict unaffected): fold into one final coder round or
accept as recorded, at the user's discretion.

### Deferred issues

- [defer-issue-kernel-image-stamp-provenance](./tmp/reports/defer-issue-kernel-image-stamp-provenance.json)
  — ~~**Open, standalone, not adopted by this plan** (a stamp-format change
  across the riscv64 family's collectors is a separate harness cycle). Stamps
  record firmware + emulator hashes but not the guest kernel Image sha256; the
  gap is why the vfunc epoch investigation could not exclude the kernel
  byte-wise from stamps alone. Any adopting plan adds the Issue Log row that
  retires it.~~ Resolved 2026-12-09 by plan 2026-12-09-env-stamp-kernel-provenance: the '# kernel' stamp section landed in both
  riscv64-family run legs (fail-loud, NEMU deploy-meta anchored); T1/T2 proved
  it end-to-end on both venues.

### Hand-offs surfaced at close-out

- The workspace-level `../CLAUDE.md` carries the lane-set growth (four new
  condition lanes + the valued flag) — outside this repo's write scope.
- The bench successor's gating facts: D0 readiness **GO** measured here; its
  own musl-CFI Step-1 gate is still the second key. Do not schedule its corpus
  re-runs before both.
- The release-matrix registration (default / zicfiss / zicfilp / both) is the
  consumer of this cycle + the bench successor; the researcher session carries
  it with the user.

**Cross-references to prior plans:** none — this cycle's deferral ledger
entries were all new (the env repo's ledger was empty at cycle start); no
prior-plan deferred issue was resolved by this implementation.
