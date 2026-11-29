#!/usr/bin/env bash
set -euo pipefail
# assert_lp_class.sh TEST_DIR MANIFEST OBJDUMP READELF
#
# Asserts the zicfilp LP corpus CLASS IDENTITY on the staged binaries - the
# facts the (draft) sys_info identity cannot carry, since no staged or guest
# sys_info records compile flags.  The unit set is ENUMERATED FROM THE MANIFEST
# (its `units` entries plus the `support_files` - never a directory scan), with
# the image builders' side-file exemption for the non-ELF registry side files
# (a magic-byte test first); a zero-unit enumeration is a FAIL, and the unit
# count is cross-checked against the manifest's own `units` count.
#
# Checks, every unit:
#   (i)   the manifest toolchain line names riscv64-unknown-linux-gnu (GCC 16)
#   (ii)  fully static: no PT_INTERP, no NEEDED (the closure-empty fact; the
#         acc-check-ASLR support ELF is a class-built unit and carries it too)
#   (iii) every unit's Tag_RISCV_arch carries the `zicfilp` token (version
#         suffixes stripped)
#   (iv)  every cfi-* unit censuses pure-LP: lpad > 0, sspush == 0,
#         sspopchk == 0 (the -fcf-protection=branch signature) - positive
#         evidence, so at least one cfi-* unit must exist to census
#
# PASS/FAIL evidence lines go to stdout; exit non-zero on any FAIL.  Called by
# both LP deploys (scripts/riscv64/build_image.sh, scripts/riscv64_nemu/
# prepare.sh) and again by the venue image builder on the verbatim copy.

die() { echo "riscv64/assert_lp_class: $*" >&2; exit 2; }

if [ $# -ne 4 ]; then
  echo "usage: $0 TEST_DIR MANIFEST OBJDUMP READELF" >&2
  exit 2
fi
TEST_DIR=$1
MANIFEST=$2
OBJDUMP=$3
READELF=$4

[ -d "$TEST_DIR" ] || die "TEST_DIR '$TEST_DIR' is not a directory"
[ -f "$MANIFEST" ] || die "MANIFEST '$MANIFEST' is not a file"
[ -x "$OBJDUMP" ] || die "OBJDUMP '$OBJDUMP' is not executable"
[ -x "$READELF" ] || die "READELF '$READELF' is not executable"

fails=0
pass() { echo "PASS  $*"; }
fail() { echo "FAIL  $*"; fails=$((fails + 1)); }

# ---- enumerate the unit set from the manifest (never a directory scan) ----
mapfile -t rows < <(python3 - "$MANIFEST" <<'PY'
import json, sys
m = json.load(open(sys.argv[1]))
print("TOOLCHAIN\t" + (m.get("toolchain") or ""))
print("UNITCOUNT\t%d" % len(m.get("units", [])))
for u in m.get("units", []):
    print("UNIT\t" + u["name"])
for s in m.get("support_files", []):
    print("SUPPORT\t" + s["name"])
for s in m.get("side_files", []):
    print("SIDE\t" + s["name"])
PY
)
TOOLCHAIN=""
UNITCOUNT=0
ENUM_UNITS=0
UNITS=()
SIDE_BASES=()
for row in "${rows[@]}"; do
  kind=${row%%$'\t'*}
  val=${row#*$'\t'}
  case "$kind" in
    TOOLCHAIN) TOOLCHAIN=$val ;;
    UNITCOUNT) UNITCOUNT=$val ;;
    UNIT)      UNITS+=("$val"); ENUM_UNITS=$((ENUM_UNITS + 1)) ;;
    SUPPORT)   UNITS+=("$val") ;;
    SIDE)      SIDE_BASES+=("$(basename "$val")") ;;
  esac
done

# ---- (i) the manifest toolchain is the GCC 16 pin ----
case "$TOOLCHAIN" in
  *riscv64-unknown-linux-gnu*) pass "manifest toolchain is the GCC 16 pin: $TOOLCHAIN" ;;
  *) fail "manifest toolchain '$TOOLCHAIN' does not name riscv64-unknown-linux-gnu (the GCC 16 pin)" ;;
esac

# ---- no vacuous quantifier: the enumerated unit set must be non-empty and
#      match the manifest's own declared unit count ----
if [ "$UNITCOUNT" -ge 1 ] && [ "$ENUM_UNITS" -eq "$UNITCOUNT" ] && [ "${#UNITS[@]}" -gt 0 ]; then
  pass "enumerated ${#UNITS[@]} class files from the manifest (units=$ENUM_UNITS == declared $UNITCOUNT, plus support files)"
else
  fail "the manifest enumerated no usable unit set (units=$ENUM_UNITS, declared=$UNITCOUNT, files=${#UNITS[@]}) - refusing a vacuous quantifier"
fi

is_side_base() { local b=$1 s
  for s in ${SIDE_BASES[@]+"${SIDE_BASES[@]}"}; do [ "$b" = "$s" ] && return 0; done
  return 1
}
ext_name() { printf '%s\n' "$1" | sed -E 's/[0-9]+(p[0-9]+)?$//'; }

censused_cfi=0
for name in ${UNITS[@]+"${UNITS[@]}"}; do
  rel=${name#test/}
  path="$TEST_DIR/$rel"
  base=$(basename "$rel")
  if [ ! -f "$path" ]; then
    fail "$name: staged unit absent at $path"
    continue
  fi
  # magic-byte test first: a non-ELF must be a declared side file, else a defect
  if [ "$(head -c 4 "$path")" != $'\x7fELF' ]; then
    if is_side_base "$base"; then
      continue
    fi
    fail "$name: not an ELF and not a declared side file"
    continue
  fi
  # (ii) fully static: no PT_INTERP and no NEEDED
  interp=$("$READELF" -lW "$path" | sed -n 's/.*Requesting program interpreter: \([^]]*\).*/\1/p')
  if [ -n "$interp" ]; then
    fail "$name: carries PT_INTERP '$interp' - not fully static"
  fi
  needed=$("$READELF" -d "$path" | grep -c 'NEEDED' || true)
  if [ "${needed:-0}" -ne 0 ]; then
    fail "$name: carries $needed NEEDED entries - not fully static"
  fi
  if [ -z "$interp" ] && [ "${needed:-0}" -eq 0 ]; then
    pass "$name: fully static (no PT_INTERP, no NEEDED)"
  fi
  # (iii) the zicfilp ISA tag (version suffixes stripped)
  tag=$("$READELF" -A "$path" | sed -n 's/.*Tag_RISCV_arch: *"\{0,1\}\([^"]*\)"\{0,1\}.*/\1/p')
  lp_tag=0
  if [ -n "$tag" ]; then
    for t in $(echo "${tag#rv64}" | tr '_' ' '); do
      [ "$(ext_name "$t")" = zicfilp ] && { lp_tag=1; break; }
    done
  fi
  if [ "$lp_tag" -eq 1 ]; then
    pass "$name: Tag_RISCV_arch carries zicfilp"
  else
    fail "$name: Tag_RISCV_arch '${tag:-<none>}' carries no zicfilp token"
  fi
  # (iv) the cfi-* units are pure-LP: lpad present, no shadow-stack ops
  case "$base" in
    cfi-*)
      lp=$("$OBJDUMP" -d "$path" | grep -c '\blpad\b' || true)
      ss=$("$OBJDUMP" -d "$path" | grep -c '\bsspush\b' || true)
      sp=$("$OBJDUMP" -d "$path" | grep -c '\bsspopchk\b' || true)
      censused_cfi=$((censused_cfi + 1))
      if [ "${lp:-0}" -gt 0 ] && [ "${ss:-0}" -eq 0 ] && [ "${sp:-0}" -eq 0 ]; then
        pass "$name: pure-LP census (lpad=$lp sspush=$ss sspopchk=$sp)"
      else
        fail "$name: not pure-LP (lpad=${lp:-0} sspush=${ss:-0} sspopchk=${sp:-0}; lpad>0 and sspush=sspopchk=0 required)"
      fi
      ;;
  esac
done

if [ "$censused_cfi" -ge 1 ]; then
  pass "censused $censused_cfi cfi-* unit(s) for the pure-LP signature"
else
  fail "no cfi-* unit to census - the LP class's forward-edge signature is unproven"
fi

if [ "$fails" -ne 0 ]; then
  echo "riscv64/assert_lp_class: FAIL - $fails finding(s) over ${#UNITS[@]} class files"
  exit 1
fi
echo "riscv64/assert_lp_class: ok - ${#UNITS[@]} class files are fully static, zicfilp-tagged, and pure-LP"
