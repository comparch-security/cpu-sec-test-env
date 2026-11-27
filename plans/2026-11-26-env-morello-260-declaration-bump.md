# Plan: Env — pin the morello-260 declaration and re-grade the eleven stamps (closes the pending-defer envelope)

**Plan ID:** 2026-11-26-env-morello-260-declaration-bump
**Created:** 2026-11-26

## Immediate Actions

**Planner:**
- Present the implementation for user approval (Final Results written; review gate passed).
- On approval: run `/update-and-commit` — the single consolidated commit records the `env.sh` pin line and the submodule gitlink move together (README/lanes.html doc sync rides it); at Step 10 author the guarded retire scripts: the pending-defer envelope (identity-checked, closing condition = this cycle's gate evidence + the bench-side `8d07b2a` landing) and the terminal sweep over `retire_inventory`.

**Coder, Tester:** none.

## Issue Log

| Issue | Status | Found | Resolved | Resolved By |
|-------|--------|-------|----------|-------------|
| [step1-gate-stanza-literal-unmatch](./tmp/reports/2026-11-26-env-morello-260-declaration-bump-step1-gate-stanza-literal-unmatch.json) | Resolved | 2026-11-26 | 2026-11-26 | [tester](./tmp/reports/2026-11-26-env-morello-260-declaration-bump-tester-2026-11-26.json) — the round's pre-check re-ran the fixed gate: exit 0, 9/9 PASS (normalize_stanza matching over the plan's verbatim stanza) |
| *(none — the arc's one open item is a pending cross-repo delivery, never copied into a plan Issue Log)* | — | — | — | `./tmp/reports/pending-defer-declare-aarch64-morello-cfi-return.json` (deferred 2026-11-25, target `benchmark`) was delivered bench-side by adoption — bench `8d07b2a` lands the declaration and its commit records `Resolved: declare-aarch64-morello-cfi-return` from the envelope (submodule targets never auto-deliver; the bench cycle adopted it). This cycle is its closing act env-side: pin the declaration, re-grade, and the envelope file retires by user hand-off at close (Guidance for Planner). No plan-scoped issue is created here. |

## Guidance for Coder

**Files to modify:** `./env.sh` (Step 1 only). Nothing else — no scripts, no
tests, no docs, no `compare_lanes.py` change (the gate is invocation-level).

- The bench submodule is **already checked out at `8d07b2a` with a clean
  worktree** (the drafting session pre-positioned it; `0eb79b6` is its direct
  parent). The ` M benchmark` line in `git status` is exactly that gitlink
  move — the close-out commit records it alongside the `env.sh` line, one
  commit; the update-and-commit pre-checks (`git -C benchmark rev-parse HEAD`
  equals `BENCH_COMMIT`, `git -C benchmark status --short` empty) then pass.
- Mid-cycle pin lag is inert **for this cycle only**: between drafting and
  Step 1, env.sh's pin (`0eb79b6`) lags the submodule (`8d07b2a`), which a
  lane deploy preflight would refuse — no lane runs in this cycle, and Step 1
  closes the gap.

1. **Step 1:** env.sh bench-pin bump + stanza.
   **Edit (exact):**
   - Line `BENCH_COMMIT=0eb79b6aaf4ed5b77c5c20ad858ff343f1ae003e` →
     `BENCH_COMMIT=8d07b2a5a78638b686919d2c9390b5a7e4dfce99`.
   - Directly under the `# ---- bench pin (submodule commit; prerequisite for
     the whole lane set) ----` header, prepend this stanza paragraph
     (POSIX-sh comments, the established form):

     ```
     # 8d07b2a declares the held morello outcome, "Declare the held morello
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
     ```
   - Demote the current head paragraph by its lead line only:
     `# 0eb79b6 is the deferral-disposition batch, "Resolve six open deferrals:` →
     `# Beneath it, 0eb79b6 is the deferral-disposition batch, "Resolve six open deferrals:`.
     Nothing else in the file moves.
   → coder verify (scripted): `./tmp/verification/2026-11-26-env-morello-260-declaration-bump-step1.py`
   — nine checks (pin line, stanza block, subject literals, demotion lead,
   `sh -n`/`bash -n`, submodule at the pin and clean). Calibrated 2026-11-26
   with the script unedited across the calibration (revision after issue
   `step1-gate-stanza-literal-unmatch` — the gate now normalizes comment
   prefixes/whitespace before literal matching, so wrapping cannot hide a
   literal): RED = `text_checks` over `git show HEAD:env.sh` (the exact
   pre-change text) fails exactly `pin-value`, `stanza-present`,
   `stanza-subject`, `predecessor-demoted`; GREEN = the live post-edit tree,
   exit 0, 9/9 PASS; satisfiability = the plan's VERBATIM fenced stanza
   block (extracted from this plan file) passes all six text checks; teeth =
   three wrong shapes each fail exactly their targeted checks (no-stanza →
   the three stanza checks; stanza-but-no-bump → `pin-value`;
   stanza-but-undemoted → `predecessor-demoted`). The Step 1 edit itself is
   **already applied** byte-exact by the first coder round (2026-11-26:
   20 ins / 2 del in env.sh, nothing else moved) — a retry round must not
   redo it. The tester does not author or edit the gate; the coder only
   runs it.

## Guidance for Tester

**Everything is local and cheap** — no lane runs, no deploys, nothing built,
no boots. The eleven stamps stay at their recorded pin (`0eb79b6`, named by
every stamp's `versions.txt`); the re-grade classifies them against the
**new** registry at `8d07b2a` read from the submodule's object store, which
the registry-only-delta evidence mode admits because the bench delta
`0eb79b6..8d07b2a` names `configure.json` + plan archives exclusively
(verified 2026-11-26). Run **strictly after Step 1** (the wrapper's A0 and
provenance checks read env.sh's pin). Repo-root CWD.

**The stamps (explicit `--stamp` pins; the newest-stamp default would pick
the same dirs — pin them anyway):**

| Lane | Stamp |
|------|-------|
| x86_64 | `results/x86_64/20261124T165608Z` |
| aarch64 | `results/aarch64/20261124T180821Z` |
| aarch64-pa | `results/aarch64-pa/20261124T181118Z` |
| aarch64-bti | `results/aarch64-bti/20261124T181415Z` |
| aarch64-mte | `results/aarch64-mte/20261124T181715Z` |
| riscv64 | `results/riscv64/20261124T183353Z` |
| riscv64-cfi | `results/riscv64-cfi/20261124T184614Z` |
| riscv64-nemu | `results/riscv64-nemu/20261124T185123Z` |
| riscv64-nemu-cfi | `results/riscv64-nemu-cfi/20261124T185709Z` |
| cheri_riscv64 | `results/cheri_riscv64/20261124T171051Z` |
| aarch64-morello | `results/aarch64-morello/20261124T174337Z` |

**The gate wrapper** `./tmp/verification/2026-11-26-env-morello-260-declaration-bump-gate.py`
is **tester-authored in this step** (it does not exist yet — the Step 2
"Files to modify" entry is its creation). Reuse the
`tmp/verification/2026-11-23-env-bench-realign-gate.py` wrapper's machinery —
`run_gate()`/`load_comparison()`/`refused()`, the provenance check over the
`registry` block, and `import compare_lanes as cl` for
`read_pin()`/`read_registry()`/`lane_rows()`/`FLAG_RE`/`validate_results()` —
never re-implement classification. Write the check census to
`./tmp/verification/2026-11-26-env-morello-260-declaration-bump-gate-result.json`
(the realign precedent); the sanctioned gate's artifacts land under
`./tmp/verification/2026-11-26-env-morello-260-declaration-bump-gate/`.

**Checks (exit 0 = all pass; any FAIL is stop-and-diagnose, never bypassed):**

- **Pre-check — the Step 1 gate goes GREEN:** run
  `./tmp/verification/2026-11-26-env-morello-260-declaration-bump-step1.py` —
  expect exit 0, 9/9 PASS (the planner fixed its literal-matching this
  revision, issue `step1-gate-stanza-literal-unmatch`; the calibration is in
  Guidance for Coder). Record the result in the session report — it is the
  confirmation that resolves that Issue Log row.

- **A0 — pin identity:** env.sh `BENCH_COMMIT` == `8d07b2a…` (via
  `cl.read_pin()`); benchmark HEAD == that pin; submodule worktree clean.
- **A1 — the sanctioned gate (Part A):** run
  `scripts/common/compare_lanes.py --lanes <the eleven> --registry-pin 8d07b2a5a78638b686919d2c9390b5a7e4dfce99 --out tmp/verification/2026-11-26-env-morello-260-declaration-bump-gate`
  with all eleven `--stamp` pins from the table. Assert: exit **0**; the
  out-of-expect census across lanes is **0**; no absent lane; and the
  provenance is auditable in `comparison.json`'s `registry` block —
  `source == "--registry-pin"`, `pin == env_pin == 8d07b2a…`, `mode ==
  "registry-only-delta"`, exactly **one** accepted delta with
  `stamp_pin == 0eb79b6…`, `registry_pin == 8d07b2a…`, `lanes` == the eleven,
  `paths` all registry-only (`configure.json` or `plans/…`); `comparison.md`
  carries the accepted-deltas section and names the stamp pin. (The
  cross-lane divergence table is non-empty by design — 246 informational diff
  rows; it feeds nothing, do not stop on it.)
- **A2 — the declaration delta (Part B, era → new registry):** diff each
  record's `expect-results` between `cl.read_registry("0eb79b6…")` and
  `cl.read_registry("8d07b2a…")`: exactly **one** added entry —
  `cfi-return-without-call` code `"260"` — zero removed, zero reworded; the
  added entry's text names both stamps and the hold
  (`20261024T134855Z`, `20261124T174337Z`, `intent check` literals present).
- **A3 — per-lane graded counts** (from **both** the sanctioned run and the
  Part B re-grade; the 2026-11-24 grading with the single morello move
  applied — planner-measured baseline
  `tmp/verification/2026-11-26-env-morello-260-declaration-bump-baseline/comparison.json`,
  registry pin `0eb79b6`, gate exit 1 with the single held finding):

  | Lane | Expected verdicts (post) |
  |------|--------------------------|
  | x86_64 | clean=220, declared=26 |
  | aarch64 | clean=227, declared=19 |
  | aarch64-pa | clean=217, declared=29 |
  | aarch64-bti | clean=227, declared=19 |
  | aarch64-mte | class-masked=14, clean=3, declared=229 |
  | riscv64 | clean=225, declared=21 |
  | riscv64-cfi | clean=212, declared=34 |
  | riscv64-nemu | clean=225, declared=21 |
  | riscv64-nemu-cfi | clean=212, declared=34 |
  | cheri_riscv64 | clean=83, declared=162, not-run-skipped=1 |
  | aarch64-morello | clean=72, declared=173, not-run-skipped=1 |

  Every lane exact (each lane sums to the full 246-record set); any other
  move is stop-and-diagnose.
- **A4 — exactly one verdict flip tree-wide:** per-(lane, record) verdicts
  re-graded at the era registry vs the new registry (same stamps, imported
  `cl.lane_rows`): the only change is
  `(aarch64-morello, cfi-return-without-call)`: out-of-expect → declared;
  every other (lane, record, verdict) identical.
- **A5 — the registry-only premise:** `git -C benchmark diff --name-only
  0eb79b6… 8d07b2a…` names `configure.json` and `plans/…` paths only.
- **A6 — the catalog contract:** `python3 benchmark/script/check_catalog.py`
  exit 0 (runs from any CWD against the submodule's clean working tree; the
  bench-side G3 already proved it — re-run cheap).
- **Part C — the evidence mode stays a narrow door** (each control must exit
  **2** and write no `comparison.json`):
  - **A7:** the Part A invocation **without** `--registry-pin` — the
    mixed-pin refusal (env.sh at `8d07b2a`, stamps at `0eb79b6`), "mixed pin"
    in stderr.
  - **A8:** `--registry-pin 83bb545d194d935f655729a4ca5857c07ff8b1c5` — its
    delta to the stamp pin touches the Makefile/scheduler (corpus-key
    inputs) and must stay refused.
  - **A9:** `--registry-pin deadbeefdeadbeefdeadbeefdeadbeefdeadbeef` —
    unresolvable in the object store.

**Calibration note (analysis, not a tester action):** pre-bump, this wrapper
would fail exactly A0, A1 (the `env_pin` provenance half) and A7 (the
mixed-pin control instead succeeds same-pin) — the classification itself
already reads the new registry from the object store, so those three are the
teeth that measure "env.sh moved". Post-bump all ten checks pass.

**Verification scripts to create:**
- `./tmp/verification/2026-11-26-env-morello-260-declaration-bump-gate.py` —
  the Step 2 gate wrapper (tester-authored; reuse the 2026-11-23 wrapper's
  helpers, per above).

**Verification scripts provided (planner-authored, coder runs):**
- `./tmp/verification/2026-11-26-env-morello-260-declaration-bump-step1.py` —
  the Step 1 gate; exists already, RED-proven 2026-11-26 (baseline above).

**Tests to create:** none — this cycle's tests are the gate and its evidence;
no test-suite files change.

**Tests to investigate for retirement:** none identified — no test files are
tied to the behaviours this cycle changes. (The 2026-11-23 gate wrapper
overlaps the new one by design — per-cycle wrappers are the house pattern; it
stays.) The tester may identify additional candidates during the test work;
verify each against the code being changed before retiring, and document the
disposition in the session report.

## Summary

The workspace's last held row closes. The bench declaration `8d07b2a` declares
aarch64-morello's `cfi-return-without-call`=260 — the observation the
2026-10-25 intent check held for exactly one guest-side measurement, delivered
by the 2026-11-25 eleven-lane re-stamp (stamp `20261124T174337Z`, reproduced
from the Oct-24 stamp), adopted bench-side from the env repo's pending-defer
envelope, now declared as a platform-scoped diagnostic (260 = 256+SIGILL, the
Morello port's own rendering of the pushed-out-frame return family; the
sibling ports deliver the declared 16/266 bus-error renderings). This cycle
pins the declaration and re-grades the eleven existing stamps: the delta is
registry-only (corpus keys hash the macro map alone), so the stamps recorded
at `0eb79b6` stay valid and the registry-only-delta evidence mode
(`--registry-pin 8d07b2a`) admits them — no lane re-runs. The declaration
moves exactly one row's verdict on exactly one lane: the held row joins the
declared column (morello declared 172 → 173, clean 72 and the one tracked
skip unchanged, out-of-expect 1 → 0) and the eleven-lane gate's single
finding dissolves. At close: eleven lanes, one registry, zero findings, both
repos' deferral ledgers empty, and the envelope file retired by user hand-off.

Alternatives considered: a full lane re-stamp at the new pin — pointless (the
corpus keys cannot move across a registry-only delta; the 2026-11-23
evidence-mode precedent re-graded nine stamps the same way); grading only the
morello lane — loses the tree-wide single-flip proof (A4) that the
declaration moved nothing else. Out of scope: any bench-repo change (its
cycle already closed), any `compare_lanes.py` change, lane runs/deploys, the
workspace-level `../CLAUDE.md` (researcher-session hand-off, flagged at Final
Results).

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
| A3's exact-count table is the cycle's teeth | a wrong EXPECTED literal fails a healthy re-grade | the table is planner-measured from the baseline gate run at the pre-change pin (artifact on disk), not transcribed from prose |
| the evidence mode widens | stamps at foreign pins sneak through | Part C's three negative controls prove the narrow door live, every round |
| mid-cycle pin lag (submodule at `8d07b2a`, env.sh at `0eb79b6` until Step 1) | a concurrent lane deploy's preflight would refuse | inert for this cycle (no lane runs); Step 1 closes the gap; do not run lanes mid-cycle |
| the wrapper's Part B depends on `cl.lane_rows` behaviour | a tool change would shift verdict maps | no `compare_lanes.py` change in this cycle; the imported helpers are the same code the sanctioned run exercises |

**Partial completion and rollback.** `env.sh`'s rollback is a git revert of
the single pin commit — but the house pattern is fix-forward. Published
stamps are immutable evidence and are never quarantined or deleted. A
stop-and-diagnose (any wrapper FAIL) leaves the tree untouched except the
gate's own artifacts; nothing is committed until the single consolidated
commit at close.

## Proposed Changes

Each step includes verification checks tagged with confidence (see Prime
Directive 4). `(auto)` = mechanical, coder self-verifies. `(scripted)` =
deterministic multi-step, coder runs provided script. Tester steps carry
`→ tester verify:` lines; planner steps carry `→ Evidence:` lines.

1. **Step 1:** env.sh bench-pin bump to `8d07b2a` + stanza demotion (`./env.sh`; coder)
   → coder verify (scripted): `./tmp/verification/2026-11-26-env-morello-260-declaration-bump-step1.py` (RED baseline above)
2. **Step 2:** Evidence-mode re-grade of the eleven stamps — gate wrapper Parts A/B/C: A0–A9 as specified in Guidance for Tester (tester)
   → tester verify: the wrapper exits 0 with all ten checks PASS; `comparison.json`/`comparison.md` under `tmp/verification/2026-11-26-env-morello-260-declaration-bump-gate/`, the census under `…-gate-result.json`
3. **Step 3:** Documentation sync and close-out (planner)
   → Evidence: the grep sweeps of Step 3 return no stale pin/held-row strings on the synced surfaces; `doc/lanes.html` last-modified bumped; the close-out retire script handed off (envelope + plan artifacts)

## Guidance for Planner

**Files to modify:**
- `./README.md`
- `./doc/lanes.html`

**When:** after the coder and tester finish (Step 3), against the final state.

**What to sync** (verified surfaces 2026-11-26; the keep-in-sync contract is
this repo's CLAUDE.md "Update and Commit": pins changed → README Pins table +
Known-caveats pin/stamp claims + the pin rationale in `doc/lanes.html`):
- **README Pins table, bench row (~line 354):** prepend the `8d07b2a` entry —
  subject ("Declare the held morello cfi-return-without-call outcome (260)"),
  the one expect-results entry (260 = 256+SIGILL, Morello's own rendering,
  platform-scoped diagnostic, site-neutral text naming both stamps and the
  2026-10-25 intent-check hold), the registry-only delta (corpus keys hash
  the macro map alone; catalog unchanged), the closes-the-envelope fact, and
  this cycle's evidence-mode re-grade as behavioural evidence; demote the
  `0eb79b6` text with the "Beneath it, …" convention.
- **README Known caveats, CHERI block (~lines 456–475):** the held-row
  sentence — "the fresh stamps record one — `cfi-return-without-call` = 260
  on `aarch64-morello`, reproduced … filed bench-side for the declare-or-fix
  decision" — becomes the declared state (declared at `8d07b2a` as a
  platform-scoped diagnostic; no longer a handoff row). The surrounding
  skip/`acc-get-frame-size` text stays.
- **README uniform-pin bullet (~lines 563–578):** "the current pin
  (`0eb79b6`)" and "graded green except its single pre-declared finding (the
  morello-260 row, filed bench-side — see the CHERI caveat above)" — update
  honestly: the stamps remain at their recorded `0eb79b6` pin; the 2026-11-26
  re-grade at the new pin (`8d07b2a`) ran in the registry-only-delta evidence
  mode (accepted delta audited in the gate's evidence) and graded green with
  zero findings — the single finding dissolved into the declared set. Respect
  the standing rule: no exact counts in docs — describe the behaviour, cite
  the measure-on-demand command (the gate invocation), date-stamp the
  snapshot.
- **doc/lanes.html, aarch64-morello section (~lines 421–441):** "The held
  `cfi-return-without-call` = 260 observation — … filed bench-side for the
  declare-or-fix decision" → the declared state; the "Grading (2026-11-25)"
  paragraph gains the 2026-11-26 evidence-mode re-grade fact. Bump the
  page's `last-modified` meta (currently `2026-11-25`) to `2026-11-26`.
  `doc/architecture.html` and `doc/content.html` name no bench pin — no edit;
  their stamps stay.
- **Repo `CLAUDE.md`:** the 2026-11-26 sweep found zero stale pin/held-row
  strings — no edit needed (record the sweep).
- **Workspace `../CLAUDE.md`:** its Research-state "Next" list still names
  "the morello-260 bench declaration cycle" as open — stale after this cycle.
  Tracked close-out hand-off of the researcher session (outside this repo;
  the researcher session revises it with the user); this plan's Final Results
  presents the stale spot explicitly so the hand-off is on the record.

**Close-out (the envelope):**
`./tmp/reports/pending-defer-declare-aarch64-morello-cfi-return.json` retires
by user hand-off — the guarded retire script per the File Deletion rule
(`root/CLAUDE.md`) and update-and-commit Step 10 sub-step 8, authored at
close; its identity check pairs the basename with the parsed `issue_id`, and
its closing condition is this cycle's gate evidence (exit 0, zero findings,
single flip) plus the bench-side landing (`8d07b2a` in the submodule
history). The planner never deletes the file itself.

**Bench follow-through:** none owed — the bench cycle already closed
(`Resolved: declare-aarch64-morello-cfi-return` in the `8d07b2a` commit;
delivered by adoption from the envelope). Both repos' deferral ledgers empty
at close.

## Commit Log

- 0836c0d — 2026-11-26 — Pin the bench at the morello-260 declaration and re-grade the eleven stamps

## History

| Date | Event | Conclusion | Dismissed |
|------|-------|------------|-----------|
| 2026-11-26 | Drafted v1 | Researcher session, from the verified bench landing (`8d07b2a`) and the envelope's closing condition | — |
| 2026-11-26 | Planner verification pass; approach confirmed | Draft verified against the tree (bench landing + registry-only delta, all eleven stamps at `0eb79b6` run-status ok, evidence-mode admission, sweep naming rule, keep-in-sync surfaces); user confirmed. Corrections folded: A2 counts 168→**172** (planner-measured baseline, artifact on disk), A3 restructured to provenance + single-flip + Part C negative controls (the drafted "divergence set stays empty" is not a gate concept — the divergence table is informational, 246 rows by design), gate script renamed to carry the plan-id prefix (the sweep's `<plan-id>-*.py` shape), doc sync widened (README CHERI + uniform-pin caveats, `doc/lanes.html` + its last-modified stamp), pending-defer envelope kept out of the Issue Log per doctrine. Mega-audit not triggered (3 steps, 3 source files; threshold ≥5/≥5). Step 1 gate RED-proven (exit 1, 5/9) and probe-verified | — |
| 2026-11-26 | Implementation round (coder) | exit 0 at 09:27; Step 1 edit applied byte-exact (env.sh 20 ins / 2 del, pin at line 116 = `8d07b2a…`, demotion lead in place; `sh -n`/`bash -n` clean, submodule HEAD at the pin, worktree clean); RED baseline reproduced exactly (5/9). The round stopped on one gate defect — [step1-gate-stanza-literal-unmatch](./tmp/reports/2026-11-26-env-morello-260-declaration-bump-step1-gate-stanza-literal-unmatch.json): the `stanza-subject` literal `"platform-scoped diagnostic"` does not survive the plan's own line wrapping, and the initial satisfiability probe's synthetic text had different wrapping, so it missed this. Report: [coder](./tmp/reports/2026-11-26-env-morello-260-declaration-bump-coder-2026-11-26.json) (build_result pass; the blocked step status is the gate's single FAIL, not the edit) | — |
| 2026-11-26 | Spec revision (/update-plan) | Issue `step1-gate-stanza-literal-unmatch` classified **Plan Error** (gate literal vs the plan's mandated text; coder blameless, edit verified byte-exact) and fixed planner-side: the gate's `stanza-subject` now matches over a comment-prefix-stripped, whitespace-collapsed form of the stanza slice (`normalize_stanza`) — wrapping-immune, teeth intact. Recalibration, script unedited across the measurements: RED vs `git show HEAD:env.sh` = the same four FAILs; GREEN vs the live tree = exit 0, 9/9; satisfiability vs the plan's VERBATIM fenced block = ALL-PASS; the three teeth variants unchanged. Plan edits: Issue Log row (Open → Fix Planned; resolves on the tester's pre-check), the Step 1 evidence line rewritten (verbatim-block probe + the applied-edit note), tester pre-check directive added. No Proposed Changes steps or Files-to-modify entries changed; counters unchanged (audit trigger not met). Tester round next, same iteration | — |
| 2026-11-26 | Implementation round (tester) | exit 0 at 09:36; SUCCESS, 19/19 checks, zero blocking failures, zero skipped-test failures. Pre-check: the fixed Step 1 gate 9/9 (exit 0) — resolves issue `step1-gate-stanza-literal-unmatch`. Step 2 wrapper 10/10 (exit 0): the sanctioned evidence-mode gate exited 0 with zero out-of-expect and one accepted delta (`0eb79b6`→`8d07b2a`, eleven lanes, three registry-only paths); the declaration delta is exactly one added entry (`cfi-return-without-call`=260, text literals all present); all eleven lanes match the post-declaration table from both the sanctioned run and the independent re-grade; exactly one verdict flip tree-wide ((aarch64-morello, `cfi-return-without-call`) ooe→declared, code 260), and the era-registry teeth re-grade reproduces the on-disk 2026-11-24 baseline identically on all eleven lanes — the flip measurably belongs to the declaration; the three narrow-door controls each refused (exit 2, nothing written); `check_catalog.py` exit 0 (246/246 records, 103/103 programs). The tester disclosed and fixed a first-run defect in its own wrapper (A4's expected-flip dict carried an extra unsatisfiable field; comparison narrowed to the plan-named fields) before the reported run — no plan claim affected. Report: [tester](./tmp/reports/2026-11-26-env-morello-260-declaration-bump-tester-2026-11-26.json) | — |
| 2026-11-26 | Spec revision (/update-plan) | Post-tester revision, unattended write-through: issue `step1-gate-stanza-literal-unmatch` → **Resolved** (2026-11-26, tester — the pre-check's GREEN 9/9 confirms the gate fix); `## Immediate Actions` regenerated with planner-only directives (Step 3 doc sync + close-out); no new issues (the tester filed none); counters: issues_resolved_since_audit 1 (audit trigger not met). Finalize path — Step 3 doc sync, then Phase 6 | — |
| 2026-11-26 | Step 3 (planner) — documentation sync | README Pins bench row (8d07b2a entry prepended, 0eb79b6 demoted), CHERI caveat held-row sentence → declared state, uniform-pin bullet → the evidence-mode re-grade, four relative "current pin" phrases dated to their true pins (0eb79b6 ×3, 04f880b ×1); doc/lanes.html morello section → declared + last-modified meta 2026-11-26; repo CLAUDE.md swept: zero stale strings, no edit. Evidence: the grep sweeps (current-pin / filed-bench-side / 0eb79b6 hits) all verified present-tense-true or explicitly historical | — |
| 2026-11-26 | Review (Phase 6) | Verdict: Issues found — non-blocking; **0 Critical / 3 Warning / 3 Suggestion — ready to commit**. Independent re-measurement: step1 gate 9/9 exit 0; wrapper 10/10 exit 0 (one accepted delta 0eb79b6→8d07b2a, three registry-only paths, zero out-of-expect, eleven lanes exact, single flip ooe→declared); the 260 registry entry verified; env.sh byte-exact vs the plan (20 ins / 2 del); sh -n/bash -n clean; submodule at the pin, clean. All three Warnings fixed inline (README:637 mis-dating — the four runs are the `eb19132`-pin 2026-11-20 stamps, reviewer-verified; the "current-pin stamp" claim at README:586; the lanes.html footer stamp bumped with its meta) plus the undated-heading Suggestion and the double-"held" hunch wording. Report: [review](./tmp/reports/2026-11-26-env-morello-260-declaration-bump-review-2026-11-26.json) | [S2 wrapper-refusal-part-b](./tmp/reports/2026-11-26-env-morello-260-declaration-bump-review-2026-11-26.json) (uncaught `compare_lanes.Refusal` in the tester's Part B — the wrapper already ran green; per-cycle wrapper retired at close, tester-owned file, round closed), [S3 teeth-line-informational](./tmp/reports/2026-11-26-env-morello-260-declaration-bump-review-2026-11-26.json) (the era-vs-baseline teeth comparison prints evidence and cannot fail the wrapper — by design; A4's flip assertion is the gating check) |
| 2026-11-26 | Commit + retire hand-off | Commit `0836c0d` landed (4 files, 58+/24−, local; consolidation NOOP; gates: filename 0, doc-structure PASS, lint SKIP, hooks green). The first retire hand-off (retire-1) FAILED SAFE at its root check: the generator's path arithmetic resolved three levels up (`tmp/verification/../../..` = the workspace root) instead of two — the authoring-root comparison refused before touching anything, exactly as designed. Successor ordinals **retire-4/5/6** authored with the corrected two-level resolution (`SCRIPT_DIR/../..`), same pins/baselines/checks; battery re-run PASS (verbs/CR/structure/set-equality/identity lines/closing-condition; `bash -n` stays deny-blocked in this lane — disclosed). The failed retire-1/2/3 retire via their successors' argv predecessor sweep | — |
| 2026-11-26 | Retire hand-off arg form | retire-4's second safe refusal: the successor validates argv[1] as the **bare basename** (it joins `$REPO_ROOT/tmp/verification/$1` itself), while the hand-off sentence passed the full `tmp/verification/…` relative path, which fails the `case` shape pattern. No defect in the guards; re-handed off with bare basenames. Lesson recorded: a successor hand-off must either pass the basename or the script must strip an optional `tmp/verification/` prefix before the shape check | — |

## Plan Metadata

```json
{
  "plan_id": "2026-11-26-env-morello-260-declaration-bump",
  "created": "2026-11-26",
  "status": "completed",
  "steps": [
    "Step 1: env.sh bench-pin bump to 8d07b2a + stanza demotion",
    "Step 2: Evidence-mode re-grade of the eleven stamps — gate wrapper Parts A/B/C: A0–A9 as specified in Guidance for Tester",
    "Step 3: Documentation sync and close-out"
  ],
  "coder_files": ["./env.sh"],
  "tester_files": ["./tmp/verification/2026-11-26-env-morello-260-declaration-bump-gate.py"],
  "doc_files": ["./README.md", "./doc/lanes.html"],
  "verification_scripts": [
    "./tmp/verification/2026-11-26-env-morello-260-declaration-bump-step1.py",
    "./tmp/verification/2026-11-26-env-morello-260-declaration-bump-gate.py"
  ],
  "retire_inventory": [
    "./tmp/verification/2026-11-26-env-morello-260-declaration-bump-step1.py",
    "./tmp/verification/2026-11-26-env-morello-260-declaration-bump-gate.py",
    "./tmp/verification/2026-11-26-env-morello-260-declaration-bump-gate-result.json",
    "./tmp/verification/2026-11-26-env-morello-260-declaration-bump-gate/comparison.json",
    "./tmp/verification/2026-11-26-env-morello-260-declaration-bump-gate/comparison.md",
    "./tmp/verification/2026-11-26-env-morello-260-declaration-bump-baseline/comparison.json",
    "./tmp/verification/2026-11-26-env-morello-260-declaration-bump-baseline/comparison.md",
    "./tmp/reports/2026-11-26-env-morello-260-declaration-bump-coder-2026-11-26.json",
    "./tmp/reports/2026-11-26-env-morello-260-declaration-bump-tester-2026-11-26.json",
    "./tmp/reports/2026-11-26-env-morello-260-declaration-bump-review-2026-11-26.json"
  ],
  "repo_mode": "Private",
  "document_overrides": [],
  "pin_change": {"BENCH_COMMIT": "0eb79b6aaf4ed5b77c5c20ad858ff343f1ae003e -> 8d07b2a5a78638b686919d2c9390b5a7e4dfce99"},
  "lane_runs": 0,
  "closing_condition": "gate exit 0, zero findings, single flip; envelope file retired by user hand-off",
  "free_mode_assessment": "Operable — in-tree edit, local evidence-mode gate, python3; no network, no MCP, no boots"
}
```

## Audit Accumulation

*Counters reset when mega-audit runs. Used by Phase 5 entry trigger.*

| Counter | Value | Last Updated |
|---------|-------|--------------|
| issues_resolved_since_audit | 1 | 2026-11-26 |
| steps_changed_since_audit | 0 | 2026-11-26 |
| files_changed_since_audit | 0 | 2026-11-26 |

## Documentation

Keep-in-sync surfaces owned by this plan: README.md (Pins bench row, CHERI
caveat block, uniform-pin bullet), doc/lanes.html (morello section +
last-modified stamp) — Step 3. The sync contract lives in this repo's
CLAUDE.md "Update and Commit" section. Repo CLAUDE.md: swept 2026-11-26, zero
stale strings, no edit.

## Final Results

**Status: COMPLETED (2026-11-26).**

**What was built.** The bench pin moved to the declaration commit `8d07b2a`
(env.sh pin line + stanza paragraph; the `0eb79b6` paragraph demoted per the
chain convention; the submodule gitlink move rides the close-out commit). The
eleven stamps recorded at `0eb79b6` were re-graded against the declared
registry in the registry-only-delta evidence mode — no lane runs, no deploys,
nothing built. Documentation synced; the workspace's last held row is closed.

**Step outcomes.**
- Step 1 (coder): the edit landed byte-exact on the first attempt (20 ins /
  2 del; pin at line 134 = `8d07b2a…`; demotion lead in place; `sh -n` /
  `bash -n` clean; submodule at the pin, clean). The round stopped on one
  gate defect — [step1-gate-stanza-literal-unmatch](./tmp/reports/2026-11-26-env-morello-260-declaration-bump-step1-gate-stanza-literal-unmatch.json),
  a plan defect (the gate's literal could not survive the plan's own line
  wrapping), fixed planner-side by comment/whitespace-normalized literal
  matching and recalibrated (RED vs `git show HEAD:env.sh`, GREEN 9/9 live,
  verbatim-block satisfiability, three teeth variants). Report:
  [coder](./tmp/reports/2026-11-26-env-morello-260-declaration-bump-coder-2026-11-26.json),
  build_result pass. Resolved: the tester's pre-check re-ran the fixed gate,
  9/9 (exit 0).
- Step 2 (tester): SUCCESS, 19/19 checks
  ([tester](./tmp/reports/2026-11-26-env-morello-260-declaration-bump-tester-2026-11-26.json)).
  Wrapper 10/10 (exit 0): the sanctioned evidence-mode gate exited **0 with
  zero findings** (one accepted delta `0eb79b6`→`8d07b2a`, eleven lanes,
  three registry-only paths — `configure.json` +
  `plans/2026-11-24-bench-declare-morello-cfi-return.md` + `plans/content.json`);
  the declaration delta is exactly one added entry
  (`cfi-return-without-call` = 260, text naming both stamps and the
  intent-check hold); all eleven lanes match the post-declaration table from
  both the sanctioned run and the independent re-grade; exactly **one**
  verdict flip tree-wide — (aarch64-morello, `cfi-return-without-call`)
  out-of-expect → declared — and the era-registry teeth re-grade reproduced
  the on-disk 2026-11-24 baseline identically on all eleven lanes (the flip
  measurably belongs to the declaration); the three narrow-door controls
  each refused (exit 2, nothing written); `check_catalog.py` exit 0
  (246/246 records, 103/103 programs). Artifacts:
  `tmp/verification/2026-11-26-env-morello-260-declaration-bump-gate/` +
  `…-gate-result.json`; the pre-bump baseline at
  `tmp/verification/2026-11-26-env-morello-260-declaration-bump-baseline/`.
- Step 3 (planner): documentation synced — README Pins bench row (the
  `8d07b2a` entry, `0eb79b6` demoted), the CHERI caveat held-row sentence →
  declared state, the uniform-pin bullet → the evidence-mode re-grade, four
  relative "current pin" phrases dated to their true pins; doc/lanes.html
  morello section → declared (meta **and** footer stamps at 2026-11-26);
  repo CLAUDE.md sweep: zero stale strings, no edit.

**Review.** [review](./tmp/reports/2026-11-26-env-morello-260-declaration-bump-review-2026-11-26.json):
**0 Critical / 3 Warning / 3 Suggestion — ready to commit.** The reviewer
independently re-measured both gates, the provenance, the single flip, the
registry entry and the env.sh diff. All three Warnings (two were residue of
this cycle's own Step 3 re-dating) plus the undated-heading Suggestion and
the double-"held" hunch were fixed inline in the same session; the two
remaining Suggestions are dismissed tester-script observations (History
Dismissed cell). Reviewer hunches: the demoted `0eb79b6` pins-row narrative
keeps its pin-era "filed bench-side for the declare-or-fix decision" text —
correct by the chain convention (each pin entry records the state at that
pin); the three-way hand-synced pin prose (commit message / env.sh stanza /
README row) is the repo's standing convention, noted as a maintenance
surface; the no-mechanical-doc-check observation aligns with the repo's
documented no-permanent-test-suite stance.

**Test evidence.** Coder: `build_result: pass` (no compile step; the syntax
and gate checks are the build-equivalent). Tester: `overall_result: SUCCESS`,
19/19 checks, zero blocking failures, zero skipped-test failures. All three
session/issue/review reports pass the report validity gate (3/3 + issue).

**Deferred issues (enumerated for visibility).** None local — the env
repo's deferral ledger is empty. The one arc item,
`./tmp/reports/pending-defer-declare-aarch64-morello-cfi-return.json`, is a
pending cross-repo delivery **already adopted bench-side** (`8d07b2a`:
"Resolved: declare-aarch64-morello-cfi-return"); its env-side file retires
by user hand-off at this cycle's close (Guidance for Planner). The
workspace-level `../CLAUDE.md` "Next: the morello-260 bench declaration
cycle" item is stale after this cycle — the researcher session's tracked
hand-off, outside this repo.

**Known caveats (from the review's dismissed suggestions).** The tester
wrapper's Part B calls the imported `compare_lanes` helpers without a
`Refusal` guard (a broken premise would lose the wrapper census; the
sanctioned gate's own refusal behavior is unaffected), and the
era-vs-baseline teeth comparison is informational — A4's flip assertion is
the gating check. Both live in the per-cycle wrapper retired at close.

**Residue record (`retire_inventory`)** — the terminal sweep takes exactly
the Plan Metadata list, executed by your retire hand-off at close; it
comprises the step1 gate, the tester wrapper and census, the gate and
baseline artifacts, and the coder/tester/review reports. The resolved
issue's report rides `/update-and-commit` Step 9.6, not this sweep.

**Operational note.** Both rounds exited 0 on the first attempt (no retries
consumed); the coder round stopped once on the planner-side gate defect and
the tester round self-corrected one first-run wrapper defect before its
reported run.

**Closing state.** Eleven lanes, one registry (`8d07b2a`), zero findings;
both repos' deferral ledgers empty; the morello-260 arc closed end-to-end
(held 2026-10-25 → measured 2026-11-25 → declared and pinned 2026-11-26).

## Cross-References to Prior Plans

| Prior Plan | Deferred Issue | Resolution |
|------------|---------------|------------|
| 2026-10-24-uniform-pin-comparison-snapshot | `260` (Morello) is held for one guest-side observation | The arc is closed end-to-end: measured 2026-11-25 (CHERI cycle, stamp `20261124T174337Z`, reproduced across pins), declared bench-side `8d07b2a` (platform-scoped diagnostic), and pinned + re-graded env-side by this cycle (evidence-mode re-grade, zero findings, exactly one verdict flip) |
| 2026-11-24-env-cheri-lane-restamp | the close-out re-grade after the bench amendment lands runs `compare_lanes.py --registry-pin <amended-commit>` | Executed by this cycle at the landed amendment `8d07b2a`: the evidence-mode re-grade over the eleven stamps (gate exit 0, zero findings; accepted delta audited in `comparison.json`); the envelope's env-side file retires by user hand-off at this cycle's close |
