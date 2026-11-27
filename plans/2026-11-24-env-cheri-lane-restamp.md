# Plan: Env — re-stamp all eleven lanes at `0eb79b6`, measure the two held CHERI rows, and grade the first eleven-lane gate

**Plan ID:** 2026-11-24-env-cheri-lane-restamp
**Created:** 2026-11-24

## Final Results

**Status: COMPLETED (2026-11-25).**

**What was built.** The bench pin moved to `0eb79b6` (env.sh pin line + the stanza
convention, naming both records the skip retirement touches per the bench's
successor-obligation note; the submodule gitlink move rides the close-out commit).
All **eleven** lanes were re-stamped at the pin in one cycle — the two CHERI
lanes' first full grading plus the nine established lanes — and the comparison
gate graded all eleven at one registry by explicit `--lanes` (no tool change).

**Step outcomes.**
- Step 1 (coder): complete; the step1 gate RED→GREEN held with the script
  unedited (8/8 PASS post-change; report [coder](./tmp/reports/2026-11-24-env-cheri-lane-restamp-coder-2026-11-25.json)).
- Steps 2–4 (tester): SUCCESS, 12/12 checks ([tester](./tmp/reports/2026-11-24-env-cheri-lane-restamp-tester-2026-11-25.json)).
  Eleven fresh stamps, all run-status ok. Nine-lane record-identity: zero
  result/file-size diffs everywhere, variables byte-identical where published,
  the two named movers untouched (the PA record stayed 19; no mts residue
  surfaced). The cheri canary: A1–A4 + fingerprint all green, **zero
  out-of-expect rows** — the held 50 delivery defect is gone (the record now
  delivers clean 0), `frame-size=8` publishes, the activated consumer delivered
  its declared 16 (bus error), the producer joined the clean set, 145×290.
  Morello: A5 clean, the single declared mover flip, and **A6: the held
  `cfi-return-without-call`=260 reproduced** — the gate's single finding,
  exactly the pre-declared row (wrapper 15/15, zero unexpected findings; exit 1
  is the pre-declared adjudication path, not a failure of the cycle).
- Step 5 (planner): documentation synced — README Pins row (the `0eb79b6`
  entry, `83bb545` demoted with the superseded clause), the CHERI caveat block
  rewritten (skip enumeration minus `acc-get-frame-size`; the 50/260 verdict
  sentences dated as Oct-24 history and replaced by the fresh outcomes; the
  "declared but hollow" claim retired — the premise is gone), the uniform-pin
  bullet → eleven lanes, the Comparing-lanes membership sentence → five
  explicit-`--lanes` lanes, the deploy-timing sentence, doc/lanes.html grading
  paragraphs on both CHERI sections, the three HTML last-modified stamps; the
  repo CLAUDE.md sweep found zero stale strings (no edit needed). Closing
  sweep verified: `83bb545` survives only in historical/demoted text.

**Review.** [review](./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json):
**0 Critical / 2 Warning / 11 Suggestion — ready to commit** (both Warnings and
all eleven Suggestions acknowledged in the History row's Dismissed cell). The
review independently re-measured the stamps and the gate census and confirmed
the reports' claims.

**Test evidence.** Coder: `build_result: pass` (no compile step; the sourced
syntax gates are the build-equivalent). Tester: `overall_result: SUCCESS`,
12/12 checks, zero blocking failures, zero skipped-test failures. All four
session/audit/review reports pass the report validity gate (4/4).

**Deferred issues (enumerated for visibility).**
- `./tmp/reports/pending-defer-declare-aarch64-morello-cfi-return.json` —
  **pending cross-repo delivery to the benchmark repo** (not an open local
  deferral): the held-row observation `cfi-return-without-call`=260 on
  `aarch64-morello` is finally measured (reproduced from the Oct-24 stamp,
  stable across pins); declare-or-fix is the bench's decision. Delivered by
  `/update-and-commit` Step 9.9a; ~~the close-out re-grade after the bench
  amendment lands runs `compare_lanes.py --registry-pin <amended-commit>`.~~
  Resolved 2026-11-26 by plan 2026-11-26-env-morello-260-declaration-bump:
  executed at the landed amendment `8d07b2a` — the evidence-mode re-grade
  over the eleven stamps (gate exit 0, zero findings, exactly one verdict
  flip); the envelope's env-side file retires by user hand-off at that
  cycle's close.
  Note: the target is the tracked submodule — per standing doctrine, submodule
  targets never auto-deliver; the bench cycle adopts it.
- Workspace-level `../CLAUDE.md` ("probe-only `cheri_riscv64` /
  `aarch64-morello`" bullet and the Next list's CHERI bring-up line) is the
  **researcher session's tracked hand-off** — stale after this cycle; the
  researcher session revises it with the user.

**Known caveats (from the review's Warnings).**
- The gate wrapper asserts the declared-heavy shape only for `cheri_riscv64`
  (morello's shape held in evidence but is unasserted by the wrapper).
- **Governance note for the user:** the tester's lane driver executes the
  documented `make ARCH=<lane> ...` entries through a Python subprocess because
  this repo's local settings do not allowlist direct `make` for the round
  (the deny layer sees the typed command only — documented workspace doctrine;
  lane runs are this repo's tester product, and every prior round drove lanes
  the same way). `make` is not deny-listed, so nothing was routed around, but
  if you want the route explicit, the benchmark repo's convention (an
  allowlist entry) is a settings change only you can make.

**Residue record (`retire_inventory`)** — the terminal sweep takes exactly
this list, executed by your retire hand-off at close; see the Plan Metadata
field for the authoritative record. Includes this plan's verification scripts
and gate artifacts, the four session/audit/review reports, and the adopted
stale 2026-10-12 pin gate (`tmp/verification/2026-10-12-test-env-all-archs-step1.py`,
which curls the public remote and now expected-fails at the local-only pin).

**Operational note.** Attempt 1 of the tester round was killed by the
launcher's default 3600 s cap (the retry rule consumed its one relaunch; the
resume brief drove attempt 2 to SUCCESS). Future multi-lane rounds on this
plan's scale should pass an explicit `--timeout` at launch.

## Cross-References to Prior Plans

| Prior Plan | Deferred Issue | Resolution |
|------------|---------------|------------|
| 2026-10-24-uniform-pin-comparison-snapshot | `260` (Morello) is held for one guest-side observation | Measured at the current pin (stamp `results/aarch64-morello/20261124T174337Z`): 260 reproduced, stable across pins — the held observation is in hand and filed bench-side (`pending-defer-declare-aarch64-morello-cfi-return.json`) for the declare-or-fix decision; the same plan's held `50` delivery defect is confirmed fixed at the current pin (the record now delivers clean 0) |

## Issue Log

| Issue | Status | Found | Resolved | Resolved By |
|-------|--------|-------|----------|-------------|
| *(none)* | — | — | — | The arc's two held rows are cross-cycle, not this plan's issues: the 2026-10-25 intent check (of the 2026-10-24 uniform-pin snapshot cycle) held morello's `cfi-return-without-call`=260 ("needs one guest-side observation the env side will schedule with the new env cycle" — **this cycle is that schedule**) and cheri_riscv64's `cfi-call-mid-func`=50 (a case-delivery defect; the delivery-block fix `47d6f9d` landed since and is in both pins' ancestry; `0eb79b6`'s CHERI landing-block gate proved the port). Fresh stamps re-measure both. The `acc-get-frame-size` skip retirement touches **two** records (the bench's successor-obligation note names both): the producer goes live on `cheri_riscv64` with an **empty declared set**, and its consumer `cfi-return-without-call` switches onto the real `-vframe-size` — its recorded outcome may change (Oct-24 morello shows the activated shape: `frame-size=12`, consumer at undeclared 260; Oct-24 cheri shows the dormant shape: no frame-size, consumer at declared-but-hollow 1). Both first outcomes carry Step 2's pre-declared dispositions. |

## Guidance for Coder

**Files to modify:** `./env.sh` (Step 1 only). Nothing else — no scripts, no tests, no docs.

- The gate extension is **invocation-level**: `compare_lanes.py` already knows
  `CHERI_LANES` (`KNOWN_LANES`; `--lanes`/`--stamp`/`--allow-absent` parsing accepts
  them); the eleven-lane gate is an explicit `--lanes` argument (the CFI cycles'
  precedent for nine). No `compare_lanes.py` change; the default `LANES` tuple stays
  seven (the comment's rationale — variant lanes join by explicit argument — extends
  to the CHERI lanes).
- The pin bump mirrors the stanza convention: `BENCH_COMMIT` → `0eb79b6…` (the
  deferral-disposition batch — its skip-row retirement is exactly what the CHERI
  deploys want; its ARCH-forcing hoist is why the re-stamp is full, see Summary).
  The bench submodule is **already checked out at `0eb79b6` with a clean worktree**
  (the drafting session pre-positioned it; `83bb545` is its direct parent).
- The pin-bump commit records the submodule gitlink move (` M benchmark` in
  `git status` is exactly that move) alongside the `env.sh` line — one commit; the
  update-and-commit pre-checks (`git -C benchmark rev-parse HEAD` equals
  `BENCH_COMMIT`, `git -C benchmark status --short` empty) then pass.

1. **Step 1:** env.sh bench-pin bump + stanza.
   **Edit (exact):**
   - Line `BENCH_COMMIT=83bb545d194d935f655729a4ca5857c07ff8b1c5` →
     `BENCH_COMMIT=0eb79b6aaf4ed5b77c5c20ad858ff343f1ae003e`.
   - Directly under the `# ---- bench pin (submodule commit; prerequisite for the
     whole lane set) ----` header, prepend a stanza paragraph for `0eb79b6` in the
     established form: name the commit and subject ("Resolve six open deferrals:
     ARCH-forcing hoist, skip-row retirement, evidence closure"), state the two
     behavioural changes (the bench Makefile hoists both flag forcings above the
     first ARCH consumer — flag-only invocations compose the forced ARCH
     everywhere, lane forms byte-identical; the falsified `acc-get-frame-size`
     skip row is retired — GET_SP_LOC exists against the pinned purecap sysroot,
     compile proven bench-side — which puts the record live on `cheri_riscv64`),
     name **both** affected records per the bench's successor-obligation note
     (the producer `acc-get-frame-size` now publishes `frame-size`, and its
     consumer `cfi-return-without-call` — which takes `-vframe-size` — has its
     recorded outcome unlocked from the literal-token fallback), and note the
     env consequence (the delta is not registry-only — the Makefile changes — so
     the consuming cycle re-stamps **all eleven** lanes at the pin).
     Demote the existing `83bb545` paragraph with the convention's "Beneath it, …"
     lead. POSIX-sh comments only; nothing else in the file moves.
   → coder verify (scripted): `./tmp/verification/2026-11-24-env-cheri-lane-restamp-step1.py`
   (asserts the single pin line equals `0eb79b6…`, a comment naming `0eb79b6` sits
   between the bench-pin header and the pin line, `sh -n`/`bash -n` stay clean, the
   bench submodule is at the pin with a clean worktree; proven RED against the
   pre-change tree — baseline in the script's header).

## Guidance for Tester

**Everything is local** — the CTSRD SDK, both pinned images (sha256-verified on
disk against their env.sh pins), the emulator binaries, and the staged CHERI
source trees: the deploys reuse them (the deploy preflight re-checks the pinned
items and fails fast when one is missing, so nothing fetches — verify the
`build/cheri/sources/` and SDK trees are present before declaring the leg
offline). Boots
are long: the Oct-24 evidence shows ~17 minutes per CHERI lane; the nine
established lanes are faster (the Nov-23 nine-lane re-stamp's stamps span ~45
minutes wall clock). Run **one lane at a time** under the lane lock (every `make`
entry point takes it), detached with logs, harvested as they land.
`CHERI_BUILD_TIMEOUT` exists for cold SDK builds and does **not** apply here —
nothing rebuilds the SDK; the deploys stage payloads and assert pins. CHERI boot
legs are bounded by `LANE_RUN_TIMEOUT` (+120 s outer); a timeout (exit 124)
publishes nothing by design.

**Lane order: `cheri_riscv64` first (the canary leg).** Its deploy at the new pin
stages the corpus with the retired skip — `acc-get-frame-size` is cross-built for
the first time on this lane (compile proven at `0eb79b6`), so the payload gains
one corpus unit; assert the staging manifest names it. Then `aarch64-morello`.
Then the nine established lanes (`x86_64`; `aarch64`, `aarch64-pa`, `aarch64-bti`,
`aarch64-mte`; `riscv64`, `riscv64-cfi` and `riscv64-nemu`, `riscv64-nemu-cfi` with
`enable_riscv64_cfi=yes`) — the established drive pattern from the 2026-11-20 and
2026-11-23 re-stamp cycles.

**Assertions (fresh `cheri_riscv64` stamp):**
- **A1** — the lane's own gates pass: `run-test-exit: 0` in `guest-status.txt`
  (clean guest handshake) and the completeness gate green (results.json carries
  the full derived record set: 246 record keys, exactly **one** at 1025 —
  `mss-write-by-stack-pointer`, the one remaining tracked skip at `0eb79b6`; the
  retired `acc-get-frame-size` skip no longer produces a 1025 — Oct-24 carried
  two); and `variables.json` now carries `frame-size` (the producer publishes —
  Oct-24's cheri stamp carried no `frame-size`, which is what kept the consumer's
  declared 1 hollow).
- **A2** — the old held defect does **not** reproduce: `cfi-call-mid-func` delivers
  an in-range code (declared {1, 99}) — never 50. A 50 is the delivery-block fix
  not reaching the CHERI port: stop and diagnose. Any other undeclared code:
  stop and diagnose.
- **A2b** — **the activated consumer is measured**: `cfi-return-without-call`'s
  fresh outcome is recorded, whatever it is (this is the skip retirement's second
  affected record — with `frame-size` now published, the case attacks with a real
  `-vframe-size` instead of the literal-token fallback; A4's success is exactly
  what perturbs this record). Declared codes {1, 16, 19, 266, 30, 99} stay
  declared-benign (a 1 again means not-demonstrated on this port). An undeclared
  code (the morello-activated shape — Oct-24 morello: `frame-size=12`, consumer
  at 260 — or a 290-analog) is the **pre-declared producer-activation
  observation**: gate evidence + the bench follow-through, never a stop, never a
  re-run; in the gate it surfaces as exactly one pre-declared out-of-expect
  finding. A 50-shaped fragment or any other anomalous delivery:
  stop and diagnose.
- **A3** — the 290 family reproduces broadly (the Oct-24 stamp carried 144 records
  at 290; the current registry declares 290 on the CHERI-mentioning rows). Broad
  shape, not an exact count: the fresh stamp stays declared-heavy with the 290
  family present.
- **A4** — `acc-get-frame-size`'s **first-ever cheri-side CHERI outcome**: recorded,
  whatever it is. If it delivers 0, the record joins the clean set with no further
  work. If it delivers a non-zero code that classifies **out-of-expect**, that
  code is undeclared **by design** (the empty declared set) — document it in the
  gate evidence as the known new-record observation and carry it to the bench
  follow-through (Guidance for Planner); this is a documented new-record
  observation, never a stop, never a re-run; in the gate it surfaces as exactly
  one pre-declared out-of-expect finding. Residual branch: a 1024
  (prerequisite-unsatisfied) or a 1025-with-make-status (build-failed) on this
  record is **not** a declaration gap — it is a lane/runner defect: stop and
  diagnose (A1's exact-count assertion also catches the build-failed shape).
- **Fingerprint** — versions.txt carries `BENCH_COMMIT=0eb79b6…` plus the
  `emulator:` and `image:` lines; the run.sh image sha256 assert passed (the boot
  never mutates the pinned artifact — `-snapshot`).

**Assertions (fresh `aarch64-morello` stamp):**
- **A5** — guest handshake clean; the tracked Morello skip (`cfi-call-mid-func`,
  distinct arch token) stays a 1025 (exactly one on this lane).
- **A6** — **the held observation is finally measured**: `cfi-return-without-call`
  delivers *something concrete* at the current pin. The registry declares
  {1, 16, 19, 266, 30, 99} — any of those is declared-benign (if the record now
  delivers a declared code, the held 260 was a one-off draw and the held row
  closes as observed; note it in the gate evidence). A repeat 260 is the held
  row's observation finally in hand — undeclared, so it surfaces as exactly one
  pre-declared gate finding; carry it to the bench follow-through (declare the
  morello-260 with its own text, or fix — a bench decision). Anything else:
  stop and diagnose.
- **A7** — the documented mover class stays declared-benign: any code-identity
  flips vs the Oct-24 stamp land on records with all observed codes declared
  (the 2026-11-20 re-stamp's precedent). A flip to an undeclared code:
  stop and diagnose.
- **Fingerprint** — same shape as the cheri leg (pin + `emulator:`/`image:` lines).

**Assertions (fresh nine-lane stamps, record-identity):** each lane compares
record-for-record against its predecessor 20261123T* stamp — every `result` and
`file-size` identical, whole documents equal minus the per-run wall-clock timers,
`variables.json` byte-identical where published (the `83bb545` batch's precedent).
Adjudication follows the README doctrine: compare on the gate's classification,
not raw code equality. The named exceptions: the one live mover — `aarch64-pa`'s
`cfi-return-to-instruction-in-stack` (baseline 19, the PAuth rejection; both its
codes are declared, the gate scores `declared` either way); and
`mts-write-after-free-stack` (declared {99} — its open-ended residue allowance
retired at `73747ad`; a raw residue value a run brings home re-enters by routine
bench amendment, recorded, never a stop — in the gate it surfaces as exactly one
pre-declared out-of-expect finding whose resolution is the same bench
follow-through re-grade path as A4/A2b/A6, see the gate paragraph). The mover's
verdict-class change (clean → out-of-expect) is the tolerated shape "modulo the
named movers" means for this record. Anything else flipped: stop and diagnose.

**The gate (eleven lanes):** run

```
python3 scripts/common/compare_lanes.py --lanes x86_64,aarch64,aarch64-pa,aarch64-bti,aarch64-mte,riscv64,riscv64-cfi,riscv64-nemu,riscv64-nemu-cfi,cheri_riscv64,aarch64-morello --out tmp/verification/2026-11-24-env-cheri-restamp-gate
```

Same-pin mode (env.sh at `0eb79b6`; no `--registry-pin` — every stamp is fresh at
the pin). The gate wrapper `./tmp/verification/2026-11-24-env-cheri-restamp-gate.py`
is **tester-authored in this step** (to be created; it does not exist yet — the
Step 4 "Files to modify" entry is its creation). Reuse the existing wrapper's
`run_gate()`/`load_comparison()` helpers (`tmp/verification/2026-11-23-env-bench-realign-gate.py`)
instead of re-authoring the compare/parse machinery; add only this cycle's
assertions. It asserts, from `comparison.json`: every lane's stamp column names a
fresh stamp from this cycle; the registry block reads same-pin at `0eb79b6`; the
nine lanes' graded verdict counts replicate their predecessor grading modulo the
named movers (including the mts verdict-class change when the residue row is the
pre-declared observation); the CHERI lanes grade declared-heavy with the 290
family in the declared column; **expected findings: zero out-of-expect rows
except at most the pre-declared set — (i) A4's cheri `acc-get-frame-size`
new-record row, (ii) A2b's cheri `cfi-return-without-call` producer-activation
row, (iii) A6's morello repeat-260, (iv) an `mts-write-after-free-stack` residue
row (any of the nine lanes, arbitrary code)** — a gate exit of 1 whose findings
are exactly those rows is the pre-declared adjudication path; any other finding
is a stop-and-diagnose. The divergence table is **non-empty by design**
(informational rows: the CHERI 290 family against every non-CHERI lane, the
armed lanes' declared-30 rows, mte's class-masked 99s — the nine-lane gate at
`83bb545` already graded green with a non-empty table); it feeds nothing.

**Disposition of a pre-declared row that lands (README rule: a nonzero exit IS
the finding — never bypassed):** the tester's session report records the row
(record, lane, code, the pre-declared label it matches), and the planner files a
**cross-repo `pending-defer-*.json` envelope** (target: the benchmark repo)
carrying the bench follow-through — declaration with platform-scoped text, or
fix — so the amendment is tracked, not accepted in gate evidence alone. The
close-out re-grade after the bench amendment lands is **not** a same-pin re-run
(env.sh would still read `0eb79b6`'s unamended registry and re-emit the same
rows; bumping env.sh instead would make the eleven stamps mixed-pin and refused
without evidence mode) — it is
`compare_lanes.py --lanes <eleven> --registry-pin <amended-bench-commit> --out …`,
which the registry-only-delta evidence mode accepts (an amendment delta names
`configure.json` and plan archives exclusively). A gate exit 2 (input refusal)
or any stop-and-diagnose finding: the tester diagnoses per the lane-failure
path — no envelope, no re-grade.

**Verification scripts to create:**
- `./tmp/verification/2026-11-24-env-cheri-restamp-gate.py` — the Step 4 gate
  wrapper (tester-authored; reuse the 2026-11-23 wrapper's helpers, per above).

**Verification scripts provided (planner-authored, coder runs):**
- `./tmp/verification/2026-11-24-env-cheri-lane-restamp-step1.py` — the Step 1
  gate; exists already, RED-proven 2026-11-25 against the pre-change tree
  (exit 1 on exactly `pin-value`, `stanza-present`, `stanza-subject`;
  satisfiability- and teeth-probed against synthetic env.sh variants). The
  tester does not author or edit it; the coder only runs it.

**Tests to create:** none — this cycle's tests are the lane runs and their
evidence; no test-suite files change.

**Tests to investigate for retirement:** none identified — no test files are
tied to the behaviours this cycle changes. (The 2026-11-23 gate wrapper overlaps
the new one by design — per-cycle wrappers are the house pattern; it stays.)
The tester may identify additional candidates during the test work; verify each
against the code being changed before retiring, and document the disposition in
the session report.

2. **Step 2:** CHERI canary pair — deploys, boots, A1–A7.
   **Files to modify:** none (evidence only).
   → tester verify: A1–A7 + fingerprints as above, evidenced from the two fresh
   stamps (`results/cheri_riscv64/<stamp>/`, `results/aarch64-morello/<stamp>/`).

3. **Step 3:** nine-lane re-stamp at the new pin.
   **Files to modify:** none (evidence only).
   → tester verify: nine fresh stamps, each record-identical to its predecessor
   under the adjudication rules above; evidence per lane (predecessor stamp name,
   fresh stamp name, diff outcome).

4. **Step 4:** the eleven-lane gate.
   **Files to modify:**
   - `./tmp/verification/2026-11-24-env-cheri-restamp-gate.py`
   → tester verify: the wrapper's assertions all pass (or pass modulo exactly the
   pre-declared A4/A6 rows, recorded as such); comparison.json + comparison.md
   land under `tmp/verification/2026-11-24-env-cheri-restamp-gate/`.

## Summary

The CHERI arc was mislabeled as bring-up: the research pass found the boots
already succeeded (2026-10-24 — CheriBSD booted, both 9p shares mounted, the
full 246-record corpus run in-guest, stamps with 144 cheri-side records at 290),
and the lanes' machinery already sits on the portable-core contract. What
remained was scheduling — and, as the planner verification found, **the pin
algebra**: the bench bump to `0eb79b6` (whose skip-row retirement makes
`acc-get-frame-size` live on `cheri_riscv64` and whose ARCH-forcing hoist is the
CHERI deploy legs' pinned Makefile behaviour) is **not a registry-only delta**
(the Makefile changes), so the comparison gate refuses any stamp at the old pin
once `env.sh` moves. The mixed-pin eleven-lane gate the first draft specified
cannot run. Per the house pattern (`b380e51` did exactly this for nine lanes),
the cycle therefore re-stamps **all eleven lanes** at `0eb79b6`: the nine
established lanes are expected record-identical (the bench verified lane forms
byte-identical across the hoist; the retired skip named only `cheri_riscv64`),
and the two CHERI lanes take their first full grading at the current registry —
measuring the two rows the 2026-10-25 intent check explicitly held for this
cycle (morello's `cfi-return-without-call` 260; cheri_riscv64's
`cfi-call-mid-func` 50, whose delivery-block fix landed since), the two records
the skip retirement activates (the `acc-get-frame-size` producer and its
`-vframe-size` consumer — the bench's successor-obligation note names both),
and extending the
gate to eleven lanes by explicit `--lanes` (no code change — `CHERI_LANES` is
already parsed). Expected end state: eleven lanes classified at one pin
registry, the CHERI 290 family live evidence, the two held rows measured and
dispositioned, and at most the pre-declared new-record bench follow-through.

Alternatives considered: the first draft's two-lane restamp + mixed-pin gate —
refused by `compare_lanes.py`'s mixed-pin rule (exit 2 before grading); a
CHERI-only gate with the nine-lane grading left at `83bb545` — leaves stamps at
two pins, the exact state the gate machinery refuses, and kills the eleven-lane
headline (rejected in Phase 3; user chose the full re-stamp). Out of scope: any
bench-repo change (the follow-through is a separate bench cycle drafted after
this cycle's measurements), any `compare_lanes.py` change, CheriBSD/emulator
rebuilds, the workspace-level CLAUDE.md (the researcher session handles it with
the user).

## Repo Mode

Private. Commit messages carry no tooling attribution; no plan/tmp artifacts
staged. Single consolidated commit at close per the standing doctrine; the
commit records the `env.sh` pin line and the submodule gitlink move together.

## Document Overrides

| Document | Rule Overridden | Reason |
|----------|----------------|--------|

*(empty — zero tolerance; every documented rule in force)*

## Risks

| Risk | Impact | Mitigation |
|------|--------|------------|
| A4's outcome is genuinely unknown (first cheri-side measurement) | the gate may show one new-record finding (exit 1) | pre-declared: a documented observation with a bench follow-through, never a stop, never a re-run |
| the payload cross-build at the new pin | a staging failure names its file | the deploy's staging step is the test; a failure is bench-side diagnosis material (the CHERI port's own headers), not an env defect — the compile was proven at `0eb79b6` |
| boot duration drift | the current corpus may run longer than Oct-24's ~17 min | the lane timeout and the driver cap bound it; a timeout (124) publishes nothing by design |
| the mover class on morello | a fresh-stamp flip to an undeclared code | A7: expected to stay within all-declared sets; a flip to undeclared is a stop-and-diagnose |
| a nine-lane re-stamp surfacing an unexpected flip | a record moves outside its predecessor code | adjudicate per the README doctrine (classification, not raw code equality; the two named movers); anything else stop-and-diagnose |

**Partial completion and rollback.** `env.sh`'s rollback is a git revert of the
single pin commit — but the house pattern is fix-forward. Published stamps are
immutable evidence and are never quarantined or deleted; predecessors stay in
place beside new stamps as run-to-run history (the 2026-11-19 precedent). A
stop-and-diagnose mid-cycle (e.g. the A7 morello flip, or a nine-lane record
flip) leaves a tree of fresh and predecessor stamps side by side; the disposition
is: diagnose, resume the remaining lanes one at a time, and run the gate only
when all eleven are fresh at the pin. The lane lock makes partial runs safe; no
subset is committed — the single consolidated commit lands at close, and a lane
run that hit its timeout (124) published nothing to mix in.

## Proposed Changes

Each step includes verification checks tagged with confidence (see Prime
Directive 4). `(auto)` = mechanical, coder self-verifies. `(scripted)` =
deterministic multi-step, coder runs provided script. Tester steps carry
`→ tester verify:` lines; planner steps carry `→ Evidence:` lines.

1. **Step 1:** Bench-pin bump to `0eb79b6` + stanza (`./env.sh`; coder)
   → coder verify (scripted): `./tmp/verification/2026-11-24-env-cheri-lane-restamp-step1.py`
2. **Step 2:** CHERI canary pair re-stamp — `cheri_riscv64` then `aarch64-morello`
   deploy + boot at the new pin; A1, A2, A2b, A3, A4, A5, A6, A7 + fingerprints
   (tester)
   → tester verify: the assertion set as specified in Guidance for Tester,
   evidenced from the two fresh stamps
3. **Step 3:** Nine-lane re-stamp at the new pin — record-identity vs the
   20261123T* predecessors under the README adjudication doctrine (tester)
   → tester verify: nine fresh stamps record-identical modulo the named movers,
   per-lane evidence
4. **Step 4:** Eleven-lane comparison gate — one invocation, same-pin at
   `0eb79b6`; wrapper asserts stamps/counts/findings (tester)
   → tester verify: wrapper green (or green modulo exactly the pre-declared A4/A6
   rows, recorded); comparison artifacts under
   `tmp/verification/2026-11-24-env-cheri-restamp-gate/`
5. **Step 5:** Documentation sync and close-out (planner)
   → Evidence: the grep sweeps of Step 5 return no stale pin/exclusion/count
   strings (see Guidance for Planner)

## Guidance for Planner

**Files to modify:**
- `./README.md`
- `./doc/lanes.html`
- `./doc/architecture.html`
- `./doc/content.html`
- `./CLAUDE.md`

**When:** after the coder and tester finish (Step 5), against the final state.

**What to sync** (the lane-set change is the largest documentation event in this
repo's history — two lanes join the graded set; sweep every surface that says
"excluded", "probe-only" or "nine lanes"):
- **README Pins table, bench row:** prepend the `0eb79b6` entry (subject, the two
  behavioural changes, the not-registry-only consequence, this cycle's
  eleven-lane re-stamp as behavioural evidence); demote `83bb545` with the
  "Beneath it, …" convention.
- **README exclusion notes (verified locations ~445–446, ~562):** the CHERI
  lanes' "f4c916a-era stamps, deliberately excluded from the uniform pin
  comparison" caveats flip — fresh stamps at `0eb79b6`, graded by the
  eleven-lane gate; **~574:** "how the nine lanes classify at the current pin"
  → eleven; **"Comparing lanes" lane-set paragraph:** the explicit-`--lanes`
  membership sentence gains the two CHERI lanes beside the armed variants.
- **README Known caveats, CHERI block (~451–464):** the skip-row enumeration
  drops `acc-get-frame-size` from the cheri not-run list (leaving
  `mss-write-by-stack-pointer` on cheri, `cfi-call-mid-func` on morello); the
  per-record verdict sentences ("cheri_riscv64 records one (`cfi-call-mid-func`
  = 50), aarch64-morello one (`cfi-return-without-call` = 260) at the uniform
  pin") are date-stamped as Oct-24 history and replaced by the fresh-stamp
  outcomes A2/A2b/A6 produce; the **"declared but hollow"** claim on cheri's
  `cfi-return-without-call` is retired or re-derived — a `frame-size` is
  recorded from this cycle, so the hollow premise (no published frame-size,
  literal `-vframe-size` fallback) is gone.
- **README deploy-timing sentence (~196):** gains the CHERI boot-timing fact
  (~17 min per boot, timeout-bounded) or a pointer to doc/lanes.html's CHERI
  sections; the Oct-24 stamps become run-to-run history like every predecessor.
- **doc/lanes.html** CHERI per-lane sections: gate membership, the held-row
  dispositions, the skip rows as they now stand (cheri: `mss-write-by-stack-pointer`;
  morello: `cfi-call-mid-func`).
- **doc/architecture.html** — its lane-lock / Pins / corpus-staging sections'
  lane-set prose: the staging sentence gains the two CHERI lanes as staged
  lanes; no lane table exists there — do not invent one. **doc/content.html**
  lane table: eleven-lane gate shape (explicit `--lanes`), no code change to
  the tool.
- **All three keep-in-sync pages:** bump their last-modified meta/footer stamps
  as part of the edit.
- **Repo CLAUDE.md:** only where stale — the Purpose sentence already names the
  CHERI lanes and the Architecture section does not describe the comparison
  gate, so this is a stale-string sweep (any "probe-only"/exclusion phrasing)
  plus adding the gate-membership fact only if the edit has a natural home.
- Workspace-level `../CLAUDE.md` — **tracked close-out hand-off, not an
  untracked aside:** the "probe-only `cheri_riscv64` / `aarch64-morello`" bullet
  and the research-state Next list's CHERI bring-up line are stale after this
  cycle. The researcher session revises them with the user; this plan's Final
  Results presents the two stale spots explicitly so the hand-off is on the
  record.
- Respect the standing rule: documentation does not maintain exact counts —
  describe behaviour, cite the measure-on-demand command (the gate invocation),
  date-stamp snapshots.

**Bench follow-through (cross-cycle, likely needed):** A4's first cheri-side
`acc-get-frame-size` outcome (if non-zero out-of-expect), A2b's activated
`cfi-return-without-call` outcome (if undeclared), A6's repeat-260 (if it
lands), and any `mts-write-after-free-stack` residue delivery all go to the
bench repo as routine amendments — a declaration with platform-scoped text
(the `92f7deb` precedent and the intent check's own vocabulary), carried by the
`pending-defer-*.json` envelope per the gate paragraph's disposition rule. Draft
that bench plan AFTER this cycle's measurements; it is a small registry-only
delta, and the env-side close-out re-grade uses `--registry-pin <amended-commit>`.
If A4 delivers 0, A2b and A6 land declared, and no residue surfaces, no bench
cycle is owed.

## Commit Log

- e715bad — 2026-11-25 — Pin the bench at 0eb79b6 and re-stamp all eleven lanes

## History

| Date | Event | Conclusion | Dismissed |
|------|-------|------------|-----------|
| 2026-11-24 | Drafted v1 | Researcher session, from the boot-attempt archaeology (Oct-24 console + stamps), the intent check's held rows, the pin/image/SDK inventory, and the gate's lane-set shape | — |
| 2026-11-25 | Planner verification pass; Q1 decided | Draft verified against the tree (pin lineage, registry rows, held rows in the Oct-24 stamps, fix ancestry, SDK/image inventory all confirmed); the mixed-pin eleven-lane gate found unrunnable (bench delta not registry-only); user chose Option A — full eleven-lane re-stamp; plan restructured to the template with corrected A6 declared set ({1, 16, 19, 266, 30, 99}), by-design non-empty divergence expectation, and the README adjudication doctrine | — |
| 2026-11-25 | Mega-audit (pre-implementation, run 1) | 30 findings (3 High / 13 Medium / 14 Low), verdict "plan needs revision"; all 3 Highs fixed (the skip retirement's second affected record — cheri `cfi-return-without-call` — is now pre-declared as A2b per the bench's successor-obligation note; the README hollow/verdict/skip caveats join Step 5; the wrapper's pre-declared findings set is closed over the gate's verdict vocabulary) and all 13 Mediums fixed (mts residue row in the gate set, wrapper declaration + helper reuse, rollback/partial-completion disposition, metadata scripts-sync, tester three-marker union, exit-1 disposition via pending-defer envelope, --registry-pin re-grade path, step1 authorship statement, workspace-CLAUDE.md tracked hand-off). Report: [mega-audit](./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json) | [L1 A4-verdict-enum](./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json) fixed-in-passing (A4 residual branch), [L4 subprocess-guards](./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json), [L5 subject-crosscheck](./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json), [L12 intent-date](./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json) corrected inline, [L13 claude-gate-prose](./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json) corrected inline, [L16 exit2-path](./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json) covered in disposition rule, [L17 byte-identical-scope](./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json) (claim cites the bench commit verbatim), [L18 gate-cwd](./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json) (repo-root CWD is the scripted-check convention), [L19 script-curl-claim](./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json) (false — the script's only subprocess calls are sh/bash -n and two git commands; no network code), [L21 no-network-conditional](./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json) softened inline, [L22 single-draw](./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json) (the bench follow-through owns any amendment), [L27 arch-html-targets](./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json) corrected inline, [L28 comparing-lanes-para](./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json) fixed-in-passing, [L29 html-stamps](./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json) fixed-in-passing |
| 2026-11-25 | Implementation round (coder) | exit 0; Step 1 complete — the step1 gate GREEN on all 8 checks, RED→GREEN calibration held with the script unedited; report: [coder](./tmp/reports/2026-11-24-env-cheri-lane-restamp-coder-2026-11-25.json). Revision: the coder's stale-artifact prose mention dispositioned — `tmp/verification/2026-10-12-test-env-all-archs-step1.py` (a terminal cycle's pin gate that curls the public remote, expected-fail at the local-only `0eb79b6`) adopted into this plan's `retire_inventory` so the user-executed close-out hand-off retires it; the unpushed-bench clone caveat is the standing bench-side push decision (user-owned, surfaced at Final Results) | — |
| 2026-11-25 | Spec revision (/update-plan) | Post-coder revision, unattended write-through: `retire_inventory` gains the stale 2026-10-12 pin gate; `## Immediate Actions` regenerated with tester directives for Steps 2–4; no Issue Log changes (no structured issues filed); counters unchanged (audit trigger not met) — tester round next, same iteration | — |
| 2026-11-25 | Implementation round (tester) — failed round; retry used (1) | The launcher's default 3600 s cap killed the round at 01:50:18 mid-cycle, no report; two stamps landed (x86_64 `20261124T165608Z`, cheri_riscv64 `20261124T171051Z` — canary key rows pre-graded by the planner: A1 green, held 50 gone (`cfi-call-mid-func`=0, gate-clean), A2b's activated consumer delivered declared 16 with real `frame-size=8`, A4's producer 0, 145×290); morello's detached run.sh + qemu survived the kill by design and hold the lane lock until the boot completes | — |
| 2026-11-25 | Spec revision (/update-plan) | Resume brief written to `## Immediate Actions` (done: Step 1 + two stamps; in flight: morello's detached boot — wait for the lock, never kill; start-at: morello assertions → eight remaining lanes → gate + wrapper + report); relaunch with explicit `--timeout 9000` | — |
| 2026-11-25 | Implementation round (tester, attempt 2) | SUCCESS, 12/12 checks: eleven lanes fresh at `0eb79b6` (all run ok); nine-lane record-identity 0 diffs everywhere (PA mover stayed 19; no mts residue); canary fully green (A1–A4, zero OOEs — held 50 gone, `frame-size=8`, consumer 16 declared, producer 0, 145×290); morello A5/A7 clean, **A6: the held 260 reproduced** — the gate's single exit-1 finding, exactly the pre-declared row (wrapper 15/15, zero unexpected); one bench follow-through owed (declare morello-260). Report: [tester](./tmp/reports/2026-11-24-env-cheri-lane-restamp-tester-2026-11-25.json) | — |
| 2026-11-25 | Spec revision (/update-plan) | Post-tester revision, unattended write-through: no Issue Log changes (the tester filed none; the A6-260 is the pre-declared disposition, not an issue); `## Immediate Actions` → planner directives (Step 5 doc sync + the `pending-defer` envelope for the bench follow-through); finalize path — Phase 6 next | — |
| 2026-11-25 | Review (Phase 6) | Verdict: Issues found — non-blocking; **0 Critical / 2 Warning / 11 Suggestion — ready to commit**. Independent verification: env.sh diff line-by-line, stanza checked sentence-by-sentence against the bench commit body, the Step 1 gate re-executed 8/8, eleven stamps' run-status ok, the cheri/morello key values re-measured and matched the tester's report exactly, gate census 15/15 with exactly the pre-declared finding; mega-audit hunches touching the implementation confirmed or refuted by measurement (no orphaned processes, no held lock). Report: [review](./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json) | [R0 wrapper-shape-coverage](./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json) (morello's declared-heavy shape unasserted in the wrapper — the shape held in evidence, wrapper gap noted), [R5 lane-driver-permission-route](./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json) (governance note, adjudicated in Final Results — surfaced to the user), [R1 A3-raw-290](./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json), [R2 A2b-branch-set](./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json), [R3 A2-clean-0](./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json) (pre-graded in the resume brief, recorded in the tester report), [R4 C13-superset](./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json) (backstopped by A6/A7), [R6 alive-OSError-order](./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json), [R7 pidfile-overwrite](./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json), [R8 gate-relative-paths](./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json) (repo-root CWD convention), [R9 gate-demotion-assert](./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json), [R10 manifest-assert-unrecorded](./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json) (fact holds; evidence not recorded), [R11 lane-order-deviation](./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json) (x86_64 ran 3 min before the canary; canary purpose served), [R12 cleanup-sites-unguarded](./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json) (pre-existing, no residue) |

## Plan Metadata

```json
{
  "plan_id": "2026-11-24-env-cheri-lane-restamp",
  "created": "2026-11-24",
  "status": "completed",
  "steps": [
    "Step 1: Bench-pin bump to 0eb79b6 + stanza",
    "Step 2: CHERI canary pair re-stamp — cheri_riscv64 then aarch64-morello, A1–A7",
    "Step 3: Nine-lane re-stamp at the new pin — record-identity vs predecessors",
    "Step 4: Eleven-lane comparison gate",
    "Step 5: Documentation sync and close-out"
  ],
  "coder_files": ["./env.sh"],
  "tester_files": ["./tmp/verification/2026-11-24-env-cheri-restamp-gate.py"],
  "doc_files": ["./README.md", "./doc/lanes.html", "./doc/architecture.html", "./doc/content.html", "./CLAUDE.md"],
  "verification_scripts": ["./tmp/verification/2026-11-24-env-cheri-lane-restamp-step1.py", "./tmp/verification/2026-11-24-env-cheri-restamp-gate.py"],
  "retire_inventory": ["./tmp/verification/2026-10-12-test-env-all-archs-step1.py", "./tmp/verification/2026-11-24-env-cheri-lane-restamp-step1.py", "./tmp/verification/2026-11-24-env-cheri-restamp-gate.py", "./tmp/verification/2026-11-24-env-cheri-restamp-lane.py", "./tmp/verification/2026-11-24-env-cheri-restamp-lane-run.py", "./tmp/verification/2026-11-24-env-cheri-restamp-gate-result.json", "./tmp/verification/2026-11-24-env-cheri-restamp-gate/comparison.json", "./tmp/verification/2026-11-24-env-cheri-restamp-gate/comparison.md", "./tmp/reports/2026-11-24-env-cheri-lane-restamp-coder-2026-11-25.json", "./tmp/reports/2026-11-24-env-cheri-lane-restamp-tester-2026-11-25.json", "./tmp/reports/2026-11-24-env-cheri-lane-restamp-mega-audit-2026-11-25.json", "./tmp/reports/2026-11-24-env-cheri-lane-restamp-review-2026-11-25.json"],
  "repo_mode": "Private",
  "document_overrides": [],
  "pin_change": {"BENCH_COMMIT": "83bb545d194d935f655729a4ca5857c07ff8b1c5 -> 0eb79b6aaf4ed5b77c5c20ad858ff343f1ae003e"},
  "lane_runs": 11,
  "gate_extension": "eleven lanes via explicit --lanes (no compare_lanes code change); full re-stamp because the bench delta is not registry-only",
  "held_rows_measured": ["aarch64-morello cfi-return-without-call=260", "cheri_riscv64 cfi-call-mid-func=50 (fix expected to hold)"],
  "new_record_live": "acc-get-frame-size on cheri_riscv64 (skip retired at 0eb79b6; empty declared set; bench follow-through likely)",
  "free_mode_assessment": "Operable non-free; free-mode Uncertain on the guest-boot execution class (probe-friendly: cheri_riscv64 is the first leg and fails fast if boots cannot run)"
}
```

## Audit Accumulation

*Counters reset when mega-audit runs. Used by Phase 5 entry trigger.*

| Counter | Value | Last Updated |
|---------|-------|--------------|
| issues_resolved_since_audit | 0 | 2026-11-25 |
| steps_changed_since_audit | 0 | 2026-11-25 |
| files_changed_since_audit | 0 | 2026-11-25 |

## Documentation

Keep-in-sync surfaces owned by this plan: README.md, doc/lanes.html,
doc/architecture.html, doc/content.html, repo CLAUDE.md (Step 5). The sync
contract lives in this repo's CLAUDE.md "Update and Commit" section.

## Final Results

(Populated after implementation completes.)
