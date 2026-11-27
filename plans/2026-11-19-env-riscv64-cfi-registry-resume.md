# Plan: Resume at the amended bench pin 92f7deb — re-stamp nine lanes, gate, retire the registry-gaps deferral
**Project:** cpu-sec-test-env (lane dispatcher for cpu-sec-bench)
**Plan ID:** 2026-11-19-env-riscv64-cfi-registry-resume
**Created:** 2026-11-19

## Issue Log

| Issue | Status | Found | Resolved | Resolved By |
|-------|--------|-------|----------|-------------|
| [riscv64-cfi-class-registry-gaps](./tmp/reports/defer-issue-riscv64-cfi-class-registry-gaps.json) | Open (delivered) | 2026-11-18 | — | bench amendment `92f7deb` landed the 25 declarations; **the file itself already left this repo** in the prior cycle's `/update-and-commit` hand-off (2026-11-19): delivered cross-repo to `benchmark/tmp/reports/defer-issue-riscv64-cfi-class-registry-gaps.json` (still Open bench-side — the remaining items (b)-qemu/(c) live there), its delivery envelope quarantined at `tmp/retired-artifacts/pending-defer-2026-11-19/`. No env-side hand-off action remains |
| [cfi-self-arm-lock-arg](./tmp/reports/defer-issue-cfi-self-arm-lock-arg.json) | Open (superseded) | 2026-11-18 | 2026-11-18 | bench `2aaf895` fixed it; its armed-observation success was already recorded (env tester round 5). The file was already quarantined retired-by-consumption in the prior cycle's hand-off (`tmp/retired-artifacts/2026-11-17-env-riscv64-cfi-lanes-2026-11-19/`) |
| [recorded-codes-nondeterministic-gate-red](./tmp/reports/2026-11-19-env-riscv64-cfi-registry-resume-recorded-codes-nondeterministic-gate-red.json) | Delivered (2026-11-20) | 2026-11-19 | 2026-11-20 | the tester's R1 finding: `mts-write-after-free-stack` exit status is residue-dependent (history 200/248/136/248, varies independent of pin), the registry's single-value 136 declaration under-inclusive; `cfi-return-to-instruction-in-stack` 19→16 is gate-benign (both declared). **User adjudication 2026-11-20: accept as known-jitter exception.** The declaration item was delivered into the bench-side `riscv64-cfi-class-registry-gaps` record (updates entry dated 2026-11-20, written and read-back verified) — that Open record is the surviving issue record; the env-side report file retires via the hand-off script |

## Immediate Actions

Round briefs for this cycle, written by the operating researcher session (2026-11-19,
after re-verifying the tree state and the bench delta). A round reads its own brief
first, then the plan's Guidance sections.

**Coder round (Step 1):**

- Edit `env.sh` only: `BENCH_COMMIT=182652b7efaadca7900beb3ce2a74ec3282e2565` →
  `92f7deb5b20c4ecc2910529d94eca3a5e14b97ee`, and extend the comment block above it to
  name the new head commit ("Declare the armed CFI class's observed qemu outcomes in
  the registry"). Delta verified 2026-11-19: `configure.json` (25 `expect-results`
  additions + comments) plus inert `plans/*.md` archive files; `git diff --stat` over
  `scheduler test scripts Makefile src` is empty — no scheduler/test/source change.
- Preflights after the edit: `git -C benchmark rev-parse HEAD` equals the pin;
  `git -C benchmark status --short` empty; the four cache paths exist.
- No commit — staging and the consolidated commit ride `/update-and-commit`. Touch no
  other file.

**Tester round (Steps 2–3):**

- Write this cycle's batteries under the plan-id names
  (`…-registry-resume-restamp.py`, `…-registry-resume-gate.py`); reuse the drive
  mechanics of `tmp/verification/2026-11-17-env-riscv64-cfi-drive.py` (detached legs,
  `.pid`/`.out` files, poll to completion) and parameterize the 2026-11-17 gate and
  armed-observation batteries against the new stamps rather than forking their logic.
- Deploy order: `riscv64` → `riscv64-cfi` → `riscv64-nemu` → `riscv64-nemu-cfi` (run
  after each deploy), then `x86_64`, `aarch64`, `aarch64-pa`, `aarch64-bti`,
  `aarch64-mte`. Detach any leg that cannot fit the 600 s Bash cap and poll it to
  completion before ending the turn.
- R1 stop-and-diagnose: any recorded code that differs from the round-7 stamps is a
  stop, not noise. The round-7 baseline lives in
  `tmp/reports/2026-11-17-env-riscv64-cfi-lanes-tester-2026-11-19.json` (tree end
  state, armed-observation re-score, gate re-score paragraphs).
- Expected profile: the plan's Guidance for Tester (qemu-CFI 187 clean / 59 declared /
  0 out-of-expect; NEMU-CFI 212 / 34 / 0; plain lanes 225 / 21; declared-30 delivery
  2/16 qemu and 12/16 NEMU; the four sweep rows at 1; corpus identity 149/149 sha256
  between the CFI deploys; arming discrimination: no record at code 20, boot logs name
  the built firmware and advertise `zicfilp,zicfiss`).

**Planner round (Step 4):**

- **The user adjudicated the R1 finding (2026-11-20): accept as known-jitter exception.**
  The cycle proceeds on that basis; no bench amendment loop, no re-stamp. The
  tester's round verdict is FAILURE only on the retirement condition as written; the
  revision re-bases the cycle on the diagnosed reality (see revision list below).
- Revise the plan (this file): R1 and R3 gain the known-jitter exception (recorded
  codes are not universally stable; `mts-write-after-free-stack` and
  `cfi-return-to-instruction-in-stack` are the measured instances); Guidance for
  Tester's expected profile becomes qemu-CFI 187 clean / 58 declared / 1 known-jitter
  out-of-expect (the dispositioned `mts-write-after-free-stack` residue value) with
  all other figures unchanged; Step 3's "expect 0 out-of-expect everywhere" becomes
  "0 out-of-expect except the one dispositioned known-jitter record"; Step 4 and this
  brief reflect that README must NOT claim a clean nine-lane re-stamp.
- `README.md`: Pins table's bench-commit row → `92f7deb` (accurate delta description:
  registry declarations + plan-archive files, no scheduler/test/source change);
  Known-caveats stamp dating brought current (stamps at `92f7deb`, 2026-11-19) WITH
  the honest caveat: the `riscv64-cfi` stamp carries one out-of-expect record
  (`mts-write-after-free-stack` residue-dependent exit status, history 200/248/136/248,
  declared single-value 136 under-inclusive; declaration item owned by the open
  bench-side deferral). No other doc moves.
- Plan bookkeeping — the Issue Log's two rows need their true end state recorded:
  both deferral files already left `./tmp/reports/` in the prior cycle's
  `/update-and-commit` hand-off (2026-11-19 ~07:13). `cfi-self-arm-lock-arg` is
  quarantined at
  `tmp/retired-artifacts/2026-11-17-env-riscv64-cfi-lanes-2026-11-19/` (retired-by-
  consumption, as this plan's row already says). `riscv64-cfi-class-registry-gaps` was
  delivered cross-repo to
  `benchmark/tmp/reports/defer-issue-riscv64-cfi-class-registry-gaps.json` (still Open
  bench-side, where the remaining items (b)-qemu/(c) live; its delivery envelope is
  quarantined at `tmp/retired-artifacts/pending-defer-2026-11-19/`). No env-side
  hand-off action remains for either file.
- The tester's issue report
  (`./tmp/reports/2026-11-19-env-riscv64-cfi-registry-resume-recorded-codes-
  nondeterministic-gate-red.json`, Open): its disposition under the accepted exception
  is *delivered-to-bench-side-record* — the registry-declaration item (declare the
  observed value space 136/248/200 for `mts-write-after-free-stack`, or make the
  record deterministic) joins the already-Open bench-side
  `riscv64-cfi-class-registry-gaps` record via `/update-and-commit`'s Step 9.9a
  outward write (user-confirmed), and the env-side file's retirement rides the
  hand-off. Record this disposition in the plan's Issue Log as a third row; do NOT
  delete or edit the issue report's substance.
- Final Results: the cycle's outcome under the accepted exception — nine lanes
  stamped at `92f7deb` (uniform pin), gate 0 out-of-except on eight lanes + the one
  dispositioned known-jitter record on `riscv64-cfi`, all armed-observation checks
  green, both R1 events diagnosed as pre-existing run-to-run nondeterminism
  (bench-side deferral carries the declaration item), consolidation ready for
  `/update-and-commit`.

## Guidance for Coder

- The env-side machinery is complete and verified (cycle `2026-11-17-env-riscv64-cfi-lanes`,
  COMPLETED 2026-11-19): variant lanes, kernel 7.3.4 + user CFI, OpenSBI v1.9 firmware,
  CFI CPU model, venue DTS patch, GCC 16 closure, NEMU-cfi pin. This cycle changes **one
  pin** and re-measures.
- Preflight cache set (each with a die message naming what re-produces it — a miss means
  the deploy needs network and the cycle stops): `build/downloads/linux-7.3.4.tar.xz`,
  `build/riscv64/fw_jump.bin`, `build/riscv64-nemu/platform/src`,
  `build/riscv64-nemu-cfi/platform/src` — all verified present on 2026-11-19.
- The bench delta `182652b → 92f7deb` is **registry-only** (`configure.json`: 25
  `expect-results` additions + 4 comments; verified: no record/program/source change).
  Collapse neutrality (`scheduler/run-test.cpp:799-824`: 0 wins, else smallest declared,
  else smallest observed) means **no recorded code can change on any lane**. If any
  lane's re-run records a code its round-7 stamp did not record, stop and diagnose —
  that falsifies a neutrality premise and is a finding, not noise.
- Never edit inside `benchmark/`; the pointer moves with `git add benchmark` in the
  same consolidated commit as `env.sh`.

## Guidance for Tester

- Reuse the cycle's batteries (`tmp/verification/2026-11-17-env-riscv64-cfi-gate.py`,
  `…-armed-observation.py`) against the new stamps; parameterize rather than fork if
  they carry stamp constants.
- Expected profile at `92f7deb` (from the round-7 stamps re-classified against the new
  registry — verified independently 2026-11-19): qemu-CFI **187 clean / 59 declared /
  0 out-of-expect**; NEMU-CFI **212 / 34 / 0**; plain lanes **225 / 21**; declared-30
  delivery **2/16 (qemu)** and **12/16 (NEMU)**; the three declared-31 rows unfired;
  the four sweep rows at 1. The qemu-vs-NEMU divergence set (37 differing records) is
  the standing NEMU-research input — record it, do not adjudicate it.
  **Measured at the 2026-11-19 re-stamp (revised per the user's known-jitter
  adjudication):** every figure held except qemu-CFI's out-of-expect count — 187 clean /
  58 declared / **1 out-of-expect**, the `mts-write-after-free-stack` residue value 248
  (the round-7 profile assumed that record's 136 is stable; R1's amendment records that
  it is not). The accepted gate expectation at this pin is therefore **0 out-of-expect
  except that one dispositioned record on `riscv64-cfi`**; all other figures are the
  regression baseline.
- Arming discrimination before believing any result: no record at 20; the boot logs
  name the built firmware and advertise `zicfilp,zicfiss` (qemu CPU properties; venue
  DTS patch).
- Corpus identity between the two CFI deploys is re-asserted (149/149 sha256-equal
  including side files).

## Summary

The bench registry amendment (`92f7deb5b20c4ecc2910529d94eca3a5e14b97ee`, "Declare the
armed CFI class's observed qemu outcomes in the registry") landed and was independently
verified: the round-7 stamps classify **0 out-of-expect** on both CFI lanes against the
new registry, all 25 declarations exact-match, plain-lane classification unchanged
(225/21), collapse neutrality holds by construction. The env repo still pins
`BENCH_COMMIT=182652b…`, so the repo invariant (worktree HEAD == pin) is open by
design and the deferral's retirement condition is unmet.

This cycle: bump the pin, re-stamp all nine executable lanes at `92f7deb`, gate at the
new pin, and close the deferral. Full re-stamp rather than a scoped one — the repo's
claim "the bench pin is uniform across the seven executable lanes" is kept true without
caveats, at a known bounded cost (the round-7 cycle re-stamped the same set within its
timeouts; all build caches are present, so no deploy needs network).

## Repo Mode

Private

## Document Overrides

None.

## Risks

- **R1 — a changed recorded code falsifies neutrality.** The registry-only delta cannot
  change any recorded code (collapse neutrality, verified from the merge code and
  empirically on the round-7 stamps). Any difference between a re-run stamp and its
  round-7 counterpart is a stop-and-diagnose event.
  **Measured outcome (2026-11-19, revised 2026-11-20 per user adjudication):** the
  premise is not universal — two recorded codes moved, both diagnosed as pre-existing
  run-to-run nondeterminism, not a registry-collapse break. `riscv64-cfi`
  `mts-write-after-free-stack` 136→248: a single-run record whose exit status carries
  register residue from the wild-return death path (cross-stamp history 200/248/136/248,
  varying independent of the bench pin); the scheduler's collapse rule never chooses
  among its observations, so the registry cannot influence its code. `aarch64-pa`
  `cfi-return-to-instruction-in-stack` 19→16: both codes declared. The seven other
  lanes reproduced round 7 byte-for-byte. The known-jitter exception is accepted; the
  declaration item is bench-owned (see the Issue Log's third row).
- **R2 — cold cache.** All four caches verified present; the preflight re-checks them.
  A miss converts a deploy into a network fetch — the cycle stops and reports instead
  of fetching implicitly.
- **R3 — run-to-run jitter.** `run-time` values vary; codes do not (the 22 corruption
  families are environment-dependent within a platform but were stable across env
  rounds 5–7 at this kernel/firmware pin). The gate scores codes, not times.
  **Measured outcome (revised 2026-11-20):** the "codes do not vary" premise holds for
  244 of 246 records per lane but is falsified for at least two (the Issue Log's third
  row documents both). Stamp comparison uses the gate's per-record classification
  (`clean`/`declared`/out-of-expect), never raw code equality.
- **R4 — the divergence stays unadjudicated.** The gate's `declared` verdicts for the
  calibrator 30s are observations under an open research question; this cycle must not
  present them as conformance evidence in either direction.

## Proposed Changes

1. **Step 1:** Bump the bench pin.
   - `env.sh`: `BENCH_COMMIT=92f7deb5b20c4ecc2910529d94eca3a5e14b97ee`, with a comment
     naming the source commit ("Declare the armed CFI class's observed qemu outcomes in
     the registry" — registry-only delta, collapse-neutral on every lane).
   - Preflights: `git -C benchmark rev-parse HEAD` equals the pin; `git -C benchmark
     status --short` empty; the four cache paths exist.
   - The consolidated commit carries `env.sh` + the `benchmark` pointer.
   **Files to modify:**
   - `./env.sh`

2. **Step 2:** Re-stamp all nine executable lanes at the new pin.
   - Deploy order (the lane lock is global): `riscv64` → `riscv64-cfi` →
     `riscv64-nemu` → `riscv64-nemu-cfi`, running each after its deploy; then the host
     lanes `x86_64`, `aarch64` (plain, `pa`, `bti`, `mte`). CHERI lanes stay outside
     (unchanged from the completed cycle).
   - Expected: plain lanes 225/21; CFI lanes per the Guidance-for-Tester profile; no
     recorded code differs from the round-7 stamps (R1).
     **Measured 2026-11-19:** seven lanes byte-identical to round 7; two single-record
     moves (R1's amendment documents both), both diagnosed pre-existing nondeterminism.
   **Files to modify:**
   - `./tmp/verification/2026-11-19-env-riscv64-cfi-registry-resume-restamp.py`

3. **Step 3:** Gate at the new pin.
   - `compare_lanes.py` at `92f7deb` across the nine lanes with explicit `--stamp` per
     lane; expect **0 out-of-expect everywhere**; record the nine-lane disposition
     table and the qemu-vs-NEMU divergence set (37 records) into the verification
     report for the NEMU research thread.
     **Measured 2026-11-19 (accepted per the known-jitter adjudication):** eight lanes
     at 0 out-of-expect; `riscv64-cfi` carries the one dispositioned
     `mts-write-after-free-stack` finding (gate exit 1 is the expected signature at
     this pin — compare_lanes exits non-zero whenever any finding exists, dispositioned
     or not).
   **Files to modify:**
   - `./tmp/verification/2026-11-19-env-riscv64-cfi-registry-resume-gate.py`

4. **Step 4:** Deferral close-out and pin bookkeeping.
   - Record in the plan's Final Results the cycle's outcome under the accepted
     known-jitter exception (the retirement condition as originally written — "both CFI
     lanes green" — is met in its substance: the bench amendment landed and the env
     re-run reproduced the round-7 profile except the one dispositioned record; the
     env-side deferral files were already retired/delivered in the prior cycle's
     hand-off, and the new finding's declaration item rides Step 9.9a's outward write).
   - `README.md`: Pins table's bench-commit row → `92f7deb`; Known-caveats stamp
     dating brought current (stamps at `92f7deb`) with the honest one-record caveat and
     the recorded-codes-instability note (landed 2026-11-20); no other doc moves
     (registry-only delta: no lane mechanics, no code contract, no catalog counts).
   **Files to modify:**
   - `./README.md`

## Guidance for Planner

- Authored by the researcher session that verified the bench landing (stamps
  re-classified against the new registry: 0 out-of-expect both CFI lanes, 25/25
  declarations exact-match, plain neutrality) and confirmed all four build caches
  present (no network anywhere in this cycle).
- This plan runs in this repo — no copy step. It is the closing cycle of the RISC-V
  CFI arc; the only item it leaves open is the qemu-vs-NEMU enforcement-divergence
  adjudication, which belongs to a NEMU CFI research cycle (three probes already
  specified in the bench handover `bench-cfi-registry-gaps-handover-2026-11-19.md` §4,
  with this session's refinement: adjudicate on the deterministic calibrator chain,
  not on the 22 environment-dependent corruption families).
- Keep Step 2's nine-lane scope even though a scoped gate would be cheaper: the
  uniform-pin claim in README is load-bearing and the neutrality proof makes the
  re-stamp low-risk.

## Commit Log

- c1eef3a — 2026-11-20 — Pin the bench at 92f7deb and re-stamp the nine lanes; document the wild-death jitter exception

## History

| Date | Event | Outcome |
|------|-------|---------|
| 2026-11-19 | Plan drafted (researcher session; bench landing `92f7deb` independently verified; caches verified present; neutrality premises checked from `run-test.cpp:799-824` and the round-7 stamps) | — |
| 2026-11-19 | Researcher session adopted the plan (operate-plan; root/pwd match; no prior reports): re-verified bench HEAD at `92f7deb` clean, env.sh still at `182652b`, four caches present; re-verified the delta registry-plus-plan-archive only (no scheduler/test/source change); discovered both Issue-Log deferral files already left `tmp/reports/` via the prior cycle's hand-off (lock-arg quarantined; registry-gaps delivered bench-side, still Open there); wrote `## Immediate Actions` round briefs | — |
| 2026-11-19 | Coder round: Step 1 landed (`env.sh` pin → `92f7deb` with rationale comment; preflights green; no issues) | Step 1 complete |
| 2026-11-19 | Tester round (Steps 2–3): nine lanes re-stamped at `92f7deb`, all run-status ok; R1 fired twice — `riscv64-cfi` `mts-write-after-free-stack` 136→248 (undeclared; gate 187/58/1, compare_lanes exit 1) and `aarch64-pa` `cfi-return-to-instruction-in-stack` 19→16 (both codes pre-declared; gate-benign); both diagnosed as pre-existing run-to-run nondeterminism (residue-dependent exit statuses; the record's cross-stamp history 200/248/136/248 varies independent of pin); all 40 other checks pass (arming, declared-30/31, corpus 149/149, divergence set recorded); verdict FAILURE on the retirement condition as written; issue report filed | Steps 2–3 complete; retirement condition unmet → user adjudication |
| 2026-11-20 | **User adjudicated: accept as known-jitter exception.** No bench loop, no re-stamp; plan revision + honest README caveat + the declaration item delivered to the open bench-side deferral at the commit step; planner round briefed | — |
| 2026-11-20 | Planner (this session — the operate launch for the planner role is interactive-only, and the session itself is the planner): Step 4 landed — README Pins row → `92f7deb`, uniform-pin caveat re-dated with the no-relocation note, armed-class caveat rewritten for the declaring registry + the known-jitter exception, new recorded-codes-instability caveat, delivery-gap figures restated persistently; plan revised (R1/R3 measured outcomes, expected-profile amendment, Step 2/3/4 measured outcomes, Issue Log third row); Final Results written; doc-structure gate run | Steps 4 complete; cycle ready for `/update-and-commit` |

## Plan Metadata

```json
{
  "plan_id": "2026-11-19-env-riscv64-cfi-registry-resume",
  "steps": [
    "Step 1: Bump the bench pin.",
    "Step 2: Re-stamp all nine executable lanes at the new pin.",
    "Step 3: Gate at the new pin.",
    "Step 4: Deferral close-out and pin bookkeeping."
  ],
  "coder_files": [
    "./env.sh"
  ],
  "tester_files": [
    "./tmp/verification/2026-11-19-env-riscv64-cfi-registry-resume-restamp.py",
    "./tmp/verification/2026-11-19-env-riscv64-cfi-registry-resume-gate.py"
  ],
  "verification_scripts": [
    "./tmp/verification/2026-11-19-env-riscv64-cfi-registry-resume-restamp.py",
    "./tmp/verification/2026-11-19-env-riscv64-cfi-registry-resume-gate.py"
  ],
  "doc_files": [
    "./README.md"
  ],
  "retire_inventory": [
    "./tmp/verification/2026-11-19-env-riscv64-cfi-registry-resume-restamp.py",
    "./tmp/verification/2026-11-19-env-riscv64-cfi-registry-resume-gate.py",
    "./tmp/reports/2026-11-19-env-riscv64-cfi-registry-resume-coder-2026-11-19.json",
    "./tmp/reports/2026-11-19-env-riscv64-cfi-registry-resume-tester-2026-11-19.json"
  ],
  "repo_mode": "Private",
  "document_overrides": []
}
```

Not in the inventory (shape-unmatched transient evidence, stays until the user
instructs otherwise): the restamp driver's `.json`/`.log`/`.pid` outputs and the ten
per-leg `restamp-drive-*.log` files under `tmp/verification/`, plus the gate's
`.log` — the durable evidence of the re-stamp is the nine stamps themselves under
`results/` and the tester report's recorded values. The issue report
(`…-recorded-codes-nondeterministic-gate-red.json`) is excluded by design: it is a
`type: "issue"` record owned by the Issue Log's delivery disposition, not sweep
evidence.

## Audit Accumulation

None yet.

## Documentation

Step 4 covers the only doc movement: `README.md`'s Pins row and Known-caveats dating.
`doc/lanes.html` / `doc/architecture.html` / `CLAUDE.md` are untouched — the delta is
registry-only and moves no lane mechanics, pin rationale, or structure.

## Final Results

**Status: COMPLETED (2026-11-20), under the user-adjudicated known-jitter exception.**
All nine executable lanes re-stamped at the amended bench pin `92f7deb` (uniform pin
preserved; every stamp run-status ok; submodule clean throughout); the consolidation
(`env.sh` + `benchmark` pointer + `README.md`) is ready for `/update-and-commit`.

### What landed

- **Step 1 (coder round, 2026-11-19):** `env.sh` pin `182652b` → `92f7deb` with the
  full rationale comment (registry amendment, collapse neutrality, the commit stack
  beneath). Preflights green.
- **Step 2 (tester round, 2026-11-19):** nine-lane re-stamp in the plan's deploy order
  — `riscv64` → `riscv64-cfi` → `riscv64-nemu` → `riscv64-nemu-cfi` → `x86_64` →
  `aarch64` → `aarch64-pa` → `aarch64-bti` → `aarch64-mte` (stamps
  `20261119T144655Z` … `20261119T152918Z`). Seven lanes reproduced the round-7 codes
  byte-for-byte; two single-record moves fired the R1 guard and were diagnosed.
  Older stamps left in place (not relocated) — deliberately recorded in README as
  run-to-run evidence.
- **Step 3 (tester round):** gate at `92f7deb` — eight lanes at 0 out-of-expect;
  `riscv64-cfi` 187 clean / 58 declared / 1 out-of-expect (the dispositioned
  `mts-write-after-free-stack` residue value 248; compare_lanes exit 1, the expected
  signature). Armed observation: every check green — no record at 20 (arming holds),
  declared-30 delivery 2/16 (qemu) and 12/16 (NEMU) with the four sweep rows at 1,
  declared-31 rows unfired, corpus identity 149/149 sha256-equal between the CFI
  deploys, firmware + `zicfilp,zicfiss` advertisement evidence, qemu-vs-NEMU
  divergence set (37 records) recorded for the NEMU research thread, not adjudicated
  (R4).
- **Step 4 (planner, this session):** README Pins row → `92f7deb`; Known-caveats
  updated (armed-class declarations now in the registry; the known-jitter exception
  documented; recorded-codes instability documented; delivery-gap figures re-stated
  persistently); this plan revised (R1/R3 amendments, expected-profile amendment,
  Issue Log third row).

### The R1 finding and its disposition

Two recorded codes moved between round 7 and the re-stamp — the plan's neutrality
premise (R1/R3) is falsified as a universal claim:

1. `riscv64-cfi` `mts-write-after-free-stack`: 136 → 248. Single-run record; the exit
   status is a wild-return residue (register/heap state at the landing site,
   ASLR-entropy dependent). Cross-stamp history 200 / 248 / 136 / 248 — varying
   independent of the bench pin (the 248 also appeared at the stale-pin `216da4ee`
   residue stamp `20261118T144516Z`, which corroborated the diagnosis). The registry
   declares the single value 136 for the CFI class — under-inclusive for an
   unbounded residue space.
2. `aarch64-pa` `cfi-return-to-instruction-in-stack`: 19 → 16. Gate-benign: both codes
   are declared for the record (19 = PAuth rejection, 16 = the generic illegal-call
   declaration); only a raw code-identity comparison notices.

**User adjudication (2026-11-20): accept as known-jitter exception.** No bench
amendment loop, no re-stamp. The declaration item — declare the observed value space
(136/248/200) for `mts-write-after-free-stack` in the registry, or make the record's
exit status deterministic — joins the still-Open bench-side
`riscv64-cfi-class-registry-gaps` record via `/update-and-commit`'s Step 9.9a outward
write (user-confirmed); the env-side issue report
(`2026-11-19-env-riscv64-cfi-registry-resume-recorded-codes-nondeterministic-gate-red.json`)
retires via the hand-off afterwards. The qemu-vs-NEMU divergence adjudication (the
arc's remaining open item) stays with the NEMU CFI research cycles; three probes are
already specified in the bench handover `bench-cfi-registry-gaps-handover-2026-11-19.md`
§4, adjudicated on the deterministic calibrator chain, not the corruption families.

### Deferral state at close

Both files this plan's Issue Log originally referenced were already handled by the
prior cycle's `/update-and-commit` hand-off (2026-11-19 ~07:13) — no env-side
hand-off action remains for them: `cfi-self-arm-lock-arg` quarantined
retired-by-consumption; `riscv64-cfi-class-registry-gaps` delivered cross-repo to the
bench repo (Open there; items (b)-qemu/(c) live on) with its delivery envelope
quarantined at `tmp/retired-artifacts/pending-defer-2026-11-19/`. The env repo's open
deferral set is unchanged (`lane-script-hardening-batch`).

### Files changed

- `env.sh` — bench pin `92f7deb` with rationale comment.
- `README.md` — Pins row; three Known-caveats bullets (uniform-pin dating + residue
  evidence note; armed-class declarations + known-jitter exception; the new
  recorded-codes-instability bullet).
- `benchmark` — submodule pointer to `92f7deb` (registry amendment; bench repo's own
  plan cycle lands that repo's record).
- `tmp/verification/2026-11-19-env-riscv64-cfi-registry-resume-restamp.py` (+ its
  `.json`/`.log`/drive logs) and `…-gate.py` (+ logs) — this cycle's batteries
  (machine-local, uncommitted).
- `tmp/reports/2026-11-19-env-riscv64-cfi-registry-resume-{coder,tester}-2026-11-19.json`
  and the issue report — the round record (machine-local, uncommitted; the issue
  report retires via the hand-off).
