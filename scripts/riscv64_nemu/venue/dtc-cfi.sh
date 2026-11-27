#!/usr/bin/env bash
set -euo pipefail
# dtc-cfi.sh - the venue's DTC interposer for the CFI condition lanes: compile
# the guest device tree with the condition's extension list advertised.
#
# Why an interposer and not a template edit: workload-builder REGENERATES
# $OUT/generated-dts/<name>.dts.in on every build-firmware-linux.sh run
# (dts_generate_template in scripts/dts-config.sh), so a patch applied to the
# template file never survives to the compile.  The compile itself is the
# venue's documented hook - build-firmware-linux.sh takes DTC from the
# environment - so this wrapper rewrites the .dts it is handed (appending the
# condition's extensions to riscv,isa-extensions and to the riscv,isa string)
# and runs the real dtc on the patched copy.  Env-side by design: the
# workload-builder pin stays frozen.
#
# The advertisement list is CFI_EXTENSIONS (exported by the lane prepare
# script, cross-checked against the lane name): zicfiss, zicfilp, or
# zicfiss,zicfilp.  The append order is this interposer's canonical venue order
# - zicfilp before zicfiss, regardless of the carrier's order - so the
# both-condition DTB stays byte-stable with the boot-proven compiled spelling
# (`riscv,isa-extensions = ..., "zicfilp", "zicfiss"` /
# `riscv,isa = "..._zicfilp_zicfiss"`).  This order is independent of the qemu
# CPU request's carrier order: the two channels already spell in different
# orders today, and each keeps its own.
#
# The advertisement is a precondition of arming, not a cosmetic claim: OpenSBI
# v1.9 gates its FWFT LANDING_PAD/SHADOW_STACK advertisement on the DT hart
# features, and the kernel's user-CFI probe reads the same node.  Without it
# both firmware and kernel are blind to CFI and every armed record dies at the
# self-arm blob's fail path (exit 20).  It is therefore scoped to the condition
# lanes: arming follows this advertisement, so a plain-lane DT carrying it
# would make the 7.3.4 kernel write the ssp CSR at the first userspace return,
# and the plain pinned interpreter (no ssp CSR) panics at boot (measured
# 2026-11-17).  venue/build-image.sh selects this interposer by its condition
# list and asserts the compiled DTB carries exactly that list.
#
# Invoked as DTC=<this> with dtc's own argument vector; venue/build-image.sh
# installs it into $OUT with mode 0755 first (build-firmware execs "$DTC"
# directly, and this repository tracks its scripts without the executable
# bit).  A wrapper that cannot find its input, or a DTS with no
# riscv,isa-extensions property, fails the build rather than silently
# compiling an advertisement-free tree.

real_dtc=$(command -v dtc) || { echo "dtc-cfi: dtc not found on PATH" >&2; exit 1; }
if [ "$(readlink -f "$real_dtc")" = "$(readlink -f "$0")" ]; then
  echo "dtc-cfi: the dtc on PATH is this wrapper itself - refusing to recurse" >&2
  exit 1
fi

args=()
input=""
while [ $# -gt 0 ]; do
  case "$1" in
    -o|-i|-d) args+=("$1" "${2:?}"); shift 2 ;;
    -*)       args+=("$1"); shift ;;
    *)
      if [ -f "$1" ]; then input=$1; args+=("__INPUT__"); else args+=("$1"); fi
      shift ;;
  esac
done
[ -n "$input" ] || { echo "dtc-cfi: no input .dts in the dtc argument list" >&2; exit 1; }

patched=$(mktemp)
trap 'rm -f "$patched"' EXIT

python3 - "$input" "$patched" <<'PY'
import os, re, sys

src, dst = sys.argv[1:3]
ext_env = os.environ.get("CFI_EXTENSIONS", "")

# The advertisement is the condition's list.  The canonical venue append order
# is zicfilp before zicfiss (the boot-proven compiled spelling), applied here
# as an explicit per-condition table so the both list cannot drift.
ADVERT = {
    "zicfiss":         (', "zicfiss"',           "_zicfiss"),
    "zicfilp":         (', "zicfilp"',           "_zicfilp"),
    "zicfiss,zicfilp": (', "zicfilp", "zicfiss"', "_zicfilp_zicfiss"),
}
if ext_env not in ADVERT:
    sys.exit("dtc-cfi: CFI_EXTENSIONS must name zicfiss/zicfilp (got %r)" % ext_env)
suffix, legacy_suffix = ADVERT[ext_env]
tokens = ext_env.split(",")

text = open(src, encoding="utf-8").read()

def add_extensions(match):
    body = match.group(1).rstrip()
    if all('"%s"' % t in body for t in tokens):
        return match.group(0)
    return 'riscv,isa-extensions = %s%s;' % (body, suffix)

def add_legacy(match):
    value = match.group(2)
    if all(t in value.split("_") for t in tokens):
        return match.group(0)
    return '%s "%s%s"' % (match.group(1), value, legacy_suffix)

text, n_ext = re.subn(r'riscv,isa-extensions\s*=\s*([^;]*);', add_extensions, text, count=1)
if n_ext != 1:
    sys.exit("dtc-cfi: the DTS carries no riscv,isa-extensions property (cannot advertise the condition's extensions)")
# riscv,isa-base is a different property; the pattern below requires the
# assignment directly after `riscv,isa`, so it cannot match `-base`/`-extensions`.
text, n_isa = re.subn(r'(riscv,isa\s*=\s*)"([^"]*)"', add_legacy, text, count=1)
if n_isa != 1:
    sys.exit("dtc-cfi: the DTS carries no riscv,isa string (cannot advertise the condition's extensions)")

with open(dst, "w", encoding="utf-8") as fh:
    fh.write(text)
PY

for i in "${!args[@]}"; do
  [ "${args[$i]}" = "__INPUT__" ] && args[$i]=$patched
done
exec "$real_dtc" "${args[@]}"
