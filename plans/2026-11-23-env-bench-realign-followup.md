# Plan: Env follow-up to the bench registry realignment — bump BENCH_COMMIT to the realignment HEAD, re-grade the existing stamps, sync the docs, close the registry-gaps deferral

**Plan ID:** 2026-11-23-env-bench-realign-followup
**Created:** 2026-11-23

## Issue Log

| Issue | Status | Found | Resolved | Resolved By |
|-------|--------|-------|----------|-------------|
| [riscv64-cfi-class-registry-gaps](./tmp/reports/defer-issue-riscv64-cfi-class-registry-gaps.json) *(bench-repo deferral, cross-repo)* | Open | 2026-11-19 | — | This cycle is its closing act: the bench realignment `73747ad` retired the defect-era declarations (independently verified 2026-11-23: 34 retires + 2 rewords, blame 36/36, undelivered-proven, era sweep clean); this cycle bumps the pin, re-grades the existing stamps at the realigned registry, and the deferral file then retires by user hand-off (post-landing act below). No env-round step deletes it. |
| [gate-mixed-pin-refusal](./tmp/reports/2026-11-23-env-bench-realign-followup-gate-mixed-pin-refusal.json) | Resolved | 2026-11-23 (tester) | 2026-11-23 | Rev 3 adopts the issue's preferred fix: compare_lanes gains a documented registry-only-delta evidence mode (`--registry-pin` + the configure.json/plan-archive-only comparability rule, accepted delta printed in comparison.json, hard refusal kept for any corpus-key-input delta); coder round 3 implemented it, tester round 2 confirmed A1 green and teeth-tested the narrow door (A6 flag-absent refusal kept, A7 corpus-key delta refused, A8 absent sha refused) |

## Guidance for Coder

- One line. Bench HEAD is `04f880b` ("Flip cfi-require-names-absent-from-registry to
  Resolved" — bookkeeping only; its tree's `configure.json` is byte-identical to the
  realignment commit `73747ad`). Pin HEAD, the natural practice.
- After the edit, `git -C benchmark rev-parse HEAD` must equal the new `BENCH_COMMIT`
  value and `git -C benchmark status --short` must be empty (bench tree is clean at
  `04f880b` — verified 2026-11-23).
- Nothing else changes in this step: no deploy, no lane run, no build.
- **Rev 2 addition (operating session, from coder round 1's doc flag) — the pin's
  own provenance comment.** env.sh's `# ---- bench pin` comment block is the pins
  convention's de-facto fourth surface: every prior bump leads the block with the
  new pin's stanza ("eb19132 is …", then "Beneath it, 9645e57 …"). After the value
  edit (landed, round 1), prepend a `04f880b` stanza and demote the current `eb19132`
  lead-in to "Beneath it, eb19132 is the adjudication amendment over the correctness
  batch beneath, …". Stanza facts (the coder verifies subjects with
  `git -C benchmark show -s`): `04f880b` pins the registry realignment — `73747ad`
  "Retire the defect-era qemu CFI declarations from the registry", the reversal of
  the declaration layer of `92f7deb` (the 25 armed-qemu declarations),
  `216da4ee` (the 262 allocator-abort pair) and `eb19132` (the open-ended residue
  restatement), plus the four `1aa6928`-era sweep-row 30 predictions; 34 entries
  retired across 31 records; registry-only (corpus keys unchanged, declared-30
  delivery 12/19 → 12/12); `04f880b` itself is bookkeeping over `73747ad` (its
  `configure.json` byte-identical — the archived realignment plan's Resolved-row
  flip). Keep POSIX-sh comment shape; `bash -n env.sh` stays clean.

1. **Step 1:** Bump the bench pin to the realignment HEAD.
   **Files to modify:**
   - `./env.sh`
2. **Step 2 (coder — rev 3, from issue `gate-mixed-pin-refusal`): the registry-only-delta
   evidence mode in `scripts/common/compare_lanes.py`.** Today the tool refuses any
   stamp whose recorded bench pin differs from `env.sh`'s `BENCH_COMMIT` (`load_stamp`
   mixed-pin guard, present since `ef6d7dc`), so a pin-bump-without-re-stamp cycle has
   no sanctioned gate at all. Add, per the issue's contract:
   - `--registry-pin <sha>` — the commit whose `configure.json` the classification
     reads; default stays `env.sh`'s `BENCH_COMMIT` (today's behavior byte-for-byte
     when the flag is absent).
   - A comparability rule that accepts a stamp whose recorded bench-head differs from
     the registry pin **only** when `git -C benchmark diff --name-only <stamp_pin>
     <registry_pin>` names `configure.json` and plan/archive paths exclusively — the
     registry-only-delta shape this cycle embodies; any delta touching a corpus-key
     input keeps today's hard refusal, unchanged.
   - The accepted delta printed into `comparison.json` (the relaxation auditable,
     never silent), and the same-pin fast path staying refusal-free.
   - `--registry-pin` refusing a sha outside the submodule's object store, like the
     existing pin guard.
   **Files to modify:**
   - `./scripts/common/compare_lanes.py`

## Guidance for Tester

- **No lane runs and no deploys — the cycle's evidence is a re-grade of the EXISTING
  stamps.** Registry-only delta upstream (corpus keys are FNV-1a over the macro map;
  `expect-results` edits cannot move a key), so every stamp recorded at the healed
  qemu stays valid. Any booting or staging in this cycle is out of scope.
- Mirror the 2026-11-22 cycle's invocation shape: `scripts/common/compare_lanes.py`,
  nine executable lanes, explicit `--stamp LANE=DIR` for all nine pinning the current
  stamps exactly (riscv64 `20261122T061335Z`, riscv64-cfi `20261122T062523Z`, the
  seven `20261120T*` stamps) — pinning makes the evidence immune to any stray stamp
  landing mid-cycle. Pass `--out ./tmp/verification/2026-11-23-env-bench-realign-gate`.
  **Rev 3:** the invocation additionally passes `--registry-pin
  04f880b998565138c5697ca769811113914d603b` — the stamps record `eb19132`, the
  registry pin is `04f880b`, and Step 2's evidence mode admits the pair only because
  the bench delta names `configure.json` and plan archives exclusively; the accepted
  delta must appear in the gate's `comparison.json` (never silent).
- compare_lanes reads the classification registry from `--registry-pin` (default:
  the `env.sh` pin), so this step runs strictly AFTER Steps 1–2.
- Assertions (all must hold for gate exit 0):
  - **A1** — gate exit 0; ooe 0 on all nine lanes; the evidence-mode provenance
    (stamp pins `eb19132`, registry pin `04f880b`, the registry-only delta) recorded
    in `comparison.json` (the CHERI lanes are excluded from the lane set; their
    adjudicated stale-pin OOE row never enters this gate). Round 1 measured this
    assertion's premise against the pre-rev-3 tool: exit 2 mixed-pin refusal, no
    comparison.json — the filed issue, resolved by rev 3.
  - **A2** — declaration delta: stale declarations 0 (was 38), undeclared codes 0
    (unchanged), declared-30 delivery 12/12 (was 12/19 at the defect-era registry).
  - **A3** — per-lane clean/declared IDENTICAL to the bench cycle's graded counts
    (2026-11-22 bench gate, `benchmark/tmp/verification/…-pre.json`): x86_64 220/26,
    aarch64 227/19, aarch64-pa 217/29, aarch64-bti 227/19, aarch64-mte 3/229
    (class-masked 14), riscv64 225/21, riscv64-nemu 225/21, riscv64-cfi 212/34,
    riscv64-nemu-cfi 212/34. Any move is a stop-and-diagnose (it would mean the
    registry edit re-classified a delivered code — the bench gate proved it cannot).
  - **A4** — the divergence set (riscv64-cfi vs riscv64-nemu-cfi) stays empty: 0
    diverging records (was 38 at the era pins).
  - **A5** (round 1 already measured green) — the bench delta `eb19132`→`04f880b`
    names `configure.json` and plan-archive paths only, so no corpus-key input moved;
    this is the fact that makes the evidence mode's acceptance sound.
- Preserve the bench-side evidence path in the report: this cycle's json is the
  env-repo twin of `benchmark/tmp/verification/2026-11-22-bench-cfi-registry-realignment-{pre,post}.json`.
2b. **Step 2 (tester — rev 3):** re-run the gate script at the evidence mode (round 1
   ran the supplementary imported-classify re-grade green: A0/A2–A5 hold in
   `tmp/verification/2026-11-23-env-bench-realign-gate-result.json`; round 2's job is
   the SANCTIONED gate over the same nine stamps, turning A1 green under the new
   mode, with A2–A5 re-measured by the same run).
   **Files to modify:**
   - `./tmp/verification/2026-11-23-env-bench-realign-gate.py`

## Guidance for Planner

- Documentation hooks fired: a pin changed in `env.sh` (bench commit) → README's
  Pins table, any pin/stamp claims in Known caveats (stamps predate nothing here —
  the stamps ARE the current-pin stamps; the bench-pin prose must say so), and the
  pin rationale in `doc/lanes.html`.
- **Rev 3 addition:** README's "Comparing lanes" section states the evidence mode —
  the gate is same-pin by construction, and a pin bump that does not re-stamp
  renders existing stamps non-comparable unless the bench delta is registry-only
  (`configure.json` + plan archives), which `--registry-pin` admits audibly (the
  accepted delta lands in `comparison.json`); plus the staleness rule of thumb from
  the issue: a future staleness check is delta-based, never a delivery census (the
  verdict vocabulary cannot express declarations for platforms outside the stamped
  matrix — 514 such declarations at this pin).
3. **Step 3:** Documentation sync and close-out.
   - README Pins table: the bench-commit row — `eb19132` → `04f880b`, provenance
     `73747ad` ("Retire the defect-era qemu CFI declarations from the registry"; the
     reversal of `92f7deb`/`216da4e`/`eb19132`'s declaration layer plus the four
     `1aa6928` sweep-row 30 predictions) riding on the existing chain.
   - README's armed-class bullet (~"The bench registry still carries the defect-era
     qemu declarations … stale-but-classifying"): rewrite to past tense — retired at
     `73747ad`, verified by the bench gate (34 retires + 2 rewords, classification
     identical, era sweep clean) and re-graded green at this pin by
     `./tmp/verification/2026-11-23-env-bench-realign-gate*`.
   - README's recorded-codes-instability mover bullet: the `mts-write-after-free-stack`
     open-ended allowance sentence ("stays (exception-class …) even though the healed
     pin landed a benign completion") flips to — allowance retired at `73747ad` (the
     wild-return path was the qemu defect's derailment; 0 on all eleven lanes); a raw
     residue value a future run brings home re-enters by routine bench amendment,
     recorded, never a stop. The aarch64-pa mover sentence stays untouched.
   - `doc/lanes.html`: bench-pin rationale row — the registry realignment note.
   - Final Results: the deferral-closing statement + the post-landing hand-off (below).
   **Files to modify:**
   - `./README.md`
   - `./doc/lanes.html`

## Summary

Closes the RISC-V ISA-CFI arc's registry chapter. The bench realignment `73747ad`
(verified 2026-11-23 by independent diff enumeration: exactly the researcher plan's
34 retires + 2 rewords across 31+1 records; blame 36/36; all 34 retired entries
proven undelivered across eleven lane snapshots; era-vocabulary sweep clean;
declared-30 = delivered-30 = 12; classification identical pre→post) left
`BENCH_COMMIT` at `eb19132`. This cycle pins the realignment HEAD `04f880b`,
re-grades the nine existing stamps at the realigned registry through
`compare_lanes.py` (expecting the identical classification, delta zeros, gate
exit 0), syncs the three doc surfaces the pin hook names, and hands off the
deferral's retirement. No lane re-runs: a registry-only delta cannot move a corpus
key, and the stamps were recorded at the healed qemu this pin's registry describes.

**Post-landing hand-off (user acts, not rounds):**
1. `! rm /home/wsong83/proj/xiangshan/cpu-sec-test-env/benchmark/tmp/reports/defer-issue-riscv64-cfi-class-registry-gaps.json`
   — the deferral file's presence is the open state (machine-local, gitignored; no
   commit). Identity checks before removing (researcher-verified at hand-off): parses
   as JSON, `issue_id` = `riscv64-cfi-class-registry-gaps`, `status` = Open, and this
   cycle's gate evidence at `./tmp/verification/2026-11-23-env-bench-realign-gate*`
   shows A1–A4 green.
2. Bench-side bookkeeping (next time the bench repo opens): a tiny commit flipping
   the archived realignment plan's Issue Log row to Resolved citing this cycle's
   evidence — the `04f880b` precedent pattern.

## Repo Mode

Private. Commit messages carry no tooling attribution; no plan/tmp artifacts staged.
Single consolidated commit at close per the standing doctrine.

## Document Overrides

None beyond the pin hook's own surfaces (README Pins table + Known caveats + the two
caveat bullets, `doc/lanes.html`). The workspace `CLAUDE.md` research-state paragraph
("Next: that bench realignment, …") is the researcher session's to propose after
landing — not a round deliverable.

## Risks

- The gate re-grade asserting byte-stable per-lane counts (A3) is deliberately
  strict: it converts any silent registry surprise (a rebase, an extra bench commit
  sneaking under the pin, a wrong sha) into a hard stop. If A3 fails, diagnose —
  never re-run to make it pass.
- `04f880b` vs `73747ad`: if the user prefers pinning the realignment commit itself,
  the registry is identical and A1–A4 are unaffected; HEAD is this plan's choice for
  the standing practice (pins move to the tip).
- **The evidence mode must stay a narrow door (rev 3).** Its acceptance rule is one
  predicate — the bench delta names `configure.json` and plan archives only — printed
  into `comparison.json`; anything touching a corpus-key input keeps the hard
  refusal. The mode documents an evidence shape; it never relaxes the same-pin gate
  for code-moving bumps. A future staleness check must be delta-based, never a
  delivery census: the verdict vocabulary cannot express declarations for platforms
  outside the stamped matrix (514 such declarations at this pin — a naive census
  misreads them as stale).

## Proposed Changes

- `./env.sh` — `BENCH_COMMIT` → `04f880b998565138c5697ca769811113914d603b`, plus
  the pin-comment provenance stanza (rev 2).
- `./scripts/common/compare_lanes.py` — the registry-only-delta evidence mode
  (rev 3, from issue `gate-mixed-pin-refusal`).
- `./README.md`, `./doc/lanes.html` — pin-provenance sync per Step 3.
- `./tmp/verification/2026-11-23-env-bench-realign-gate.py` — the re-grade script.

## Guidance for Planner

- Authored by the researcher session 2026-11-23 from the verified bench landing
  (`73747ad` diff enumeration, the bench gate's pre/post evidence, the eleven-lane
  matrix of 2026-11-22) and this repo's established gate invocation shape.
- Runs in this repo — no copy step.
- This is the last cycle of the qemu-divergence arc (adjudication → qemu pin + heal
  → bench realignment → this). After landing, the workspace research-state paragraph
  is proposed for update (the realignment drops off the "Next" list) — the
  researcher session handles that with the user directly.

## Commit Log

- e35be44 — 2026-11-23 — Pin the bench at the registry realignment and grade stamps across pins

## History

| Date | Event | Detail |
|------|-------|--------|
| 2026-11-23 | Drafted v1 | Researcher session, from the verified bench landing and the 2026-11-22 gate invocation |
| 2026-11-23 | Coder round 1 complete | Step 1 value edit landed (env.sh:79 `04f880b…`; diff exactly one line; pin-equality, clean-tree, `bash -n` all green); report `-coder-2026-11-23.json`; no issues. One doc flag carried to rev 2 |
| 2026-11-23 | Plan revised (rev 2, operating session) | The coder's doc flag is a discovery the plan did not anticipate: env.sh's bench-pin comment block is the pins convention's fourth doc surface (every prior bump leads with the new stanza) and still narrates `eb19132` as operative. Step 1 gains the provenance-stanza addition; round 2 executes it |
| 2026-11-23 | Coder round 2 complete | Stanza landed: env.sh's bench-pin block leads with `04f880b`/`73747ad`, eb19132 demoted to "Beneath it"; subjects verified, configure.json byte-identity cross-checked, `bash -n` clean; report `-coder-2026-11-23-2.json`; no issues. Step 1 fully landed |
| 2026-11-23 | Tester round FAILURE — plan defect | The sanctioned gate cannot pass as written: compare_lanes' comparability contract (stamp pin == env.sh pin, since `ef6d7dc`) refuses the nine `eb19132` stamps at the `04f880b` pin — exit 2, no comparison.json (A1). The substantive expectation held everywhere in the tester's supplementary imported-classify re-grade: delta 34 removed / 0 added / 2 reworded across 31 records with zero retirement-safety exceptions, undeclared 0, declared-30 12/12, all nine lanes identical to the bench gate, divergence 0, bench delta registry-only (A0/A2–A5 green). Issue `gate-mixed-pin-refusal` filed | Steps 2 blocked at A1 — rev 3 |
| 2026-11-23 | Plan revised (rev 3, operating session) | Adopts the issue's preferred fix: Step 2 (coder) adds the registry-only-delta evidence mode to `scripts/common/compare_lanes.py` (`--registry-pin`, the configure.json/plan-archive-only comparability rule, accepted delta in comparison.json, hard refusal kept for corpus-key deltas); Step 2 (tester) re-runs the sanctioned gate in evidence mode. Step 3 gains the README comparison-section sentence | Cycle resumes |
| 2026-11-23 | Coder round 3 complete | Step 2 (coder) landed in full: `--registry-pin` (40-hex-validated, unknown sha refuses via the object-store guard), the `registry_archive_path` predicate (configure.json + plans/ only), the cached per-stamp-pin delta check refusing with the offending paths, head/tree guards re-anchored to the stamp's own pin, the `registry` provenance block in comparison.json, and the flag-absent path byte-identical (measured). Coder's own evidence-mode run: exit 0, ooe 0, all nine lanes match the A3 table | Step 2 (coder) complete — tester round 2 |
| 2026-11-23 | Tester round 2: **Steps 2 SUCCESS, 9/9** — sanctioned gate exit 0 / ooe 0 in registry-only-delta mode, provenance auditable (`registry.mode`, one accepted delta `eb19132`→`04f880b`, 9 lanes, 4 paths, named in comparison.md); A2 delta 34 removed / 0 added / 2 reworded, removed-but-still-delivered 0, undeclared 0, declared-30 12/12; A3 per-lane counts identical to the bench gate on all nine lanes (from the sanctioned run and the independent re-grade); A4 divergence 0; A5 registry-only; A6–A8 negative controls green (the narrow door holds). No issues filed | Step 2 complete — Step 3 (planner) |
| 2026-11-23 | Planner close-out (operating session, inline) | README: Pins row rebased to `04f880b`/`73747ad` with the retirement parenthetical and the accepted-deltas tail; armed-class bullet rewritten to the retired state; movers bullet reduced to the aarch64-pa mover with the qemu mover's retirement recorded; Comparing lanes gains the evidence-mode paragraph and the refusal wording. `doc/lanes.html`: armed-variants paragraph closed ("The divergence has since closed…"), "Provisional results" to past tense. Stale-claim sweep clean. Final Results written | Cycle complete — commit pending user approval |

## Final Results

COMPLETED (2026-11-23). The bench pin moved to the realignment HEAD, the nine
existing stamps were re-graded against the realigned registry through the
sanctioned gate, the docs carry the retired state, and the registry chapter of
the RISC-V ISA-CFI arc is closed.

- **Step 1** — `env.sh` `BENCH_COMMIT` → `04f880b998565138c5697ca769811113914d603b`
  (coder round 1; diff exactly one line, pin-equality / clean-tree / `bash -n`
  green) plus the pin's own provenance comment (coder round 2, rev 2): the
  bench-pin block now leads with the `04f880b`/`73747ad` realignment stanza and
  demotes `eb19132` to "Beneath it" — the round-1 doc flag caught that this
  block is the pins convention's de-facto fourth doc surface, which the plan
  had not enumerated.
- **Step 2** — the cycle's evidence. Tester round 1 measured the substantive
  expectation green immediately (imported-classify re-grade: delta 34 removed /
  0 added / 2 reworded across 31 records with zero retirement-safety
  exceptions, undeclared 0, declared-30 12/12, all nine lanes identical to the
  2026-11-22 bench gate, armed divergence 0, bench delta registry-only) but the
  SANCTIONED gate was structurally impossible: compare_lanes' comparability
  contract (stamp pin == env.sh pin) refused the nine `eb19132` stamps at the
  `04f880b` pin — issue `gate-mixed-pin-refusal`, rev 3 adopted its preferred
  fix. Coder round 3 implemented the registry-only-delta evidence mode
  (`--registry-pin`, the configure.json/plans-only predicate, the accepted
  delta in `comparison.json`, hard refusal kept elsewhere). Tester round 2:
  **9/9** — sanctioned gate exit 0 / ooe 0 in evidence mode with auditable
  provenance (`registry.mode: registry-only-delta`, one accepted delta
  `eb19132`→`04f880b` across 9 lanes / 4 paths, named in comparison.md);
  A2–A5 re-measured by the same run; A6–A8 negative controls green (flag-absent
  refusal byte-identical, corpus-key delta refused, absent sha refused). The
  evidence mode is a narrow door, and the door has teeth.
- **Step 3** — README: Pins row rebased onto `04f880b`/`73747ad` (retirement
  provenance, the declared-30 12/19→12/12, the re-grade path, the accepted-
  deltas tail, the eb19132 restatement marked retired); the armed-class caveat
  bullet rewritten to the retired state; the movers bullet now carries one
  measured mover (aarch64-pa) with the qemu mover's retirement recorded;
  "Comparing lanes" documents the evidence mode and the narrowed refusal.
  `doc/lanes.html`: the armed variants' divergence story closed ("has since
  closed", retired declarations, identical codes). Stale-claim sweep clean.
- **Cycle economics** — 3 coder rounds + 2 tester rounds + 2 plan revisions
  (rev 2: the env.sh comment surface; rev 3: the gate's evidence mode). Zero
  lane runs, zero deploys, zero builds — the cycle's evidence is a re-grade,
  as scoped.
- **Hand-off (user acts, not rounds)** —
  1. Remove the bench-side deferral (the machine-local record of the open
     state; identity checks per the Summary, gate evidence green in
     `tmp/verification/2026-11-23-env-bench-realign-gate-result.json`):
     `! rm /home/wsong83/proj/xiangshan/cpu-sec-test-env/benchmark/tmp/reports/defer-issue-riscv64-cfi-class-registry-gaps.json`
  2. Bench-side bookkeeping (next bench opening): flip the archived
     realignment plan's Issue Log row to Resolved citing this cycle's gate
     evidence; and push — the bench submodule sits **ahead 10** of
     `origin/master` (the pin resolves locally; README's public-remote
     prerequisite holds only after the bench pushes).
  3. Commit: one consolidated commit on approval (private mode; no tooling
     attribution; stage paths explicitly — the repo root's untracked entries
     are sandbox device mounts, never `git add -A`).
  4. Workspace research-state paragraph (researcher session proposes with the
     user): the bench realignment drops off the "Next" list.

**Retire inventory** (post-commit sweep, as recorded): session reports
`tmp/reports/2026-11-23-env-bench-realign-followup-{coder-2026-11-23,coder-2026-11-23-2,coder-2026-11-23-3,tester-2026-11-23,tester-2026-11-23-2}.json`,
the issue report `tmp/reports/2026-11-23-env-bench-realign-followup-gate-mixed-pin-refusal.json`,
the verification scripts `tmp/verification/2026-11-23-env-bench-realign-{gate.py,gate-result.json,decl-probe.py,delta-probe.py}`,
the gate outputs `tmp/verification/2026-11-23-env-bench-realign-gate{,-probe}/`,
and the round logs `tmp/logs/2026-11-23-env-bench-realign-followup-*.log*`.

## Plan Metadata

```json
{
  "plan_id": "2026-11-23-env-bench-realign-followup",
  "created": "2026-11-23",
  "status": "draft",
  "steps": 4,
  "files_to_modify": ["./env.sh", "./scripts/common/compare_lanes.py", "./README.md", "./doc/lanes.html", "./tmp/verification/2026-11-23-env-bench-realign-gate.py"],
  "pin_change": {"BENCH_COMMIT": "eb191329a4cbb9100c63b826ef3966d7015ed9d8 -> 04f880b998565138c5697ca769811113914d603b"},
  "lane_runs": 0,
  "retire_inventory": [
    "./tmp/reports/2026-11-23-env-bench-realign-followup-coder-2026-11-23.json",
    "./tmp/reports/2026-11-23-env-bench-realign-followup-coder-2026-11-23-2.json",
    "./tmp/reports/2026-11-23-env-bench-realign-followup-coder-2026-11-23-3.json",
    "./tmp/reports/2026-11-23-env-bench-realign-followup-tester-2026-11-23.json",
    "./tmp/reports/2026-11-23-env-bench-realign-followup-tester-2026-11-23-2.json"
  ],
  "residue_named_not_swept": "./tmp/verification/2026-11-23-env-bench-realign-{gate.py,gate-result.json,decl-probe.py,delta-probe.py} and the gate output directories carry no plan-id prefix (the plan's own mandated --out name) and README cites the path as evidence — kept; the issue report -gate-mixed-pin-refusal.json is Step 9.6's candidate; round logs under tmp/logs/ kept",
  "closing_condition": "gate exit 0 in evidence mode with delta zeros and classification identical; deferral file removed by user hand-off; bench-side archived-plan row flip follows",
  "free_mode_assessment": "Operable — every step is in-tree (env.sh edit, compare_lanes.py option, python3/bash on tmp/verification, README/doc edits); no network, no MCP, no out-of-scope writes"
}
```
