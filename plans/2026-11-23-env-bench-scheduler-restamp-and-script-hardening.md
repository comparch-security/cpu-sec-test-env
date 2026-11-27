# Plan: Env — pin the scheduler-safety bench batch, land the lane-script hardening batch (12 items), and carry the nine-lane re-stamp that evidences both

**Plan ID:** 2026-11-23-env-bench-scheduler-restamp-and-script-hardening
**Created:** 2026-11-23

## Issue Log

| Issue | Status | Found | Resolved | Resolved By |
|-------|--------|-------|----------|-------------|
| [lane-script-hardening-batch](./tmp/reports/defer-issue-lane-script-hardening-batch.json) | Resolved | 2026-10-14 | 2026-11-24 | Step 1 landed all twelve items (items 1/3/12 by the operating session; 2/4/5/6/8/9/10/11 by the coder round; 7 dissolved with evidence). Resolved on the tester's gates: 55/55 teeth assertions + record-level D1 green (report tester-2026-11-24). The deferral file retires by user hand-off at close. |
| [restamp-byte-identity-contract-unsatisfiable](./tmp/reports/2026-11-23-env-bench-scheduler-restamp-and-script-hardening-restamp-byte-identity-contract-unsatisfiable.json) | Resolved | 2026-11-24 (tester, D0) | 2026-11-24 | User adjudication: D0/D1 reworded to the record-identical form (Rev 2) — results.json carries per-run wall-clock timers, so byte identity was never satisfiable; the tester's continue-on-timer-fields judgment accepted (all 246 canary codes identical). The issue file retires by user hand-off at close. |
| *(cross-cycle note)* | — | — | — | The pin bump consumes `2026-11-23-bench-scheduler-safety-batch` (bench repo): its two scheduler deferrals retire **bench-side** at that plan's close, not here. This cycle's re-stamp is that batch's behavioural evidence (byte-identical codes). |

## Immediate Actions

*(added 2026-11-24 by the operating session, after the deny-profile discovery —
this session's settings deny Write/Edit under `scripts/**`; root files and
docs are writable. Coder: read this section FIRST — part of Step 1 is already
landed.)*

**Already landed (do NOT redo):**

- `env.sh` — `BENCH_COMMIT` bumped to `83bb545d194d935f655729a4ca5857c07ff8b1c5`
  with the new top stanza (the 04f880b pattern).
- Item 12 — `.gitignore` gains `node_modules/`, `package.json`, `package-lock.json`.
- Item 3 — both dump recipes (Makefile x86_64 + aarch64) wrapped in
  `$(call acquire_lane_lock,...)`.
- Item 1 — README layout block now names `build/<lane>/manifest.json` and
  `build/<lane>/corpus/manifest.json`, and the riscv64-nemu parenthetical is
  corrected (image under `build/riscv64-nemu/platform/`, staged corpus under
  `build/riscv64-nemu/corpus/` — verify against `scripts/riscv64_nemu/prepare.sh:72-73`).
- Item 7 — **DISSOLVED**: `scripts/common/build_corpus.sh` no longer exists
  (absorbed 2026-10-31 into `scripts/common/stage_corpus.sh`, which derives
  every shim prefix from the env.sh pins — `SHIM_PREFIX` per lane at
  stage_corpus.sh:171/179/195/214/229, `SHIM_ARG` at
  scripts/riscv64/build_image.sh:177-180). No edit; record in the report.
- Hunch re-verification (done first, per the plan): **item 10 confirmed** —
  probe `bash -c 'set -euo pipefail; mapfile -t P < <(printf "a\nb\n"; exit 3); echo survived'`
  prints "SURVIVED with 2 rows": the pattern is live at
  `scripts/common/stage_corpus.sh:338-340`. **Item 11 confirmed** — cpio
  writes its diagnostics (and its block-count line) to stderr and
  `2>/dev/null` hides them (probe: `cpio -o -H bogus` silenced vs visible).
- Bench worktree residue (Rev 1's eleven 0-byte files): **already gone** —
  `git -C benchmark status --short` is empty at `83bb545`. No hand-off owed.
- Deferral re-anchoring: items 5 and 10 cite `build_corpus.sh`, which is now
  `scripts/common/stage_corpus.sh` (guard at :95-108, `rm -rf` at :343, PLAN
  read at :338-340). Item 11's defect exists at TWO post-rearchitecture sites:
  `scripts/riscv64_nemu/venue/build-image.sh:402` (the plan's named site) and
  `scripts/riscv64/build_image.sh:368` (same line inherited by the split) —
  fix BOTH.

**Coder's remaining work (Step 1 — items 2, 4, 5, 6, 8, 9, 10, 11):**

1. **Item 2** — new `scripts/common/aarch64_makeflags.sh`: one composer
   `aarch64_makeflags()` echoing `ARCH=$ARCH CXX=$AARCH64_CXX ASM=$AARCH64_AS
   OBJDUMP=$AARCH64_OBJDUMP` plus ` $ENABLE_FLAG=yes` when ENABLE_FLAG is
   non-empty (byte-identical to both current compositions — they were verified
   equal, so this is NO evidence correction: D4's "pre-fix compositions
   differed" branch does not fire). Source it at prepare.sh's sys_info
   composition (the `mf="ARCH=..."` block) and run.sh's export block; delete
   the two duplicated compositions; update the "MUST match" comments to name
   the one-composer invariant.
2. **Item 4** — `scripts/cheri/build_toolchains.sh` `fetch_cheribuild()`: on a
   cache hit, read the recorded `cheribuild-tarball-sha256:` from
   `$VERSIONS` (this read MUST stay inside fetch_cheribuild — version_stamp.sh
   rewrites versions.txt after it returns; the call order already guarantees
   this), re-hash `$TARBALL`, refetch on mismatch AND on absent record
   (fail-closed, mirroring build_kernel.sh's verified cache); keep the
   post-fetch record block unchanged. Mind `set -e`/pipefail: guard the
   `sed | head` pipeline with `|| true` inside the substitution.
3. **Item 5** — `scripts/common/stage_corpus.sh`: after the existing OUT_DIR
   case (and BEFORE the caller-lock check, so a scratch invocation gets the
   refusal without holding the lock): normalize trailing slashes off OUT_DIR,
   then for each of `$BUILD_DIR`/`$RESULTS_DIR` refuse when
   `case "$ROOT/$rooted/" in "$OUT_DIR"/*)` matches (equality or ancestry —
   OUT_DIR *inside* build/ stays legal). Di message names the wholesale
   `rm -rf`. Exit 2.
4. **Item 10** — `scripts/common/stage_corpus.sh` PLAN read: replace
   `mapfile -t PLAN < <(python3 ...)` + the `-gt 0` check with
   `plan_raw=$(python3 ...) || { di "...parser failed (rc=$?)..."; exit 1; }`,
   then `[ -n "$plan_raw" ] ||` the no-stageable-artifact error, then
   `mapfile -t PLAN <<< "$plan_raw"`. Command substitution propagates the rc;
   the healthy path's rows are unchanged.
5. **Item 6** — new `scripts/common/fetch.sh` carrying the VERBATIM `fetch()`
   (byte-identical body, including its `# ---- fetch:` comment line — the two
   current copies are byte-identical to each other); build_kernel.sh and
   build_busybox.sh replace their definitions with
   `. "$ROOT/scripts/common/fetch.sh"` (ROOT is defined above both sites).
6. **Item 8** — `scripts/cheri/dialect_probe.sh` verdict branch: fix-text==0 ∧
   as-is≠0 → the current "accepted ... grounded in the fix-text variant"
   wording; both==0 → "accepted" with an explicit does-not-discriminate note;
   as-is==0 ∧ fix-text≠0 → a new inconclusive branch stating the contradiction
   (untranslated body assembles, vendored fix text does not, no verdict can be
   grounded in fix-text); both≠0 → the current "rejected" wording. The
   accepted branches must keep avoiding the "reject" substring.
7. **Item 9** — `scripts/aarch64/run.sh`: immediately after the
   `(cd benchmark && timeout ...)` line, `[ -s benchmark/test/acc-read-func-func-opcode.tmp ] || die "..."` naming the shim at `$SHIM_DIR` as the likely cause (the bench
   Makefile's rule at benchmark/Makefile:595 produces it through the PATH'd
   objdump; its absence means the shim never resolved and bare objdump fell
   back to the host x86 tool).
8. **Item 11** — drop `2>/dev/null` from the cpio pack line at BOTH sites
   (venue/build-image.sh:402, scripts/riscv64/build_image.sh:368); the fix's
   comment notes cpio's own diagnostics — including its block-count line — now
   reach the deploy log.

**Coder constraints:** every item is delivery/gate-neutral (stratum framing);
verbatim-move discipline on item 6; byte-identical MAKEFLAGS strings on
item 2; `bash -n` every edited file; do not touch env.sh/Makefile/.gitignore/
README (done); do not run any lane (Step 2 is the tester's); the bench
submodule stays untouched at the pin; write the session-coder report
`./tmp/reports/2026-11-23-env-bench-scheduler-restamp-and-script-hardening-coder-2026-11-24.json`
with the schema's Required fields (type, plan_id, date, steps_completed,
build_result, build_warnings, issues_filed, out_of_scope, doc_suggestions,
files_modified), recording item 7 as dissolved and the item-2 no-change
evidence finding.

**Tester state note (added 2026-11-24 after the coder round landed):**

- Step 1 is COMPLETE: this session landed env.sh/.gitignore/Makefile/README
  (items 1/3/12 + pin bump); the coder round landed items 2/4/5/6/8/9/10/11
  (report `./tmp/reports/2026-11-23-env-bench-scheduler-restamp-and-script-hardening-coder-2026-11-24.json`,
  schema-PASS; all eleven touched scripts `bash -n` clean; item 7 dissolved;
  item 2 confirmed NO evidence correction). The diff was line-verified by the
  operating session before this note.
- D0 execution: `make ARCH=riscv64 enable_riscv64_cfi=yes deploy` then
  `make ARCH=riscv64 enable_riscv64_cfi=yes run` (the deploy re-pays the full
  kernel build — no Image cache by design; the variant reads the SHARED
  `build/riscv64/` inputs it then refreshes). Assert
  `results/riscv64-cfi/<fresh>/results.json` record-identical (Rev 2 form) to
  `results/riscv64-cfi/20261122T062523Z/results.json` (+ `variables.json`,
  which that lane publishes) BEFORE any other lane starts.
- D3 note: the OUT_DIR guard sits BEFORE the caller-lock check in
  stage_corpus.sh, so the scratch-invocation refusal (OUT_DIR=$ROOT/build →
  exit 2, nothing deleted) needs no lock. The cache re-hash negative control
  (broken recorded hash in build/cheri/versions.txt) makes fetch_cheribuild
  delete the cached tarball and attempt a real refetch — codeload is
  reachable from this host; restore the record line after the probe and let
  the refetch re-seed the cache, or restore the tarball from the probe's own
  fetch.
- D2 shape: `python3 scripts/common/compare_lanes.py --lanes
  x86_64,aarch64,aarch64-pa,aarch64-bti,aarch64-mte,riscv64,riscv64-cfi,riscv64-nemu,riscv64-nemu-cfi`
  with explicit `--stamp <lane>=<fresh-dir>` for all nine and `--out` under
  `tmp/verification/` — the fresh stamps ARE at env.sh's BENCH_COMMIT, so no
  `--registry-pin` is passed. Expected per-lane clean/declared: x86_64 220/26,
  aarch64 227/19, pa 217/29, bti 227/19, mte 3/229 masked 14, riscv64 225/21,
  riscv64-nemu 225/21, armed 212/34 ×2; ooe 0; divergence empty.
- The aarch64 lanes now carry the item-9 shim assert: if it fires on the real
  lanes, that is a stop-and-diagnose finding, never a re-run.

## Guidance for Coder

- **Stratum framing:** every item below is delivery/gate-neutral — none touches
  the corpus, the registry, or what any record exits with. The re-stamp's
  assertion stays crisp: every lane's `results.json` **record-identical** (Rev
  2 form) to its
  predecessor stamp. Any record move is a stop-and-diagnose with exactly two suspect
  strata (bench scheduler vs env script) — bisect by reverting the script item,
  never by re-running.
- The pin bump mirrors the established convention: `BENCH_COMMIT` → the bench
  plan's single commit; the `# ---- bench pin` comment block gains the new
  stanza (the `04f880b` stanza pattern); `bash -n env.sh` stays clean;
  `git -C benchmark rev-parse HEAD` equals the new pin, bench tree clean.
- Per-item contracts (details in the deferral's problem field, re-verified by the
  reviewer at line level except (10)/(11) — re-verify those two first):
  1. `README.md:81` results-layout block vs what collectors write. **Direction
     (recommended): fix the text** — point at the two build-tree manifest paths
     (`build/riscv64/corpus/manifest.json`, `build/riscv64/manifest.json`), mark
     `variables.json` conditional. Choosing "copy the manifest into stamps"
     instead would be a declared layout delta — more moving parts; only take it
     if the planner judges the stamp self-containedness worth it.
  2. `scripts/aarch64/prepare.sh:127-130` + `run.sh:96-100` — compose the
     MAKEFLAGS string once (shared helper or run.sh reading the recorded
     string). **Check first whether the two compositions already differ**: if
     they do, the fix intentionally corrects the recorded `sys_info` evidence —
     a documented evidence correction, not a codes delta.
  3. `Makefile:147-149` (x86_64 dump) + `:170-175` (aarch64 dump) — wrap both in
     the shared `acquire_lane_lock` body per the Makefile header contract
     (recommended); the alternative (documenting dump as lock-exempt) weakens
     the contract for no gain.
  4. `scripts/cheri/build_toolchains.sh:46-49` — on a cache hit, re-hash the
     tarball against the sha256 recorded in `build/cheri/versions.txt`;
     refetch on mismatch (mirror `build_kernel.sh:43-50`).
  5. `scripts/common/build_corpus.sh:38-51,63` — extend the `OUT_DIR` refusal to
     `$ROOT/$BUILD_DIR`, `$ROOT/$RESULTS_DIR` (and their parents) before the
     `rm -rf`.
  6. `scripts/riscv64/build_kernel.sh:41-68` + `build_busybox.sh:33-60` —
     extract `fetch()` into `scripts/common/fetch.sh`, sourced by both (verbatim
     move; no behavior change).
  7. `scripts/common/build_corpus.sh:60` — derive the objdump shim triple from
     `$RISCV64_OBJDUMP` the way `build_image.sh:79` does.
  8. `scripts/cheri/dialect_probe.sh:135-142` — branch the verdict on which
     variant exited 0; the "accepted" wording requires the fix-text variant to
     be the one that passed.
  9. `scripts/aarch64/run.sh:82-84` — after the run, assert the shim was
     exercised (`test/acc-read-func-func-opcode.tmp` exists and is non-empty);
     on absence, fail naming the shim as the likely cause.
  10. `scripts/common/build_corpus.sh:78-99` — check the parser's exit status
      explicitly before consuming the rows (re-verify the hunch first).
  11. `scripts/riscv64_nemu/venue/build-image.sh:224` — `cpio` stderr to the
      deploy log, not `/dev/null` (re-verify the hunch first).
  12. `.gitignore` — add `node_modules/`, `package.json`, `package-lock.json`.

1. **Step 1:** Pin bump + stanza, then the twelve hardening items.
   **Files to modify:**
   - `./env.sh`
   - `./scripts/aarch64/prepare.sh`
   - `./scripts/aarch64/run.sh`
   - `./Makefile`
   - `./scripts/cheri/build_toolchains.sh`
   - `./scripts/common/build_corpus.sh`
   - `./scripts/common/fetch.sh`
   - `./scripts/riscv64/build_kernel.sh`
   - `./scripts/riscv64/build_busybox.sh`
   - `./scripts/cheri/dialect_probe.sh`
   - `./scripts/riscv64_nemu/venue/build-image.sh`
   - `./.gitignore`

## Guidance for Tester

- **D0 — the canary-letter decision (from the bench batch's coder report):** the
  bench coder's erratum established that `mss/read-cross-segment.cpp` IS a link
  input (of its own 24 case binaries), so the canary rule's letter brushes the
  batch, and the rule's remedy — a one-run armed-lane canary before the re-stamp
  is planned — lands on this cycle. **Decision: the canary IS the re-stamp's
  first leg.** Run `riscv64-cfi` first (deploy + run, detach-and-poll), assert
  its `results.json` record-identical (Rev 2 form) to `20261122T062523Z` before any other lane
  starts; that one armed-lane run satisfies the rule's remedy at zero extra
  cost, and its pass unlocks the remaining eight lanes. A record move on that
  first
  lane stops the cycle outright (the offset-confinement analysis would be
  falsified — escalate to the research note, never re-run); a per-run timer
  field is not a move.
- **The re-stamp is this cycle's behavioural evidence for BOTH strata** — the
  bench scheduler batch's neutrality and the hardening items' transparency.
  Procedure per the 2026-11-22 cycle: one lane at a time (lock discipline),
  native lanes via their `run` targets, the four guest lanes
  `deploy`+`run` with the detach-and-poll boot pattern; long rounds detached
  with logs and harvested as they land. Lane order: **riscv64-cfi first (D0),
  then riscv64, riscv64-nemu, riscv64-nemu-cfi, then the four aarch64 lanes and
  x86_64.**
- **D1 — the load-bearing gate (record-identical, Rev 2):** every lane's fresh
  `results.json` is **record-identical** to its predecessor stamp — the whole
  document equal after dropping the per-run wall-clock fields (`run-time` on
  every lane, `make-time` on the host lanes), every record's `result` and
  `file-size` identical — and `results.dat` identical modulo the same timers;
  `variables.json` stays byte-identical where the lane publishes it.
  Predecessor stamps: x86_64 `20261120T112333Z`,
  aarch64 `20261120T112345Z`, aarch64-pa `20261120T113723Z`, aarch64-bti
  `20261120T141532Z`, aarch64-mte `20261120T141833Z`, riscv64
  `20261122T061335Z`, riscv64-cfi `20261122T062523Z`, riscv64-nemu
  `20261120T111437Z`, riscv64-nemu-cfi `20261120T112041Z`. Byte identity is
  unsatisfiable by construction and never was the real contract: results.json
  has carried the timers since 20261027T065632Z and no historical stamp pair
  matches byte-for-byte (filed as restamp-byte-identity-contract-unsatisfiable;
  amended by user adjudication 2026-11-24). Any record move: stop and
  diagnose (bisect the two strata) — never re-run to make it pass. The
  calibration publishes the same offsets at the same pins.
- **D2 — the gate:** `scripts/common/compare_lanes.py` evidence-mode over the
  nine fresh stamps, explicit `--stamp` pins (immunity to strays), `--out` under
  `tmp/verification/`: exit 0, ooe 0, per-lane clean/declared identical to the
  2026-11-22 graded counts (x86_64 220/26, aarch64 227/19, pa 217/29, bti 227/19,
  mte 3/229 masked 14, riscv64 225/21, riscv64-nemu 225/21, armed 212/34 ×2),
  divergence set empty.
- **D3 — hardening checks with teeth:** `make ARCH=x86_64 dump` while a scratch
  holder owns the lock → refused (item 3); the OUT_DIR guard refuses
  `$ROOT/build` in a scratch invocation → refused, nothing deleted (item 5); a
  scratch cache-hit run re-hashes the cheribuild tarball (item 4); the aarch64
  run's shim-exercised assert fires on a shim-less scratch PATH (item 9, tested
  by negative control in scratch, not on the real lane).
- **D4 — sys_info evidence:** the aarch64 stamps' recorded MAKEFLAGS string
  equals the exported one (item 2's single-source proof). If the pre-fix
  compositions differed, the change is the documented evidence correction.
- **D5 — fingerprint assertions:** every stamp's `versions.txt` names the new
  `BENCH_COMMIT`; the guest lanes' `sys_info.txt`/meta record the same bench
  commit; the NEMU interpreter sha256 unchanged (no NEMU rebuild in this cycle).
- `make clean` discipline after any bench-tree contact; the bench worktree ends
  clean at the new pin.
2. **Step 2:** Nine-lane re-stamp + delta/gate assertions + the hardening teeth.
   **Files to modify:**
   - `./tmp/verification/2026-11-23-env-scheduler-restamp-gate.py`

## Guidance for Planner

- Documentation hooks fire on three fronts: **pins changed** (README Pins table's
  bench row + Known caveats pin claims + `doc/lanes.html` pin rationale); **lane
  mechanics changed** (item 1's README results-layout fix; item 3's dump-lock
  behavior → `doc/architecture.html`/`doc/lanes.html` keep-in-sync); and the
  lane-script deferral's closure. README's armed-class and residue bullets are
  stable from the 2026-11-23 update — untouched unless D1 surprises.
- Close-out retirements (user hand-offs, post-landing): `./tmp/reports/
  defer-issue-lane-script-hardening-batch.json` (this repo, identity-checked);
  the bench batch's two scheduler deferrals retire bench-side in that plan's own
  close.
- This cycle's single consolidated commit carries: env.sh bump + stanza, the
  twelve script fixes, the doc sync. The re-stamp evidence stays under
  `tmp/verification/` (machine-local).
- Runs in this repo. Sequence: after the bench plan lands (its canary-free
  neutrality is structural; its commit is the pin target).

3. **Step 3:** Documentation sync and close-out.
   **Files to modify:**
   - `./README.md`
   - `./doc/lanes.html`
   - `./doc/architecture.html`

## Summary

One env cycle pays for two debts. The bench scheduler-safety batch
(`2026-11-23-bench-scheduler-safety-batch`, landed first) requires a nine-lane
re-stamp to prove recorded codes unchanged — the expensive artifact this cycle
already owns — so the twelve lane-script hardening items of the env repo's only
open deferral ride it at zero extra re-stamp cost, and the hardened scripts get
behavioural evidence under real lane runs in the same pass. The re-stamp's
assertion is deliberately strict (Rev 2 form): every lane's `results.json`
record-identical to its predecessor stamp — the whole document equal minus the
per-run wall-clock timers, every `result` and `file-size` identical — and
`variables.json` byte-identical where published, the comparison gate
green with identical graded counts, divergence empty. Plus the hardening teeth:
the dump lock refuses, the OUT_DIR guard refuses the dangerous path, the cache
re-hashes, the shim assert fires on a missing shim. At close: the env repo's
deferral ledger is empty, and the workspace's two scheduler-level latent defects
are fixed with nine-lane evidence.

## Repo Mode

Private. Commit messages carry no tooling attribution; no plan/tmp artifacts
staged. Single consolidated commit at close per the standing doctrine.

## Document Overrides

The keep-in-sync surfaces named in Step 3. Nothing else; INTERNAL.md stays
untouched (bench-side prose, drifted, out of scope).

## Risks

- **Two strata under one delta assertion**: if D1 moves, bisect by reverting one
  script item in scratch — the plan forbids re-run-to-green. The bench batch's
  own gates (G1 in-range neutrality, G2 rejection proof) make the scheduler
  stratum the less likely suspect.
- **Item 2's evidence correction**: if the two MAKEFLAGS compositions differ
  today, the recorded `sys_info` string changes by design — documented in the
  cycle's results, asserted equal to the export afterwards (D4).
- **Item 1's direction**: fix-the-text (recommended) keeps stamp layout stable;
  copy-the-manifest would be a declared layout delta requiring its own D-item.
- **Boot flakiness on the four guest lanes**: the detach-and-poll pattern with
  per-lane logs; a boot that dies is re-diagnosed from its console, never
  silently re-run into a green-looking stamp.

## Proposed Changes

- `./env.sh` — `BENCH_COMMIT` → the bench batch's commit (+ stanza).
- `./scripts/**`, `./Makefile`, `./.gitignore` — the twelve hardening items.
- `./README.md`, `./doc/lanes.html`, `./doc/architecture.html` — the sync hooks.
- `./tmp/verification/2026-11-23-env-scheduler-restamp-gate.py` — the gate.

## Guidance for Planner

*(see above)*

## Commit Log

- b380e51 — 2026-11-24 — Pin the bench scheduler batch and land the lane-script hardening

## History

| Date | Event | Detail |
|------|-------|--------|
| 2026-11-23 | Drafted v1 | Researcher session, from the lane-script deferral (12 items, file:line contracts), the bench batch's successor contract, and the 2026-11-22 re-stamp procedure |
| 2026-11-24 | Rev 1 — the canary-letter decision | The bench batch landed (`83bb545`) with a coder erratum: `read-cross-segment.cpp` IS a link input, so the canary rule's letter brushes the batch and its remedy remands to this cycle. Rev 1 adopts the resolution: the canary IS the re-stamp's first leg (riscv64-cfi, asserted byte-identical before the remaining lanes) — new D0, lane order updated. Also noted: the bench worktree root carries eleven 0-byte residue files that must be removed (user hand-off) before the deploy preflight can pass |
| 2026-11-24 | Executed + Rev 2 — the re-stamp landed; D0/D1 amended to record-identical | Step 1 split across profiles (planner session: env.sh/Makefile/.gitignore/README items 1/3/12; coder round: items 2/4/5/6/8/9/10/11; item 7 dissolved — `build_corpus.sh` no longer exists post-absorption; item 2's pre-fix compositions verified byte-equal, no evidence correction). The tester round re-stamped all nine lanes at `83bb545` (9/9 rc=0; stamps 20261123T180128Z … 20261123T184408Z): every lane record-identical to its predecessor (246/246 codes; whole document minus `run-time`/`make-time` identical; `variables.json` byte-identical ×8), compare gate exit 0 with the exact graded counts and an identical 237-record divergence table, 55/55 hardening-teeth assertions, D4 composer-equality green, D5 fingerprints green, bench clean at the pin. The literal byte-identity contract proved unsatisfiable by construction (results.json has carried per-run wall-clock timers since 20261027T065632Z; no historical stamp pair ever matched byte-for-byte) — filed as restamp-byte-identity-contract-unsatisfiable; the tester continued on the codes-level assertion and the user adjudicated Rev 2, accepting that judgment and amending D0/D1 to the record-identical form. `lane-script-hardening-batch` resolved on the tester's gates. Rev 1's eleven residue files were found already gone (no hand-off owed) |

## Final Results

**COMPLETED 2026-11-24.** Pin `BENCH_COMMIT` `04f880b998565138c5697ca769811113914d603b` → `83bb545d194d935f655729a4ca5857c07ff8b1c5` with the scheduler-safety stanza; twelve hardening items landed (items 1/3/12 by the planner session; 2/4/5/6/8/9/10/11 by the coder round; 7 dissolved — `scripts/common/build_corpus.sh` no longer exists post-absorption; item 2's pre-fix compositions verified byte-equal, so no evidence correction). Nine-lane re-stamp green: 9/9 lanes rc=0, every lane record-identical to its predecessor (the Rev 2 form, user-adjudicated via issue restamp-byte-identity-contract-unsatisfiable), compare gate exit 0 with the exact graded counts and an identical 237-record divergence table, 55/55 hardening-teeth assertions, D4 composer-equality green, D5 fingerprints green, bench clean at the pin. Docs synced (README Pins table, Output-layout timer paragraph, three stale re-stamp citations, doc/architecture.html lock paragraph, CLAUDE.md Rules dump-lock bullet + Structure helpers). Issue Log: both rows Resolved; the env deferral ledger ends empty at hand-off.

### Known Caveats

- The record-identical (not byte-identical) delta form is this plan's lasting convention for re-stamp gates: `results.json`/`results.dat` carry per-run wall-clock `run-time`/`make-time` fields, so byte identity is unsatisfiable by construction — no historical stamp pair ever matched byte-for-byte.
- The two superseded verification scripts `tmp/verification/2026-11-23-env-{lane-run,hardening-teeth}.sh` match no sweep shape (`.py`) — residue named in the commit summary, retired only on the user's explicit instruction.

## Retire Inventory

Post-commit sweep, as recorded: session reports
`tmp/reports/2026-11-23-env-bench-scheduler-restamp-and-script-hardening-{coder-2026-11-24,tester-2026-11-24}.json`,
the issue report `tmp/reports/2026-11-23-env-bench-scheduler-restamp-and-script-hardening-restamp-byte-identity-contract-unsatisfiable.json`,
the verification scripts `tmp/verification/2026-11-23-env-{scheduler-restamp-gate.py,hardening-teeth.py,lane-driver.py,lane-run.sh,hardening-teeth.sh}`,
the gate output `tmp/verification/2026-11-23-restamp-gate/`, the nine lane logs
`tmp/verification/2026-11-23-<lane>.log`, and the round logs
`tmp/logs/2026-11-23-env-bench-scheduler-restamp-and-script-hardening-*.log*`.
The deferral `defer-issue-lane-script-hardening-batch.json` retires by user
hand-off (identity-checked) — the env repo's deferral ledger ends this cycle
empty.

## Plan Metadata

```json
{
  "plan_id": "2026-11-23-env-bench-scheduler-restamp-and-script-hardening",
  "created": "2026-11-23",
  "status": "draft",
  "steps": 3,
  "files_to_modify": ["./env.sh", "./scripts/aarch64/prepare.sh", "./scripts/aarch64/run.sh", "./Makefile", "./scripts/cheri/build_toolchains.sh", "./scripts/common/build_corpus.sh", "./scripts/common/fetch.sh", "./scripts/riscv64/build_kernel.sh", "./scripts/riscv64/build_busybox.sh", "./scripts/cheri/dialect_probe.sh", "./scripts/riscv64_nemu/venue/build-image.sh", "./.gitignore", "./README.md", "./doc/lanes.html", "./doc/architecture.html", "./tmp/verification/2026-11-23-env-scheduler-restamp-gate.py"],
  "deferrals_closed": ["lane-script-hardening-batch"],
  "hardening_items": 12,
  "lane_runs": 9,
  "delta_contract": "record-identical per lane vs the listed predecessor stamps (Rev 2, 2026-11-24): results.json equal minus the per-run run-time/make-time wall-clock fields (every result and file-size identical), results.dat equal modulo the same timers, variables.json byte-identical where published; byte identity was never satisfiable (issue restamp-byte-identity-contract-unsatisfiable, user-adjudicated)",
  "predecessor": "2026-11-23-bench-scheduler-safety-batch (bench repo; lands first)",
  "free_mode_assessment": "Operable — in-tree edits, local lane boots (all pins cached), local gate; no network after the bench plan's commit exists locally",
  "retire_inventory": [
    "./tmp/reports/2026-11-23-env-bench-scheduler-restamp-and-script-hardening-coder-2026-11-24.json",
    "./tmp/reports/2026-11-23-env-bench-scheduler-restamp-and-script-hardening-tester-2026-11-24.json",
    "./tmp/reports/2026-11-23-env-bench-scheduler-restamp-and-script-hardening-restamp-byte-identity-contract-unsatisfiable.json",
    "./tmp/verification/2026-11-23-env-scheduler-restamp-gate.py",
    "./tmp/verification/2026-11-23-env-hardening-teeth.py",
    "./tmp/verification/2026-11-23-env-lane-driver.py",
    "./tmp/verification/2026-11-23-env-lane-run.sh",
    "./tmp/verification/2026-11-23-env-hardening-teeth.sh"
  ],
  "residue_named_not_swept": "./tmp/verification/2026-11-23-restamp-gate/ (the plan's own mandated --out name), the nine tmp/verification/2026-11-23-<lane>.log run logs and the tmp/logs round logs are cited evidence or carry no plan-id-prefixed filename — kept",
  "closing_condition": "all nine stamps record-identical to their predecessors (Rev 2 form); compare gate exit 0 with the graded counts and an empty divergence set; hardening teeth green; deferral + issue files retired by user hand-off; single consolidated commit"
}
```
