# Plan: Pin the fix-carrying qemu 11.1.3 and re-stamp the riscv64 family — the translator-defect healing
**Project:** cpu-sec-test-env (lane dispatcher for cpu-sec-bench)
**Plan ID:** 2026-11-22-env-qemu-1113-restamp
**Created:** 2026-11-22

## Issue Log

| Issue | Status | Found | Resolved | Resolved By |
|-------|--------|-------|----------|-------------|
| [qemu-1021-sspopchk-translator-defect](./tmp/research/nemu-divergence-adjudication-2026-11-20.md) (research record) | Resolved | 2026-11-22 | 2026-11-22 | Steps 1–3 delivered: the env consumes the fix-carrying qemu 11.1.3 and the healed profile is the cycle's measured deliverable (all 38 moves on the mirror code, divergence 38 → 0); the research note stays as the durable adjudication record |
| bench-side registry realignment (the reverse of `92f7deb`) | Open (out of scope here) | 2026-11-22 | — | Rides the bench cycle after this one: the defect-era qemu-side declarations (calibrator 30s, wild-death families, the retracted peer-func 30, the open-ended residue space) go stale at the healed pin |
| [qemu-1113-configure-drops-virtfs](./tmp/reports/2026-11-22-env-qemu-1113-restamp-qemu-1113-configure-drops-virtfs.json) | Resolved | 2026-11-22 | 2026-11-22 | Plan rev 2 — the drop is `--without-default-features` disabling the auto `attr` option (detection skipped), NOT a missing host package (`libattr1-dev` is installed and unused; the glibc `sys/xattr.h` route serves). Step 1's configure gains `--enable-virtfs --enable-attr`; probe `tmp/verification/qemu-1113-attr-probe/` (config-host.h `#define CONFIG_VIRTFS`, CONFIG_LIBATTR undef) |
| [qemu-1113-binary-sha-has-no-stamp-writer](./tmp/reports/2026-11-22-env-qemu-1113-restamp-qemu-1113-binary-sha-has-no-stamp-writer.json) | Resolved | 2026-11-22 | 2026-11-22 | Plan rev 2 — suggested fix (a): `scripts/riscv64/run.sh` joins the coder file list and appends a `# emulator` section (path, `--version` line, `qemu-sha256:`) mirroring `scripts/riscv64_nemu/run.sh`'s writer; the stale rva23s64 attribution rides the same edits; STAMP_PACKAGES stays global (README caveat notes the `# emulator` section is authoritative for these lanes) |
| [capability-gate-tooth2-names-absent-fsdev-object](./tmp/reports/2026-11-22-env-qemu-1113-restamp-capability-gate-tooth2-names-absent-fsdev-object.json) | Resolved | 2026-11-22 | 2026-11-22 | Plan rev 3 — tooth 2 re-pointed at the CONFIG_FSDEV_9P-gated `fsdev_qemu-fsdev.c.o` (verified in the built tree); the absent name was planner-authored from round-1 evidence without source verification; dummy-stub non-discrimination noted |
| [gate-exit-0-not-1](./tmp/reports/2026-11-22-env-qemu-1113-restamp-gate-exit-0-not-1.json) | Resolved | 2026-11-22 | 2026-11-22 | Plan rev 4 — the premise corrected, not the harness: compare_lanes grades 0 clean unconditionally and `eb19132` already declares the healed non-zero codes, so an ooe gate is structurally blind to a heal landing on clean/declared codes. Measured: exit 0, ooe 0 everywhere, riscv64-cfi graded clean=212/declared=34 ≡ the NEMU mirror. The realignment deliverable is the declaration delta (38 stale era declarations, 0 undeclared healed codes, declared-30 delivery 12/19 vs era 1/19) in `tmp/verification/2026-11-22-env-qemu-1113-gate.json` |
| [probe-records-quote-process-exits](./tmp/reports/2026-11-22-env-qemu-1113-restamp-probe-records-quote-process-exits.json) | Resolved | 2026-11-22 | 2026-11-22 | Plan rev 4 — wording layer fixed: the probe battery's 64/34 are process exits the scheduler collapses (run-test.cpp:759-780: 32+value→0, 64→0, 65→2) while publishing the value in variables.json. Measured substance held: frame-size=4, stack-offset 2/2 — byte-identical as a dict to the NEMU mirror's variables; future plans phrase probe predictions as (recorded code, published variable) pairs |

## Guidance for Coder

- The defect: qemu ≤11.1.0's `trans_sspopchk` skips the PC-sync on the success path
  (upstream issue #4118, fixed by `6187f92`); under CF_PCREL a matching sspopchk
  poisons `pc_save` for the TB, corrupting subsequent PC-relative targets. Verified
  source-level (v10.2.1–v10.2.4 and v11.1.0 buggy; v11.1.1/v11.1.3 fixed) and
  behaviorally (qemu 11.1.3 built from the release tarball; the probe battery —
  poison-shape probes, both calibrators, an mss case — heals completely; see
  `tmp/research/nemu-divergence-adjudication-2026-11-20.md` Remedies §1).
- The workspace qemu is the Ubuntu distro package (`1:10.2.1+ds-1ubuntu3.3`); no
  point update can carry the fix. The riscv64 system lanes therefore consume a
  source-built qemu 11.1.3 from the pinned tarball, following the NEMU_DIR/NEMU_BIN
  pattern: the pin points into the generated tree, the binary's sha256 is recorded
  run-to-run (never pinned — build paths embed).
- Blast radius discipline: the defect is **riscv-translator-only**. `qemu-aarch64`
  (user mode, the aarch64 lanes via binfmt) is untouched and stays on the distro
  binary — `QEMU_PIN_VERSION` therefore SPLITS: the aarch64 guard in
  `scripts/aarch64/prepare.sh` asserts against its own variable. The NEMU lanes
  consume no qemu; x86_64 is native. The CHERI lanes build their own emulator
  (`scripts/cheri/build_emulator.sh`) and are idle.
- The build is offline: stage the tarball from `tmp/qemu-verify/` (already
  downloaded and sha256-verified), never fetch. The fresh extraction's
  `subprojects/dtc` wrap checkout is copied from the researcher's tree
  (`tmp/qemu-verify/qemu-11.1.3/subprojects/dtc`, at the wrap's pinned
  `b6910bec`) — meson would otherwise try to fetch it.
- **The configure line (rev 2) carries BOTH feature flags:**
  `--target-list=riscv64-softmmu --without-default-features --enable-fdt=internal
  --disable-werror --enable-virtfs --enable-attr`. Rationale (issue
  `qemu-1113-configure-drops-virtfs`, resolved): `--without-default-features`
  sets meson `auto_features=disabled`, which disables the auto `attr` option and
  skips qemu's libattr detection (`meson.build:1201`) — the virtfs gate
  (`meson.build:2341`) then dies with a misleading "requires libattr-devel"
  error. `--enable-attr` restores the detection, which succeeds on this host via
  the modern glibc route (`sys/xattr.h` probes link; `CONFIG_LIBATTR` stays
  undef — the installed `libattr1-dev` is irrelevant). Planner probe:
  `tmp/verification/qemu-1113-attr-probe/` (configure succeeded, config-host.h
  `#define CONFIG_VIRTFS` at line 410). Virtfs is a HARD requirement: both
  riscv64 lanes' run.sh pass `-fsdev local` + `-device virtio-9p-device`
  unconditionally (`scripts/riscv64/run.sh:149-156`) and the guest init
  hard-fails without the share mount.
- **Capability gate (rev 3, build cannot pass silently virtfs-less):** all
  three teeth assert on the pinned tree/binary — (1)
  `grep -q '^#define CONFIG_VIRTFS$' build/qemu-11.1.3/build/config-host.h`
  (the define carries no value — grep for the bare define); (2) the real
  backend object exists after the ninja build:
  `build/qemu-11.1.3/build/libsystem.a.p/fsdev_qemu-fsdev.c.o` — gated on
  `CONFIG_FSDEV_9P` in `fsdev/meson.build:3-7`, so only a 9p-capable build
  produces it (rev 3 correction: the previously named
  `fsdev_qemu-fsdev-dir.c.o` does not exist at this pin — issue
  `capability-gate-tooth2-names-absent-fsdev-object`; also non-discriminating:
  `fsdev_qemu-fsdev-dummy.c.o` is added to `stub_ss` unconditionally on
  linux/darwin/freebsd, so its presence is never evidence of a virtfs-less
  build); (3) the binary lists the device:
  `build/qemu-11.1.3/build/qemu-system-riscv64 -device help` output contains
  `virtio-9p-device`.
- Expected-benign shapes (not findings): `CONFIG_SLIRP` is undefined in this
  feature set — the lanes pass no `-net` options, qemu adds the default NIC
  only under `#ifdef CONFIG_SLIRP`, so boot.log carries a `nic ... has no
  peer` warning (system/vl.c guard verified); sphinx/docs disabled warnings
  and mkvenv setuptools deprecation warnings are non-fatal.
- env.sh is the only product file besides the one aarch64 guard line; the lane
  scripts already invoke `$QEMU_SYSTEM_RISCV64` (`scripts/riscv64/run.sh:149`) and
  the stamps inherit env.sh's pin section wholesale.
- **The riscv64 stamp's emulator identity (rev 2, issue
  `qemu-1113-binary-sha-has-no-stamp-writer`, resolved):** `scripts/riscv64/run.sh`
  joins the file list and appends a `# emulator` section to the stamp's
  versions.txt — the binary path, the `--version` first line, and
  `qemu-sha256: <hex>` — mirroring the NEMU lane's interpreter writer
  (`scripts/riscv64_nemu/run.sh:232`). Without it the stamp would record only
  the distro package version via STAMP_PACKAGES while running the built binary.
  The stale rva23s64 version attribution (`env.sh:167`, `run.sh:139` — "qemu
  10.2.1's named RVA23 profile") drops its version bind in the same edits; the
  profile claim itself stays.

## Guidance for Tester

- **Preflights:** the pinned binary exists, `--version` reports 11.1.3, its sha256
  matches the recorded value; the tarball in `build/downloads/` matches the pinned
  sha256; the capability gate re-asserts on the pinned binary (`CONFIG_VIRTFS`
  bare define, the `CONFIG_FSDEV_9P`-gated `fsdev_qemu-fsdev.c.o` object,
  `-device help` listing); the new stamp carries the
  `# emulator` section (`qemu-sha256:` matching the binary);
  `git -C benchmark rev-parse HEAD` equals `env.sh`'s `BENCH_COMMIT`
  (unchanged at `eb19132`) and the submodule is clean; all four build caches from
  the previous cycle still exist (kernel tarball, fw_jump, both NEMU platform
  trees — untouched by this cycle). Expected benign shape in boot.log: the
  `nic ... has no peer` warning (CONFIG_SLIRP undef) — recorded, never a stop.
- **Restamp order:** `riscv64` → `riscv64-cfi` (the only qemu-system consumers).
  Detach any leg that cannot fit the 600 s cap and poll to completion.
- **Plain-lane neutrality (hard assert):** the plain lane's corpus is unarmed —
  sspopchk never executes — so its 246 recorded codes must be **byte-identical** to
  `results/riscv64/20261120T105616Z`. Any drift stops the cycle (a qemu TCG
  cross-version behavior change would be a finding, not noise).
- **The healed-profile contract for riscv64-cfi** (measured 2026-11-22 at the same
  guest; `tmp/probes/nemu-div-2026-11-20/` battery):
  - Probe-verified records (rev 4 phrasing — (recorded code, published variable)
    pairs; the probe battery's raw process exits 64/34 are collapsed by the
    scheduler's set-var contract, run-test.cpp:759-780, and can never appear in
    results.json): `acc-get-frame-size` → recorded 0 with `frame-size=4`
    (the probe's temp-file set-var success); `acc-get-ra-offset-v-p-g1` →
    recorded 0 with `stack-offset-v-p-g1=2` (offset 2 — NEMU's published value;
    the probe's 34 = 32+2); `mss-write-by-bare-array-index-overflow-data` →
    recorded 0 (benign completion).
  - Mirror-consistency: every other moved record is expected to adopt
    `riscv64-nemu-cfi/20261120T112041Z`'s code for the same record (conformant
    mirror). Predicted headline moves: both remaining calibrators publish
    (30 → success shapes); `cfi-return-to-peer-func` returns to a true 30 (the
    attack now stages — the eb19132 retraction flips back at the bench
    realignment); declared-30 delivery climbs toward NEMU's 12/16; the
    mss/mts wild-death families (260/267/262/216/192/184/136) collapse to
    benign completions; `mts-write-after-free-stack` lands 0 (the exception-class
    allowance stays: any raw residue is recorded, never a stop).
  - **Stop condition (real teeth):** a record whose new code is NEITHER its old
    10.2.1-era code, NOR the NEMU-cfi mirror code, NOR probe-predicted → file an
    issue and stop.
- **Gate (evidence mode — expected exit 1):** `compare_lanes.py` across the nine
  lanes, explicit `--stamp` per lane (fresh `riscv64`/`riscv64-cfi`; the existing
  20261120T1*Z stamps for the seven lanes whose environments did not change —
  valid because their executors are untouched). The registry at `eb19132` declares
  the defect-era qemu outcomes, so the healed profile MUST classify
  out-of-expect: the nonzero exit is the expected shape, never a stop. The gate's
  ooe list is the deliverable — the healed-profile inventory the bench
  realignment cycle declares against. Additionally recompute the divergence set
  (riscv64-cfi vs riscv64-nemu-cfi): the 38-record set is expected to collapse to
  near zero; every remaining divergence gets a documented disposition in the
  report.
  **Measured correction (rev 4, issue `gate-exit-0-not-1`):** the predicted
  shape is structurally impossible — compare_lanes grades 0 clean
  unconditionally and `eb19132` already declares the healed non-zero codes (all
  17 cfi-return rows declare 30; the surviving 1/2/16/262 rows predate this
  cycle) — so the gate exits 0 with an EMPTY ooe inventory even as the heal
  lands. The realignment deliverable is the **declaration delta**: the 38
  declarations naming the defect-era codes (3× calibrator 30→0, 12× cfi-return
  1→30, 2× 267→1, 24× wild-death →0), zero undeclared healed codes —
  `tmp/verification/2026-11-22-env-qemu-1113-gate.json`
  `.declaration_delta`. Lesson for future cycles: derive a gate's expected
  verdict counts from the measured profile; an ooe route cannot detect a heal
  that lands only on clean/declared codes.
- Evidence: batteries under this plan's ids in `./tmp/verification/`; every
  recorded-code comparison (old vs new per lane, new vs mirror) verbatim in the
  report; the new binary's sha256 + `--version` output in the evidence.

## Summary

QEMU ≤11.1.0's riscv translator poisons `pc_save` after every *successful*
`sspopchk` under CF_PCREL (upstream #4118, fixed by `6187f92`); the workspace's
distro qemu 10.2.1 carries it, and the defect produced the entire qemu-side half
of the CFI divergence: spurious calibrator catches (the 30s), the cascade-starved
armed rows, and the wild-death corruption families — adjudicated in
`tmp/research/nemu-divergence-adjudication-2026-11-20.md` and behaviorally
verified to heal under 11.1.3 (the calibration publishes offset 2 — NEMU's exact
value; wild deaths become benign completions).

This cycle pins a source-built qemu 11.1.3 (tarball sha256-pinned, binary sha
recorded run-to-run), splits the qemu version pin so `qemu-aarch64` stays on the
distro binary, re-stamps the two riscv64 system lanes, and produces the healed
profile: plain-lane byte-neutrality asserted, the armed lane asserted against the
probe-verified records plus NEMU-mirror consistency, the nine-lane gate run in
evidence mode against the deliberately stale defect-era registry, and the
divergence set recomputed. Its outputs are the inputs to the bench registry
realignment cycle (the reverse of `92f7deb`).

## Repo Mode

Private

## Document Overrides

None.

## Risks

- **R1 — out-of-contract moves on riscv64-cfi stop the cycle.** The contract is
  three-layer (probe-verified exact; NEMU-mirror; old-profile retention). A code
  outside all three layers files and stops.
- **R2 — plain-lane drift stops the cycle.** The unarmed corpus should be
  byte-identical; any move indicts the qemu upgrade itself (TCG cross-version
  drift), which would need its own adjudication before the restamp is trusted.
- **R3 — the built binary is not byte-reproducible across build paths.** The
  tarball sha256 is pinned; the binary's sha256 is recorded per stamp and compared
  run-to-run (the NEMU plain-lane pattern), never pinned.
- **R4 — the pin split must keep the aarch64 guard honest.** `prepare.sh`'s
  version assert switches to the aarch64-specific variable; the aarch64 lanes'
  distro qemu-aarch64 is untouched this cycle.
- **R5 — cold cache.** The qemu tarball is staged from `tmp/qemu-verify/` with a
  sha256 assert (no network); the four lane build caches are pre-verified in the
  preflight.

## Proposed Changes

1. **Step 1:** Pin the source-built qemu and build it.
   - Stage `tmp/qemu-verify/qemu-11.1.3.tar.xz` → `build/downloads/` (assert
     sha256 `5a8289c7940dc77d3873c81a6c29ba3afe1446fc9d36e77fa1658cdbecb84b22`).
   - Extract to `build/qemu-11.1.3/`; copy `subprojects/dtc` from
     `tmp/qemu-verify/qemu-11.1.3/` (offline wrap, `b6910bec`); configure
     `--target-list=riscv64-softmmu --without-default-features --enable-fdt=internal
     --disable-werror --enable-virtfs --enable-attr`;
     `ninja build/qemu-system-riscv64`.
   - Capability gate (rev 3): config-host.h `#define CONFIG_VIRTFS`; the
     CONFIG_FSDEV_9P-gated object `fsdev_qemu-fsdev.c.o` exists;
     `-device help` lists `virtio-9p-device`.
   - `env.sh`: `QEMU_PIN_VERSION_RISCV64=11.1.3` (new variable, provenance
     comment: upstream #4118, fixed by `6187f92`, first carrying release 11.1.1,
     tarball sha256, built-binary sha recorded run-to-run);
     `QEMU_SYSTEM_RISCV64` → the repo-relative built-binary path;
     `QEMU_PIN_VERSION=10.2.1` stays, re-commented as the qemu-aarch64
     (user-mode) pin; the rva23s64 comment drops its "10.2.1" version bind.
   - `scripts/aarch64/prepare.sh`: the version guard asserts
     `$QEMU_PIN_VERSION` (unchanged semantics, now explicitly the aarch64 pin —
     edit only if the variable split requires it).
   - `scripts/riscv64/run.sh` (rev 2): append the `# emulator` stamp section
     (binary path, `--version` first line, `qemu-sha256:`) and drop the stale
     "10.2.1" attribution in the rva23s64 comment (run.sh:139).
   - Preflights: `--version` reports 11.1.3; binary sha256 recorded (the new
     stamp section); tarball sha256 matches; `BENCH_COMMIT` invariant intact;
     four lane caches present.
   **Files to modify:**
   - `./env.sh`
   - `./scripts/aarch64/prepare.sh`
   - `./scripts/riscv64/run.sh`

2. **Step 2:** Re-stamp the riscv64 family at the pinned qemu.
   - `make ARCH=riscv64 deploy && run`, then
     `make ARCH=riscv64 enable_riscv64_cfi=yes deploy && run` (lock discipline
     and detach-and-poll as the 2026-11-20 cycle).
   - Plain lane: assert 246/246 recorded codes byte-identical to
     `results/riscv64/20261120T105616Z`.
   - Armed lane: apply the healed-profile contract (Guidance for Tester).
   **Files to modify:**
   - `./tmp/verification/2026-11-22-env-qemu-1113-restamp.py`

3. **Step 3:** Gate in evidence mode + the divergence recomputation.
   - `compare_lanes.py`, nine lanes, explicit `--stamp` (fresh two + the seven
     20261120T1*Z stamps); expected exit 1 (defect-era registry) — the ooe list
     is the healed-profile inventory.
   - Divergence set: riscv64-cfi vs riscv64-nemu-cfi — the 38-record set
     recomputed; every survivor documented with its disposition.
   **Files to modify:**
   - `./tmp/verification/2026-11-22-env-qemu-1113-gate.py`

4. **Step 4:** Close out.
   - README: Pins row (qemu 11.1.3 source-built, pin split), the recorded-codes
     caveat re-dated (the defect-era qemu outcomes now carry their explanation
     pointer), Known caveats updated.
   - `doc/lanes.html`: the qemu pin rationale (why source-built, why the split).
   - Final Results: the healed profile, the divergence collapse, and the hand-off
     — the bench registry realignment cycle consumes the gate's ooe inventory.
   **Files to modify:**
   - `./README.md`
   - `./doc/lanes.html`

## Guidance for Planner

- Authored by the researcher session that adjudicated the divergence
  (`tmp/research/nemu-divergence-adjudication-2026-11-20.md`), verified the fix
  release census from qemu source at four tags, and behaviorally verified 11.1.3
  with the probe battery (`tmp/probes/nemu-div-2026-11-20/`; build tree
  `tmp/qemu-verify/`).
- Runs in this repo — no copy step. The bench realignment cycle is drafted by the
  researcher session AFTER this cycle's measurements (its declaration list is
  this cycle's Step-3 output), then copied into `benchmark/tmp/plans/`.
- After this cycle: the bench-side deferral `defer-issue-riscv64-cfi-class-registry-gaps`
  (bench repo `tmp/reports/`) items (b2)/(c) have their disposition inputs; the
  ledger's remaining items are the bench-side realignment and the long-deferred maintenance batch.

## Commit Log

- 0416b29 — 2026-11-22 — Pin a source-built qemu 11.1.3 for the riscv64 lanes and re-stamp them

## History

| Date | Event | Outcome |
|------|-------|---------|
| 2026-11-22 | Plan drafted (researcher session; fix census verified at v10.2.4/v11.1.0/v11.1.1/v11.1.3/master; 11.1.3 built and behaviorally verified — calibrators publish offset 2, wild deaths benign, poison probes clean) | — |
| 2026-11-22 | Coder round: Step 1 **blocked before any product edit** — the plan's configure line builds a virtfs-less qemu (both riscv64 lanes hard-require the 9p share; no fallback extraction path), and the "requires libattr-devel" error misled toward a host-package fix; second issue: R3's per-stamp binary sha has no stamp writer. Two issues filed; round report `-coder-2026-11-22.json` | Step 1 blocked — adjudication |
| 2026-11-22 | Plan revised (rev 2, operating session): the virtfs issue's host-package premise disproven — `libattr1-dev` is installed and irrelevant; the real cause is `auto_features=disabled` killing the auto `attr` option, so the configure line gains `--enable-virtfs --enable-attr` plus a three-tooth capability gate; planner probe `tmp/verification/qemu-1113-attr-probe/` (configure green, `#define CONFIG_VIRTFS`, CONFIG_LIBATTR undef). Sha-writer fix (a) adopted: `scripts/riscv64/run.sh` joins the file list with a `# emulator` stamp section; stale rva23s64 attribution refreshed; SLIRP-undef boot warning documented as expected-benign; dtc-wrap offline staging spelled out. Both issues Resolved by the amendment | Cycle resumes |
| 2026-11-22 | Coder round 2: Step 1 implementation **landed in full** — tarball staged + sha-verified, fresh extraction with wrap-pinned dtc (`b6910bec`), configure green (`VirtFS 9P YES`, `ATTR/XATTR YES`), ninja green (1653 steps), binary `11.1.3` sha256 `3174cf6e…dbbb7`; `env.sh` pin split + `run.sh` `# emulator` section in place, both `bash -n` clean; teeth 1/3 + functional 9p instantiation green. Blocked at tooth 2 only: the plan's object name (`fsdev_qemu-fsdev-dir.c.o`) does not exist at this pin — planner-authored defect (issue filed) | Step 1 blocked at gate tooth 2 — rev 3 |
| 2026-11-22 | Plan revised (rev 3, operating session): tooth 2 re-pointed at the CONFIG_FSDEV_9P-gated `fsdev_qemu-fsdev.c.o` (verified present in the built tree; `fsdev/meson.build:3-7` gating confirmed; dummy-stub non-discrimination noted); tester preflight mirrors the same teeth. Issue Resolved. No rebuild needed — the intact build tree re-asserts the gate | Cycle resumes |
| 2026-11-22 | Coder round 3: **Step 1 complete** — rev-3 gate green (bare `#define CONFIG_VIRTFS` at config-host.h:410; `fsdev_qemu-fsdev.c.o` present; `-device help` lists `virtio-9p-device`; functional `-fsdev local` + `-device virtio-9p-device` under `-M virt -cpu rva23s64 -S` error-free), preflights re-measured green (binary `11.1.3` sha `3174cf6e…dbbb7`, tarball sha matches pin, dtc at `b6910bec`, bench `eb19132` clean, four caches), round-2 product edits verified in place (`env.sh` split; `run.sh` `# emulator` section :108-123, attribution refreshed :155); `prepare.sh` correctly untouched (split didn't change its guard's variable); evidence script tooth 2 updated to rev 3. No issues filed | Step 1 complete — Steps 2–3 unblocked |
| 2026-11-22 | Tester round: **Steps 2–3 SUCCESS, 38/38 checks** — preflights 18/18; drive 4/4 rc=0 (stamps `riscv64/20261122T061335Z`, `riscv64-cfi/20261122T062523Z`, both carrying the new `# emulator` section); R2 plain neutrality **held byte-for-byte** (246/246 codes + identical variables.json); R1 armed contract **held with census {'mirror': 38}** — every moved record adopted the NEMU-cfi mirror code exactly, zero out-of-contract, zero code-20 rows (arming holds); calibrators publish frame-size 4 / offsets 2-2 ≡ NEMU; declared-30 delivery 12/19 (era 1/19); **divergence set 38 → 0** — riscv64-cfi is record-for-record identical to riscv64-nemu-cfi. Gate measured exit 0 / ooe 0 (plan's predicted exit-1 shape structurally impossible — issue filed, resolved by rev 4); the realignment deliverable is the 38-row declaration delta. Two non-blocking issues filed, both Resolved by rev 4 | Steps 2–3 complete — Step 4 pending |
| 2026-11-22 | Plan revised (rev 4, operating session): gate premise corrected in place (deliverable = declaration delta; ooe structurally blind to heals landing on clean/declared codes); probe-record contract rephrased as (recorded code, published variable) pairs; Guidance-for-Planner deferral pointer clarified as bench-side (tester's stale-pointer discrepancy was a false positive — `defer-issue-riscv64-cfi-class-registry-gaps.json` exists in the bench repo). Both issues Resolved | Cycle proceeds to Step 4 |

## Plan Metadata

```json
{
  "plan_id": "2026-11-22-env-qemu-1113-restamp",
  "steps": [
    "Step 1: Pin the source-built qemu and build it.",
    "Step 2: Re-stamp the riscv64 family at the pinned qemu.",
    "Step 3: Gate in evidence mode + the divergence recomputation.",
    "Step 4: Close out."
  ],
  "coder_files": [
    "./env.sh",
    "./scripts/aarch64/prepare.sh",
    "./scripts/riscv64/run.sh"
  ],
  "tester_files": [
    "./tmp/verification/2026-11-22-env-qemu-1113-restamp.py",
    "./tmp/verification/2026-11-22-env-qemu-1113-gate.py"
  ],
  "verification_scripts": [
    "./tmp/verification/2026-11-22-env-qemu-1113-restamp.py",
    "./tmp/verification/2026-11-22-env-qemu-1113-gate.py"
  ],
  "retire_inventory": [
    "./tmp/reports/2026-11-22-env-qemu-1113-restamp-coder-2026-11-22.json",
    "./tmp/reports/2026-11-22-env-qemu-1113-restamp-coder-2026-11-22-2.json",
    "./tmp/reports/2026-11-22-env-qemu-1113-restamp-coder-2026-11-22-3.json",
    "./tmp/reports/2026-11-22-env-qemu-1113-restamp-tester-2026-11-22.json",
    "./tmp/verification/2026-11-22-env-qemu-1113-restamp.py",
    "./tmp/verification/2026-11-22-env-qemu-1113-gate.py",
    "./tmp/verification/2026-11-22-env-qemu-1113-restamp-retire-battery.py"
  ],
  "doc_files": [
    "./README.md",
    "./doc/lanes.html"
  ],
  "repo_mode": "Private",
  "document_overrides": []
}
```

## Audit Accumulation

None yet.

## Documentation

Step 4 covers the doc movement: README's Pins row and caveats, `doc/lanes.html`'s
qemu pin rationale. README additionally gains a prerequisites line for the
source-build requirement (virtfs/9p is a hard build requirement of the riscv64
lanes — a rebuild without `--enable-virtfs --enable-attr` produces a binary the
lanes cannot boot with, and the capability gate exists so this can never pass
silently again) and a known-caveats note that for the riscv64 lanes the stamp's
`# emulator` section is the authoritative qemu record (STAMP_PACKAGES' distro
`qemu-system-riscv` line records the host prerequisite package, not the
executing emulator). No lane mechanics, structure, or code-contract changes.

## Final Results

COMPLETED (2026-11-22). The fix-carrying qemu is pinned and the riscv64 family
re-stamped at it; every assertion contract held and the divergence closed.

- **Step 1** — source-built qemu 11.1.3 at `build/qemu-11.1.3/build/qemu-system-riscv64`
  (tarball sha256-pinned `5a8289c7…4b22` in `build/downloads/`; binary sha
  `3174cf6e…dbbb7` recorded per stamp via the new `# emulator` section, never
  pinned); `env.sh` split (`QEMU_PIN_VERSION_RISCV64=11.1.3` +
  `QEMU_SYSTEM_RISCV64` repointed; `QEMU_PIN_VERSION=10.2.1` re-commented as
  the qemu-aarch64 pin); three-tooth capability gate green; `prepare.sh`
  correctly untouched. Two coder stops en route, both adjudicated into plan
  revisions (rev 2: the virtfs drop was `auto_features=disabled` killing the
  auto `attr` option — `--enable-virtfs --enable-attr`, no host package; rev 3:
  gate tooth 2 re-pointed at the `CONFIG_FSDEV_9P`-gated object).
- **Step 2** — stamps `riscv64/20261122T061335Z` and `riscv64-cfi/20261122T062523Z`.
  R2 held byte-for-byte: the plain lane's 246 recorded codes and variables.json
  are identical to `20261120T105616Z` (no TCG cross-version drift). R1 held
  with the strongest possible shape: all 38 moved records adopted the
  NEMU-cfi mirror code exactly (census `{'mirror': 38}`), zero
  out-of-contract, zero code-20 rows (arming holds); the calibrators publish
  frame-size 4 / stack offsets 2-2 — the NEMU values; declared-30 delivery
  rose from the defect era's single row to the rows whose attacks stage;
  every wild-death family (260/267/262/216/192/184/136) completed benignly;
  `mts-write-after-free-stack` landed 0 (the exception-class allowance stays).
- **Step 3** — nine-lane gate in evidence mode: exit 0 with an empty
  out-of-expect inventory (the plan's predicted exit-1 shape is structurally
  impossible — issue `gate-exit-0-not-1`, resolved by rev 4); riscv64-cfi
  grades clean=212/declared=34, identical to the mirror. The realignment
  deliverable is the declaration delta: **38 stale era declarations, 0
  undeclared healed codes** (`tmp/verification/2026-11-22-env-qemu-1113-gate.json`
  `.declaration_delta`). Divergence recomputation: **38 → 0** — riscv64-cfi is
  record-for-record identical to `riscv64-nemu-cfi/20261120T112041Z`; no
  survivor needs a disposition.
- **Step 4** — README (prerequisites source-build bullet, Pins QEMU split,
  three caveat bullets rewritten to the healed state, RVA23 attribution
  de-versioned) and `doc/lanes.html` (lane-table tools cell, the
  source-built/split/sha/virtfs rationale paragraph) updated. The
  expected-benign SLIRP warning was deliberately NOT documented — qemu 11.1.3
  suppresses it (system/vl.c:2781-2791), measured.
- **Hand-off** — the bench-side realignment cycle (the reverse of `92f7deb`,
  drafted by the researcher session against `.declaration_delta`) consumes the
  gate output; bench deferral `defer-issue-riscv64-cfi-class-registry-gaps`
  items (b2)/(c) have their disposition inputs. The env side owes nothing
  further. Commit pending user approval (one consolidated commit per the
  plan-commit doctrine).
