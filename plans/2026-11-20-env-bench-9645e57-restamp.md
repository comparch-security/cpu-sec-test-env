# Plan: Re-stamp at the correctness-batch pin 9645e57 — nine lanes, redzone evidence, deferral closures
**Project:** cpu-sec-test-env (lane dispatcher for cpu-sec-bench)
**Plan ID:** 2026-11-20-env-bench-9645e57-restamp
**Created:** 2026-11-20

## Issue Log

| Issue | Status | Found | Resolved | Resolved By |
|-------|--------|-------|----------|-------------|
| [nonalloc-redzone-distance-written-before-match](./benchmark/tmp/reports/defer-issue-nonalloc-redzone-distance-written-before-match.json) (bench-side record) | Open | — | — | Step 5 of bench `9645e57` implemented the fix; this cycle's re-stamp is its behavioural evidence and closes it. **Retirement condition met 2026-11-20**: the nine-lane re-stamp certified the publication on every lane (variables diff empty on each stamp — the matched distance equals the previously published value, Risk R2's success shape); the record's deletion rides the bench repo's `/update-and-commit` hand-off, never a session here |
| known-jitter value space (`mts-write-after-free-stack`) | Reopened (bench record) — adjudicated by bench `eb19132` | 2026-11-20 | 2026-11-20 | closure falsified at the re-stamp: a fourth residue value, **120**, was delivered on riscv64-cfi and is outside the declared {136, 200, 248, 99}, so the gate is draw-dependent at an unchanged pin — see [residue-space-undeclared-120](./tmp/reports/2026-11-20-env-bench-9645e57-restamp-residue-space-undeclared-120.json); bench `eb19132` declared 120 and restated the space open-ended |
| [immediate-actions-stale-pre-state](./tmp/reports/2026-11-20-env-bench-9645e57-restamp-immediate-actions-stale-pre-state.json) | Resolved | 2026-11-20 | 2026-11-20 | plan pre-state amended this session (planner): the pin bumped is `92f7deb` → `9645e57`, and the submodule pointer was already checked out at the target pin at round start |
| [armed-peer-func-not-demonstrated](./tmp/reports/2026-11-20-env-bench-9645e57-restamp-armed-peer-func-not-demonstrated.json) | Resolved | 2026-11-20 | 2026-11-20 | bench `eb19132` (A1, structural): the g1 calibration publishes nothing on qemu → the `-v` fallback passes the literal token → the case returns 1 before staging its attack; the prior 30 was an accidental exit-path fault of the old layout (firing site at this cycle's guest probe). Expected: qemu-CFI = 1, NEMU-CFI = 30. **Closed on the re-stamp evidence**: all nine lanes stamped R1-clean at `eb19132` with the prediction reproduced (qemu-CFI 1, NEMU-CFI 30), and the G8 dynamic probe pinned the mechanism (old-pin binary: one cause-18 software check at `sspopchk t0` in `install_siginfo_handler`, rc 30; new-pin: exit 1 before staging, zero software checks) — tester report `-3` |
| [residue-space-undeclared-120](./tmp/reports/2026-11-20-env-bench-9645e57-restamp-residue-space-undeclared-120.json) (pre-existing) | Resolved | 2026-11-20 | 2026-11-20 | bench `eb19132`: 120 declared; the space restated open-ended (observed 120/136/200/248); this record is exception-class in the amended R1 allowance — a new residue value is recorded, not a stop. **Closed on the re-stamp evidence**: the resumed draw scored declared (136 on riscv64-cfi, plain lanes 0→0) under the open-ended declaration, and the nine-lane gate passed with zero out-of-expect — tester report `-3` |
| [aarch64-pa-instruction-in-stack-16-to-19](./tmp/reports/2026-11-20-env-bench-9645e57-restamp-aarch64-pa-instruction-in-stack-16-to-19.json) (pre-existing baseline outlier) | Resolved | 2026-11-20 | 2026-11-20 | user adjudication (re-baseline): 19 is the record's stable value on aarch64-pa (5/6 historical stamps + 4/4 runs at the pin, identical calibration inputs); round-9's 16 is the single outlier — a one-off ASLR/layout draw (the aarch64 lanes pin no ASLR); both values are registry-declared defense-delivered observations, so no demonstration is lost |

## Immediate Actions

Round briefs (operating researcher session, 2026-11-20; tree state at the Step-1 round
start: env HEAD `c1eef3a` pinning `92f7deb`, benchmark submodule worktree clean with its
pointer already checked out at the target pin `9645e57`, all build caches present.
The originally drafted pre-state — "pin `182652b` → to be bumped, both trees clean" —
was stale and is corrected per the coder round's
[issue report](./tmp/reports/2026-11-20-env-bench-9645e57-restamp-immediate-actions-stale-pre-state.json);
the target pin was never ambiguous).

**Coder round (Step 1):** edit `env.sh` only —
`BENCH_COMMIT=182652b7efaadca7900beb3ce2a74ec3282e2565` →
`9645e57e91b2732f54bc83c87e2fff3156de7562`, extending the comment block with the
correctness-batch provenance (five deferrals: four delivery-neutral, one code-moving).
Preflights after the edit: `git -C benchmark rev-parse HEAD` equals the pin;
`git -C benchmark status --short` empty; the four cache paths exist
(`build/downloads/linux-7.3.4.tar.xz`, `build/riscv64/fw_jump.bin`,
`build/riscv64-nemu/platform/src`, `build/riscv64-nemu-cfi/platform/src`). No commit —
staging rides `/update-and-commit`. Touch no other file.

**Tester round (Steps 2–3):** write the batteries under this plan's ids
(`…-9645e57-restamp.py`, `…-9645e57-gate.py`); reuse the detached-leg drive mechanics of
the 2026-11-19 resume cycle. Deploy order: `riscv64` → `riscv64-cfi` → `riscv64-nemu` →
`riscv64-nemu-cfi` → `x86_64` → `aarch64` → `aarch64-pa` → `aarch64-bti` → `aarch64-mte`,
run after each deploy; detach any leg that cannot fit the 600 s Bash cap and poll it to
completion. R1 baseline below is the contract under the **amended allowance** (Risk R1,
post-adjudication): anything outside it is a stop, not noise. The tester round also runs
the peer-func dynamic probe half inside the riscv64-cfi guest (see Guidance for Tester).

**Planner round (Step 4):** README pins row + caveat dating; Final Results; deferral
closures are bench-side (`nonalloc…` retires on this evidence via the bench repo's
hand-off).

## Guidance for Coder

- One pin changes; the machinery is complete and verified (cycles
  `2026-11-17-env-riscv64-cfi-lanes` and `2026-11-19-env-riscv64-cfi-registry-resume`,
  both COMPLETED). Nothing else moves.
- The bench delta `92f7deb → 9645e57` is the correctness batch: four `int rv = 1;`
  sentinels, four require-name corrections, the acc-check-IBT 290→99 swap, the
  `mts-write-after-free-stack` residue declarations, and the redzone matched-distance
  publication (`rewrite_temp_file` + the case's match-arm rewrite). Only the last is
  code-moving, and only for the 20 redzone-consumer records.

## Guidance for Tester

- **R1 baseline (the contract, from the round-9 stamps measured 2026-11-20):**
  - Non-redzone records: byte-identical recorded codes to `results/*/20261119T*` on
    every lane — including the known-jitter record (`mts-write-after-free-stack` may
    deliver any of {136, 200, 248}; all declared, so a *value* change within that set is
    gate-clean and expected, not a violation).
  - Redzone `variables.json` entries: the published `redzone_inter_obj_{data,rodata,stack}`
    become the **matched pair's signed distance** (today: −8/−8/+8 on the guest/host
    lanes, −1/−1/+1 on x86_64; the matched alignments are |dist| ∈ {1,2,4,8});
    `redzone_inter_obj_heap` (today 72, no match, exit 65 path) is untouched.
  - Redzone-consumer codes (`mss-read/write-by-bare-array-*`, 20 records): **may move**,
    and only these; on this host a move is plausible but not required (the published
    values may already equal the matched pair's distances).
  - **Adjudicated allowances (bench `eb19132`)**: `cfi-return-to-peer-func` — qemu-CFI
    expects 1 (structural: no calibration published on qemu, the case exits before
    staging), NEMU-CFI expects 30 (true delivery); `mts-write-after-free-stack` is
    exception-class — any raw residue value is recorded, not a stop.
  - **Re-baselined (user adjudication 2026-11-20)**: aarch64-pa's
    `cfi-return-to-instruction-in-stack` expects 19 — the round-9 stamp's 16 is the
    documented one-off outlier (both values registry-declared; the re-stamp baseline
    for this record is 19).
  - Everything else — arming profile (no record at 20; declared-30 delivery **1/16
    qemu** (peer-func's prior 30 was adjudicated accidental — the old value corrected),
    12/16 NEMU; sweep rows at 1; declared-31 unfired), plain lanes 225/21, corpus
    identity 149/149 — reproduces byte-for-byte.
  - **The dynamic probe half**: re-run `benchmark/tmp/verification/2026-11-20-bench-
    peer-func-layout-probe.sh` to obtain the two pin binaries, run both inside the
    riscv64-cfi guest with the literal `-vstack-offset-v-p-g1` argv, and record where
    the old layout's CPERR fires (faulting instruction / exit path) — the last link of
    the peer-func disposition. Evidence verbatim in the report.
- Gate: `compare_lanes.py` at `9645e57` across the nine lanes, explicit `--stamp` per
  lane; expect 0 out-of-expect everywhere under the declared sets (the bench batch made
  the observed spaces declarable: acc-check-IBT 99 now declared for mte, the residue
  space declared for the jitter record).
- Evidence files: every battery writes its own log under `./tmp/verification/`; the
  variables diff (old vs new redzone entries per lane) is the Step-5 proof and goes in
  the report verbatim.

## Summary

Bench `9645e57e91b2732f54bc83c87e2fff3156de7562` ("Fix five correctness deferrals:
sentinel UB, dangling requires, stale declarations, redzone publication") landed
2026-11-20, independently verified: four `int rv = 1;` sentinels; zero dangling require
names (dry walk acyclic); `acc-check-IBT` declares {260, 99} (impossible 290 removed);
`mts-write-after-free-stack` declares {99, 136, 200, 248}; `rewrite_temp_file` in place
and wired into the match arm. Tester: gate 106/106, corpus 246/246 clean, catalog 246/246,
x86_64 reference run zero drift, round-9 re-classification with zero unintended moves.

This cycle bumps the pin, re-stamps the nine lanes, and supplies the behavioural
evidence for the redzone publication fix — the only item of the batch that could move
recorded codes, restricted to its 20 consumers. The re-stamp also retires, by evidence,
the bench-side `nonalloc-redzone-distance-written-before-match` deferral; the jitter
value-space item is already closed by the declaration itself.

Adjudication (2026-11-20, bench `eb19132`): the R1 stop's two findings are disposed.
peer-func is adjudicated **structural** (A1) — qemu never published the g1 offset, the
scheduler's `-v` fallback passed the literal token, and the case exited before staging
its attack; the prior 30 was an accidental exit-path fault of the old layout (the bench
probe's evidence records `layout_moved: true` with per-function address deltas), its
firing site to be observed by this cycle's guest probe. The residue space is restated
open-ended with 120 declared, and the record is exception-class in the amended R1
allowance. The cycle resumes under that allowance; the expected qemu declared-30
delivery is corrected to 1/16.

## Repo Mode

Private

## Document Overrides

None.

## Risks

- **R1 — out-of-allowance moves stop the cycle (allowance amended 2026-11-20, post-adjudication).**
  The original premise ("the neutral stratum cannot move any recorded code") was
  falsified by one record and is replaced by the adjudicated allowance: (i) the 20
  redzone consumers may move; (ii) `mts-write-after-free-stack` is exception-class —
  any raw residue value is recorded (the space is declared open-ended; a genuinely new
  value is a one-line bench amendment, not a stop); (iii) `cfi-return-to-peer-func` is
  adjudicated structural — qemu-CFI expects 1, NEMU-CFI expects 30 (bench `eb19132`);
  (iv) aarch64-pa's `cfi-return-to-instruction-in-stack` is **re-baselined** (user
  adjudication 2026-11-20): the record's stable value is 19 (5/6 historical stamps,
  4/4 runs at the pin, identical calibration inputs), the round-9 stamp's 16 is a
  documented one-off ASLR/layout draw — the re-stamp baseline for this record is 19.
  Any move outside (i)–(iv) still stops the cycle.
- **R2 — the redzone diff may be empty on this host.** If the matched pair's signed
  distance equals today's published value, no consumer code moves and the variables
  diff alone (old value → certified-matched value) is the fix's observable. That is a
  success, not a failure; the report says so explicitly rather than manufacturing a
  diff.
- **R3 — cold cache.** All four caches verified present; the preflight re-checks and
  stops on a miss (a miss would mean an implicit network fetch).
- **R4 — run-to-run jitter.** `run-time` values vary; codes do not, except the
  adjudicated residue record inside its declared set.

## Proposed Changes

1. **Step 1:** Bump the bench pin.
   - `env.sh`: `BENCH_COMMIT` → `eb191329a4cbb9100c63b826ef3966d7015ed9d8` — the
     correctness batch `9645e57` (bumped in the round-1 coder pass with the
     correctness-batch provenance comment) plus its adjudication amendment `eb19132`
     (peer-func structural, residue space open-ended); the comment block gains the
     adjudication provenance. Preflights (bench HEAD == pin, worktree clean, four
     cache paths). The consolidated commit carries `env.sh` + the `benchmark` pointer.
   **Files to modify:**
   - `./env.sh`

2. **Step 2:** Re-stamp all nine executable lanes at the new pin (deploy order and
   detach-and-poll discipline as the 2026-11-19 resume; CHERI lanes stay outside).
   **Files to modify:**
   - `./tmp/verification/2026-11-20-env-bench-9645e57-restamp.py`

3. **Step 3:** Gate at the new pin + the redzone evidence.
   - `compare_lanes.py` at `eb19132`, nine lanes, explicit `--stamp`; expect 0
     out-of-expect everywhere.
   - The variables diff (round-9 vs new stamps, per lane, `redzone_inter_obj_*`) and
     the redzone-consumer code comparison, verbatim in the report.
   **Files to modify:**
   - `./tmp/verification/2026-11-20-env-bench-9645e57-gate.py`

4. **Step 4:** Close out.
   - README: Pins row → `eb19132` (batch `9645e57` + its adjudication amendment);
     caveat dating current; the redzone certification
     noted if the diff is empty (the fix's value is the certification, stated once).
   - Final Results records that the bench-side `nonalloc-redzone-distance…` deferral's
     retirement condition is met (its deletion rides the bench repo's `/update-and-commit`
     hand-off — never by a session here).
   **Files to modify:**
   - `./README.md`

## Guidance for Planner

- Authored by the researcher session that verified the bench landing and measured the
  R1 baseline from the round-9 stamps (including the variables values and the x86_64
  divergence).
- Runs in this repo — no copy step.
- After this cycle, the deferral ledger's only substantive open item is the bench-side
  `riscv64-cfi-class-registry-gaps` record, both of whose remaining items are gated on
  the NEMU divergence adjudication — the research cycle this session proposed and the
  user has queued.

## Commit Log

- cb29fec — 2026-11-20 — Pin the bench at eb19132 and re-stamp the nine lanes; adjudicate the two stop-gate moves

## History

| Date | Event | Outcome |
|------|-------|---------|
| 2026-11-20 | Plan drafted (researcher session; bench landing `9645e57` verified in-tree; R1 baseline measured from the round-9 stamps: redzone published values −8/−8/+8/72, x86_64 −1/−1/+1) | — |
| 2026-11-20 | Coder round: Step 1 complete — `env.sh` pin `92f7deb` → `9645e57` with the correctness-batch provenance comment; preflights green (bench HEAD = pin, worktree clean, four caches); stale-pre-state issue filed and resolved by the plan amendment above | Step 1 complete |
| 2026-11-20 | Tester round: preflights 10/10; `riscv64` re-stamped clean (245/246 records identical, 0/20 redzone consumers moved, variables diff empty — Risk R2's certification realised); `riscv64-cfi` **R1 STOP** (two moves outside the allowance: `cfi-return-to-peer-func` 30 → 1 deterministic, residue 120 undeclared); repro probe confirmed determinism vs draw-dependence; cycle stopped at 2/9 lanes, gate not yet satisfiable as nine-lane; two issues filed | Steps 2–3 halted at 2/9 — adjudication pending |
| 2026-11-20 | Bench adjudication landed (`eb19132`): peer-func A1 structural with the qemu-30 retraction, residue 120 declared and the space restated open-ended, the lib-batch canary rule recorded in bench `CLAUDE.md`; layout-probe evidence `layout_moved: true` | Both R1 findings adjudicated; pin retained at `9645e57` |
| 2026-11-20 | Plan revised (rev 2, researcher session): R1 allowance amended per the adjudication, tester contract updated (peer-func expected values qemu=1/NEMU=30, residue record exception-class, declared-30 qemu corrected to 1/16, the in-guest dynamic probe added to the round brief) | Cycle resumes |
| 2026-11-20 | Pin reconciliation (operating session): the submodule pointer sits at `eb19132` (the adjudication amendment on top of the batch), so the delivered pin is `eb19132`; Step 1/3/4 pin references completed `9645e57` → `eb19132`; resumed coder round bumps `env.sh` to match | Cycle resumes at `eb19132` |
| 2026-11-20 | Resumed coder round: Step 1 completed at `eb19132` (env.sh + adjudication provenance; preflights green; report `-2.json`) | Step 1 complete |
| 2026-11-20 | Resumed tester round: 7/9 lanes stamped clean at `eb19132` — riscv64, riscv64-cfi (residue draw 136 declared; peer-func 1 as adjudicated), riscv64-nemu, riscv64-nemu-cfi (**peer-func 30 as expected**), x86_64, aarch64, aarch64-pa; redzone certification (empty diff) realised on every stamped lane; G8 dynamic probe PASS (old-pin binary rc 30 with one cause-18 software check at `sspopchk t0` in `install_siginfo_handler`, link 0x2ffc; new-pin rc 1 before staging, zero software checks); seven-lane compare_lanes exit 0; **aarch64-pa R1 STOP** on `cfi-return-to-instruction-in-stack` 16 → 19 — diagnosed as a round-9 baseline outlier (4/4 at the pin, 5/6 historical at 19; issue filed) | Steps 2–3 at 7/9 — adjudication |
| 2026-11-20 | User adjudication (re-baseline): 19 accepted as the record's stable value; round-9's 16 documented as a one-off ASLR/layout draw; plan revised (rev 3, R1 allowance (iv)); issue resolved | Rev 3 — cycle resumes for aarch64-bti, aarch64-mte, the nine-lane gate |

## Plan Metadata

```json
{
  "plan_id": "2026-11-20-env-bench-9645e57-restamp",
  "steps": [
    "Step 1: Bump the bench pin.",
    "Step 2: Re-stamp all nine executable lanes at the new pin.",
    "Step 3: Gate at the new pin + the redzone evidence.",
    "Step 4: Close out."
  ],
  "coder_files": [
    "./env.sh"
  ],
  "tester_files": [
    "./tmp/verification/2026-11-20-env-bench-9645e57-restamp.py",
    "./tmp/verification/2026-11-20-env-bench-9645e57-gate.py"
  ],
  "verification_scripts": [
    "./tmp/verification/2026-11-20-env-bench-9645e57-restamp.py",
    "./tmp/verification/2026-11-20-env-bench-9645e57-gate.py"
  ],
  "retire_inventory": [
    "./tmp/reports/2026-11-20-env-bench-9645e57-restamp-coder-2026-11-20.json",
    "./tmp/reports/2026-11-20-env-bench-9645e57-restamp-coder-2026-11-20-2.json",
    "./tmp/reports/2026-11-20-env-bench-9645e57-restamp-tester-2026-11-20.json",
    "./tmp/reports/2026-11-20-env-bench-9645e57-restamp-tester-2026-11-20-2.json",
    "./tmp/reports/2026-11-20-env-bench-9645e57-restamp-tester-2026-11-20-3.json",
    "./tmp/verification/2026-11-20-env-bench-9645e57-restamp.py",
    "./tmp/verification/2026-11-20-env-bench-9645e57-gate.py",
    "./tmp/verification/2026-11-20-env-bench-9645e57-repro.py",
    "./tmp/verification/2026-11-20-env-bench-9645e57-repro-pa.py"
  ],
  "doc_files": [
    "./README.md"
  ],
  "repo_mode": "Private",
  "document_overrides": []
}
```

## Audit Accumulation

None yet.

## Documentation

Step 4 covers the only movement: `README.md`'s Pins row and caveat dating. No other doc
moves (no lane mechanics, structure, or code contract changes).

## Final Results

COMPLETED 2026-11-20. Delivered pin `eb19132` (the correctness batch `9645e57` plus its
adjudication amendment): all nine executable lanes re-stamped, each R1-clean under the
amended allowance; the nine-lane gate passes (`compare_lanes` exit 0, zero
out-of-expect, every lane's disposition profile equal to the round-9-derived profile,
plain totals 225/21 on both riscv64 lanes; arming profile reproduced — no code 20,
declared-30 delivery 1/16 qemu / 12/16 NEMU, calibrators 30/0, sweep rows at 1).
All figures are 2026-11-20 measurements; stamps
`results/<lane>/20261120T*` are the record.

- **Redzone publication certified (Risk R2's success shape):** the published variables
  are unchanged on every lane (−8/−8/+8, heap 72) and none of the 20 consumers moved —
  the fix's observable on this host is the certification itself. The bench-side
  `nonalloc-redzone-distance-written-before-match` deferral's retirement condition is
  met; its deletion rides the bench repo's `/update-and-commit` hand-off.
- **Peer-func disposition complete end-to-end:** adjudicated structural (bench
  `eb19132`), the divergence prediction reproduced on the re-stamp (qemu-CFI 1,
  NEMU-CFI 30), and the G8 dynamic probe pinned the mechanism — old-pin binary dies at
  `sspopchk t0` in `install_siginfo_handler` (rc 30, one cause-18 software check), the
  new-pin binary exits 1 before staging with zero software checks.
- **Two R1 stops, both adjudicated:** `cfi-return-to-peer-func` 30 → 1 (bench
  `eb19132`, structural, the qemu 30 retracted as an accidental exit-path fault) and
  aarch64-pa's `cfi-return-to-instruction-in-stack` 16 → 19 (user re-baseline; round-9's
  16 the one-off ASLR/layout draw). The residue space was declared open-ended with 120
  (bench `eb19132`); its resumed draw scored declared.
- **Rounds:** coder ×2 (initial bump to `9645e57`; resumed completion at `eb19132`),
  tester ×3 (batteries + first stop + diagnosis; resumed stamp + second stop + the
  dynamic probe; final two lanes + the nine-lane gate). Reports:
  `…-coder-2026-11-20{,-2}.json`, `…-tester-2026-11-20{,-2,-3}.json`; issues: the two
  adjudicated items closed on the re-stamp evidence, the stale-pre-state issue resolved
  by plan amendment, the aarch64-pa outlier resolved by user re-baseline.
- **Docs:** README Pins row → `eb19132`; caveats updated for the open-ended residue
  space, the peer-func retraction (declared-30 1/16 qemu), and the re-baselined
  aarch64-pa baseline. Consolidated commit via `/update-and-commit`: `env.sh` +
  `benchmark` pointer + `README.md`.
- **Standing lesson (recorded in bench `CLAUDE.md` and the handover):** a source-level
  "delivery-neutral" bench delta is not binary-neutral — any `lib/` touch rebuilds every
  corpus binary and layout-sensitive records can move; future batches get a one-run
  armed-lane canary before an env re-stamp is planned.
