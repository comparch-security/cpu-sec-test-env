#!/usr/bin/env bash
set -euo pipefail
# run.sh LANE   (LANE = riscv64 | riscv64-cfi | riscv64-cfi-zicfiss |
#                      riscv64-cfi-zicfilp)
#
# Boots the deployed riscv64 image under qemu-system-riscv64 (virt machine,
# the fw_jump.bin built from the pinned OpenSBI, the env.sh-pinned -cpu
# profile - rva23s64 for the plain lane, the CFI base pin plus one
# `,<token>=on` per CFI_EXTENSIONS token for a condition lane) with the stamped
# results directory exported to the guest over virtio-9p.  The guest
# (scripts/riscv64/guest/init) runs the prebuilt corpus with
# `./run-test no-make corpus exhausted-run` and copies its results onto the
# share;
# no console parsing, no privileges.
#
# Trees: rootfs.cpio and the 9p share live under the LANE's tree
# (build/<lane>/), the kernel Image is the shared build/riscv64/Image.
#
# An EXIT trap collects whatever the guest left on the share into
# results/<lane>/<stamp>/, writes versions.txt (naming the firmware it
# booted), runs `make -C benchmark clean` and asserts the submodule clean - on
# failure paths too.  A run that hits the lane timeout (exit 124) aborts
# without publishing anything.  The lane is green only if the extracted
# results.json carries the full record set of the tracked registry.

case "${1:-}" in
  riscv64|riscv64-cfi|riscv64-cfi-zicfiss|riscv64-cfi-zicfilp) ;;
  *) echo "usage: $0 riscv64|riscv64-cfi|riscv64-cfi-zicfiss|riscv64-cfi-zicfilp" >&2; exit 2 ;;
esac
if [ $# -ne 1 ]; then
  echo "usage: $0 riscv64|riscv64-cfi|riscv64-cfi-zicfiss|riscv64-cfi-zicfilp" >&2
  exit 2
fi
LANE=$1

ROOT=$(cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$ROOT"
# shellcheck source=../../env.sh
. ./env.sh

die() { echo "riscv64/run ($LANE): $*" >&2; exit 1; }

# The condition's bench class flag must accompany its lane name: the stamp's
# flag line is what keeps an armed run distinguishable from the plain one.
case "$LANE" in
  riscv64)             EXPECT_FLAG="" ;;
  riscv64-cfi)         EXPECT_FLAG=enable_riscv64_cfi ;;
  riscv64-cfi-zicfiss) EXPECT_FLAG=enable_riscv64_cfi ;;
  riscv64-cfi-zicfilp) EXPECT_FLAG=enable_riscv64_cfi ;;
esac
[ "${ENABLE_FLAG:-}" = "$EXPECT_FLAG" ] ||
  die "ENABLE_FLAG=${ENABLE_FLAG:-<unset>} for lane $LANE, expected '${EXPECT_FLAG}' (make ARCH=${LANE%%-cfi*} enable_riscv64_cfi=<zicfiss|zicfilp|both> run selects a condition variant)"

# The platform advertisement carrier must match the lane too: the Makefile
# composes CFI_EXTENSIONS from the same valued flag, so a mismatch means the
# lane wiring changed without this script.
case "$LANE" in
  riscv64)             want_ext="" ;;
  riscv64-cfi)         want_ext="zicfiss,zicfilp" ;;
  riscv64-cfi-zicfiss) want_ext="zicfiss" ;;
  riscv64-cfi-zicfilp) want_ext="zicfilp" ;;
esac
[ "${CFI_EXTENSIONS:-}" = "$want_ext" ] ||
  die "CFI_EXTENSIONS='${CFI_EXTENSIONS:-}' does not match lane $LANE (expected '$want_ext')"

# ---- lane advisory lock ----
mkdir -p "$BUILD_DIR"
exec 9>>"$BUILD_DIR/.lane.lock"
if ! flock -n 9; then
  die "lane busy: $(cat "$BUILD_DIR/.lane.lock" 2>/dev/null || echo unknown) holds $BUILD_DIR/.lane.lock"
fi
printf '%s\n' "$LANE" > "$BUILD_DIR/.lane.lock"

BUILDD="$ROOT/$BUILD_DIR/$LANE"
IMAGE="$ROOT/$BUILD_DIR/riscv64/Image"   # lane-agnostic shared kernel
CPIO="$BUILDD/rootfs.cpio"
SHARE="$BUILDD/share"          # 9p export while the guest runs
STAMP=$(date -u +%Y%m%dT%H%M%SZ)
DEST="$RESULTS_DIR/$LANE/$STAMP"

[ -f "$IMAGE" ] || die "$IMAGE missing - run make ARCH=riscv64 deploy first"
[ -f "$CPIO" ] || die "$CPIO missing - run make ARCH=$LANE deploy first"
# The -bios pin is the fw_jump.bin the deploy built from the pinned OpenSBI
# (built-ins would boot QEMU's bundled firmware, which advertises no SBI FWFT
# CFI features).  `default` - QEMU's own keyword - stays accepted for backward
# compatibility; cwd is the repo root, so the pin's relative path resolves.
case "$QEMU_BIOS_RISCV64" in
  default) ;;
  *)
    [ -f "$QEMU_BIOS_RISCV64" ] ||
      die "firmware $QEMU_BIOS_RISCV64 (QEMU_BIOS_RISCV64) missing - run make ARCH=riscv64 deploy first (scripts/riscv64/build_sbi.sh stages it)"
    ;;
esac

rm -rf "$SHARE"
mkdir -p "$SHARE"

# The LP-readiness probe payload (lane riscv64-cfi-zicfilp only): the deploy
# compiled it into $BUILDD/lpprobe; plant it on the share so the guest init
# hook runs it.  No other lane carries a payload, so that hook is inert there.
if [ "$LANE" = riscv64-cfi-zicfilp ]; then
  [ -x "$BUILDD/lpprobe" ] ||
    die "$BUILDD/lpprobe missing - the deploy did not build the LP-readiness probe (run make ARCH=riscv64 enable_riscv64_cfi=zicfilp deploy)"
  cp -f "$BUILDD/lpprobe" "$SHARE/lpprobe"
fi

# ---- collect + clean + assert, on every exit path ----
cleanup() {
  rc=$?
  set +e
  if [ "$rc" -eq 124 ]; then
    echo "riscv64 lane ($LANE) aborted on timeout (124): publishing nothing" >&2
  else
    mkdir -p "$DEST"
    for f in results.json results.dat variables.json guest-status.txt boot.log lpprobe.out; do
      [ -f "$SHARE/$f" ] && cp -f "$SHARE/$f" "$DEST/"
    done
    # The staging-era fingerprint (the musl-backed classes only: the =zicfilp
    # LP class and the =both musl both-edges class): the pinset hash the deploy
    # verified.  This body runs under set +e, so every derivation must fail
    # LOUD - a missing/unreadable pinset or a reference that disagrees fails the
    # lane (rc=1), never a silent absence (absence is the artifact-era mark, and
    # a post-fix stamp must not be able to impersonate it).  The live pinset is
    # compared against the DEPLOY-BAKED reference the image carries
    # (bench/versions.host.txt inside the CPIO): deploy and run take the lane
    # lock separately, so this turns the between-legs single-operator assumption
    # into a check.
    case "$LANE" in
      riscv64-cfi-zicfilp|riscv64-cfi)
        MUSL_CFI_PINSET=$(sha256sum "$ROOT/$BUILD_DIR/musl-cfi/pinset.json" 2>/dev/null | cut -c1-16)
        if [ -z "$MUSL_CFI_PINSET" ]; then
          echo "ERROR: cannot read the musl-CFI pinset $BUILD_DIR/musl-cfi/pinset.json for the musl-backed lane $LANE" >&2
          rc=1
        else
          export MUSL_CFI_PINSET
          # The reference is extracted FROM THE CPIO the guest actually boots -
          # never from the scratch stage tree, which a `make clean` between the
          # legs removes.  Each failure mode is diagnosed distinctly: an
          # unreadable archive, a non-zero cpio rc (missing member or non-GNU
          # cpio), empty output, an archive that reads but carries no
          # musl-cfi-pinset: line, or a value that disagrees with the live one.
          if [ ! -r "$CPIO" ]; then
            echo "ERROR: the deployed rootfs $CPIO is not readable - cannot verify the deploy-baked musl-CFI pinset (re-run make ARCH=$LANE deploy)" >&2
            rc=1
          else
            cpio_rc=0
            baked="$(cpio -i --to-stdout bench/versions.host.txt < "$CPIO" 2>/dev/null)" || cpio_rc=$?
            if [ "$cpio_rc" -ne 0 ]; then
              echo "ERROR: cannot extract bench/versions.host.txt from $CPIO (cpio rc=$cpio_rc) - the member is missing or the host cpio is not GNU cpio (re-run make ARCH=$LANE deploy)" >&2
              rc=1
            elif [ -z "$baked" ]; then
              echo "ERROR: $CPIO carries an empty bench/versions.host.txt - the deploy baked no host record (re-run make ARCH=$LANE deploy)" >&2
              rc=1
            else
              baked_pinset=$(printf '%s\n' "$baked" | sed -n 's/^musl-cfi-pinset: //p' | head -n1)
              if [ -z "$baked_pinset" ]; then
                echo "ERROR: the deploy-baked $CPIO:bench/versions.host.txt carries no musl-cfi-pinset: line - the image predates the staging fingerprint (re-run make ARCH=$LANE deploy)" >&2
                rc=1
              elif [ "$baked_pinset" != "$MUSL_CFI_PINSET" ]; then
                echo "ERROR: the musl-CFI staging moved between deploy and run: live pinset $MUSL_CFI_PINSET, deploy-baked $baked_pinset (re-deploy, or restore the staging)" >&2
                rc=1
              fi
            fi
          fi
        fi
        ;;
    esac
    # The stamp: its rc is captured (a non-zero stamp publishes NO versions.txt
    # - either complete-with-failed-status or absent, never a headerless
    # fragment), so a mislabel cannot slip through behind a published exit 0.
    # BOTH new failures set rc and fall through to the clean/assert tail below
    # (a die/exit mid-trap would skip the mandated benchmark clean).
    stamp_rc=0
    ENABLE_FLAG="${ENABLE_FLAG:-}" CFI_EXTENSIONS="${CFI_EXTENSIONS:-}" RUN_STATUS="$rc" \
      bash scripts/common/version_stamp.sh "$LANE" "$DEST/versions.txt" || stamp_rc=$?
    if [ "$stamp_rc" -ne 0 ]; then
      echo "ERROR: version_stamp.sh failed (rc=$stamp_rc) - no versions.txt is published for this run" >&2
      rm -f "$DEST/versions.txt"
      [ "$rc" -ne 0 ] || rc=1
    else
      # A stamp must name the firmware it booted: the -bios pin plus the sha256
      # of the fw_jump.bin that was actually on disk for this run.
      {
        echo "# firmware"
        echo "firmware: $QEMU_BIOS_RISCV64"
        if [ -f "$QEMU_BIOS_RISCV64" ]; then
          echo "firmware-sha256: $(sha256sum "$QEMU_BIOS_RISCV64" | cut -d' ' -f1)"
        else
          echo "firmware-sha256: unavailable (not a file: $QEMU_BIOS_RISCV64)"
        fi
        echo "firmware-opensbi-commit: $NEMU_OPENSBI_COMMIT"
      } >> "$DEST/versions.txt"
      # A stamp must name the emulator it ran: the pin is a repo-relative path
      # into the generated tree, and the distro qemu-system-riscv package line
      # records a host prerequisite, not the executing binary - so the binary's
      # own version line and sha256 are the authoritative record (the same shape
      # as the NEMU lane's `# nemu` section).
      {
        echo "# emulator"
        echo "emulator: $QEMU_SYSTEM_RISCV64"
        if [ -f "$QEMU_SYSTEM_RISCV64" ]; then
          echo "emulator-version: $("$QEMU_SYSTEM_RISCV64" --version 2>/dev/null | head -1)"
          echo "qemu-sha256: $(sha256sum "$QEMU_SYSTEM_RISCV64" | cut -d' ' -f1)"
        else
          echo "emulator-version: unavailable (not a file: $QEMU_SYSTEM_RISCV64)"
          echo "qemu-sha256: unavailable (not a file: $QEMU_SYSTEM_RISCV64)"
        fi
      } >> "$DEST/versions.txt"
      # The guest kernel Image is the third boot input beside the firmware and
      # the emulator: hash the exact -kernel payload this run booted.  An
      # empty hash means the file vanished or is unreadable: fail loud, no
      # stamp (an empty-value line would publish provenance the run lacks).
      kernel_sha=$(sha256sum "$IMAGE" 2>/dev/null | cut -d' ' -f1)
      if [ -n "$kernel_sha" ]; then
        {
          echo "# kernel"
          echo "kernel: $IMAGE"
          echo "kernel-sha256: $kernel_sha"
        } >> "$DEST/versions.txt"
      else
        echo "ERROR: cannot hash the kernel Image $IMAGE (missing or unreadable) - no versions.txt is published for this run" >&2
        rm -f "$DEST/versions.txt"
        [ "$rc" -ne 0 ] || rc=1
      fi
    fi
    # Publication is the one irreversible act: a missing stamp must not leave
    # a silently incomplete "full" stamp behind an exit 0.
    if [ ! -s "$DEST/versions.txt" ]; then
      echo "ERROR: version_stamp.sh did not write $DEST/versions.txt" >&2
      rc=1
    fi
    echo "collected $LANE lane artifacts into $DEST"
  fi
  # The recipe inherits the lane's MAKEFLAGS (ARCH plus the class flag on an
  # armed condition), which the bench Makefile's own guard refuses; drop those
  # names here (stage_corpus.sh's discipline) and let a failing clean fail the
  # lane - the error text is the diagnosis.
  assert_rc=0
  if ! env -u MAKEFLAGS -u MFLAGS -u ARCH -u enable_riscv64_cfi make -C benchmark clean; then
    echo "ERROR: 'make -C benchmark clean' failed - the submodule may still carry generated artifacts" >&2
    assert_rc=1
  fi
  if [ -e benchmark/run-test ]; then
    echo "ERROR: generated benchmark/run-test survived the clean (a following host lane would run it under binfmt)" >&2
    assert_rc=1
  fi
  if [ -n "$(git -C benchmark status --short)" ]; then
    echo "ERROR: benchmark submodule left dirty after clean:" >&2
    git -C benchmark status --short >&2
    assert_rc=1
  fi
  if [ "$rc" -ne 0 ]; then exit "$rc"; fi
  exit "$assert_rc"
}
trap cleanup EXIT

# The CPU request: rva23s64 in env.sh (qemu's named RVA23 Linux-capable hart
# profile) for the plain lane; for a condition lane the base pin plus one
# `,<token>=on` per CFI_EXTENSIONS token in carrier order (the both condition
# reproduces the former both-form request byte-for-byte) - without the
# advertisement the kernel and OpenSBI are blind to CFI.  Ubuntu's riscv64
# cross glibc is RVA23U64-based, so a narrower model is a latent
# illegal-instruction in the guest's own libc; rva23u64 is the whitelisted
# fallback.  The machine/firmware/memory pins ride likewise.
if [ "$LANE" = riscv64 ]; then
  CPU_REQ="$QEMU_CPU_RISCV64"
else
  CPU_REQ="$QEMU_CPU_RISCV64_CFI_BASE"
  IFS=, read -r -a _exts <<< "${CFI_EXTENSIONS:-}"
  for _tok in "${_exts[@]}"; do
    case "$_tok" in
      zicfiss|zicfilp) CPU_REQ="$CPU_REQ,$_tok=on" ;;
      *) die "unknown CFI extension token '$_tok' in CFI_EXTENSIONS='${CFI_EXTENSIONS:-}'" ;;
    esac
  done
fi
# The musl-backed classes' static corpus (~150-260 MB) does not fit the plain
# 256 MB pin; compose -m from QEMU_MEM_RISCV64_MUSL_CFI on those conditions only
# (the =zicfilp LP class and the =both musl both-edges class), so every other
# lane's memory configuration is unchanged.  An EXACT-equality case on the whole
# lane name: a prefix form would hand the =zicfiss lane the raised pin and
# silently break the memory-invariance claim for the plain/=zicfiss lanes.
case "$LANE" in
  riscv64-cfi-zicfilp|riscv64-cfi) MEM_PIN="$QEMU_MEM_RISCV64_MUSL_CFI" ;;
  *) MEM_PIN="$QEMU_MEM_RISCV64" ;;
esac
# shellcheck disable=SC2086
set +e
timeout "$LANE_RUN_TIMEOUT" "$QEMU_SYSTEM_RISCV64" \
  -cpu "$CPU_REQ" -M "$QEMU_MACH_RISCV64" -bios "$QEMU_BIOS_RISCV64" \
  -m "$MEM_PIN" \
  -kernel "$IMAGE" -initrd "$CPIO" \
  -append 'console=ttyS0 earlycon' \
  -fsdev "local,id=fs0,path=$SHARE,security_model=none" \
  -device virtio-9p-device,mount_tag=host0,fsdev=fs0 \
  -nographic 2>&1 | tee "$SHARE/boot.log"
qemu_rc=${PIPESTATUS[0]}
set -e
[ "$qemu_rc" -eq 124 ] && exit 124
[ "$qemu_rc" -eq 0 ] ||
  die "qemu-system-riscv64 exited $qemu_rc (see $SHARE/boot.log)"

# ---- the guest's status handshake ----
[ -f "$SHARE/guest-status.txt" ] ||
  die "guest-status.txt missing from the 9p share - the guest did not complete (see $SHARE/boot.log)"
grep -q 'run-test-exit: 0' "$SHARE/guest-status.txt" ||
  die "guest did not report a clean run: $(cat "$SHARE/guest-status.txt")"

# ---- completeness gate: the full tracked record set ----
[ -f "$SHARE/results.json" ] || die "results.json missing from the 9p share"
python3 - "$SHARE/results.json" "$ROOT/benchmark/configure.json" <<'PY'
import json, sys
res, reg = (json.load(open(p)) for p in sys.argv[1:3])
missing = sorted(set(reg) - set(res))
extra = sorted(set(res) - set(reg))
if missing or extra:
    sys.exit("results.json record set != tracked registry "
             "(missing=%d e.g. %s; extra=%d e.g. %s)"
             % (len(missing), missing[:3], len(extra), extra[:3]))
print("riscv64/run: results.json carries all %d tracked records" % len(res))
PY

echo "riscv64/run ($LANE): ok"
