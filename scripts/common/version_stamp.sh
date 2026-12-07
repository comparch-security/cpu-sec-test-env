#!/usr/bin/env bash
set -euo pipefail
# version_stamp.sh LANE OUT_FILE [RUN_STATUS]
#
# Writes the host-provenance record: env.sh pins + dpkg-query versions of the
# pinned host packages + the host `uname -a`.  The uname line is tagged
# "host-uname:" so scripts/riscv64/guest/init can drop it when seeding the
# guest's test/sys_info.txt (the guest records its own kernel, never this one).
# An optional ENABLE_FLAG in the environment is recorded as the lane's
# flag line so variant lanes remain distinguishable.
#
# Two sections make every stamp self-describing for the lane comparison
# (scripts/common/compare_lanes.py):
#   # bench checkout - bench-head (rev-parse HEAD) and bench-tree
#     (describe --always --dirty), so a stamp states the checkout its results
#     came from.  A failing git records an "unavailable" sentinel with its rc,
#     never a value and never a crash.
#   # run status - "run-status: ok" when the run finished, "run-status: failed
#     (rc=N)" otherwise, from $3 or $RUN_STATUS.  Collectors pass their own
#     final rc; a caller that records no rc publishes "ok".

if [ $# -lt 2 ] || [ $# -gt 3 ]; then
  echo "usage: $0 LANE OUT_FILE [RUN_STATUS]" >&2
  exit 2
fi
LANE=$1
OUT=$2
run_status=${3:-${RUN_STATUS:-ok}}

case "$LANE" in
  # Variant lane names are explicit entries, mirroring the aarch64 precedent: a
  # riscv64-* wildcard would also accept a typo.  A refused stamp exits 2, and
  # both run wrappers call this under `set +e`, so a missing entry is silent -
  # compare_lanes.py would then report the lane absent.
  x86_64|riscv64|riscv64-cfi|riscv64-cfi-zicfiss|riscv64-cfi-zicfilp|riscv64-nemu|riscv64-nemu-cfi|riscv64-nemu-cfi-zicfiss|riscv64-nemu-cfi-zicfilp|cheri_riscv64|aarch64|aarch64-*|aarch64-morello) ;;
  *)
    echo "usage: $0 LANE OUT_FILE  (LANE must be a known lane name, got '$LANE')" >&2
    exit 2
    ;;
esac

ROOT=$(cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$ROOT"
# shellcheck source=../../env.sh
. ./env.sh

# The flag line's class map is validated BEFORE the output block opens $OUT: an
# unknown advertisement value must fail closed with NOTHING written - the
# collectors' [ -s ] guards would accept a non-empty partial versions.txt, so a
# headerless fragment behind a published exit 0 is the one shape to rule out.
case "${CFI_EXTENSIONS:-}" in
  ""|zicfiss|zicfilp|zicfiss,zicfilp) ;;
  *)
    echo "version_stamp: CFI_EXTENSIONS='${CFI_EXTENSIONS}' is not a known class value ('' | zicfiss | zicfilp | zicfiss,zicfilp)" >&2
    exit 2
    ;;
esac

mkdir -p -- "$(dirname -- "$OUT")"
{
  echo "# lane: ${LANE}"
  if [ -n "${CFI_EXTENSIONS:-}" ]; then
    echo "cfi-extensions: ${CFI_EXTENSIONS:-}"
  fi
  # The musl-backed lanes' staging-era fingerprint: the musl-CFI pinset hash the
  # deploy verified, carried by the callers (the musl-backed lanes only) so a
  # stamp names which staging built its corpus; the =zicfiss glibc stamps'
  # absence of this line is their CORRECT class record.  Caller-gated: an empty
  # value emits no line - the artifact-era stamps' absence of this line is their
  # era mark, and it must not be impersonable.
  if [ -n "${MUSL_CFI_PINSET:-}" ]; then
    echo "musl-cfi-pinset: ${MUSL_CFI_PINSET:-}"
  fi
  if [ -n "${ENABLE_FLAG:-}" ]; then
    # The flag line tells the truth about the class: exact equality on the FULL
    # carrier value - `zicfiss` for the armed glibc class, `zicfilp` for the
    # musl LP class, everything else `=yes` for the musl both-edges class (its
    # carrier is the composite `zicfiss,zicfilp`, which CONTAINS both single
    # tokens, so any substring/prefix form would mislabel it) and for the host
    # and aarch64 lanes' empty advertisement.
    case "${CFI_EXTENSIONS:-}" in
      zicfiss) echo "${ENABLE_FLAG}=zicfiss" ;;
      zicfilp) echo "${ENABLE_FLAG}=zicfilp" ;;
      *)       echo "${ENABLE_FLAG}=yes" ;;
    esac
  fi
  echo "# pins (env.sh)"
  cat env.sh
  echo "# host packages (dpkg-query)"
  for p in ${STAMP_PACKAGES}; do
    dpkg-query -W -f='${Package} ${Version}\n' "$p" 2>/dev/null || echo "$p MISSING"
  done
  echo "# host kernel"
  echo "host-uname: $(uname -a)"
  echo "# bench checkout"
  git_rc=0
  bench_head=$(git -C benchmark rev-parse HEAD 2>/dev/null) || git_rc=$?
  if [ "$git_rc" -eq 0 ] && [ -n "$bench_head" ]; then
    echo "bench-head: $bench_head"
  else
    echo "bench-head: unavailable (git rc=$git_rc)"
  fi
  git_rc=0
  bench_tree=$(git -C benchmark describe --always --dirty 2>/dev/null) || git_rc=$?
  if [ "$git_rc" -eq 0 ] && [ -n "$bench_tree" ]; then
    echo "bench-tree: $bench_tree"
  else
    echo "bench-tree: unavailable (git rc=$git_rc)"
  fi
  echo "# run status"
  if [ "$run_status" = ok ] || [ "$run_status" = 0 ]; then
    echo "run-status: ok"
  else
    echo "run-status: failed (rc=$run_status)"
  fi
} > "$OUT"
