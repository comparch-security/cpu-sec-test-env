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
# environment - so this wrapper rewrites the .dts it is handed IN PLACE
# (appending the condition's extensions to riscv,isa-extensions and to the
# riscv,isa string) and runs the real dtc on that same file.  In-place is the
# only ordering that satisfies both the compile AND workload-builder's
# check_dtb_memory_layout, which reads the SAME on-disk .dts AFTER the compile
# (build-firmware-linux.sh:273) and would refuse an initramfs past the
# unpatched memory end; the template is regenerated every build, so the
# mutation carries no cross-run staleness.  Env-side by design: the
# workload-builder pin stays frozen.
#
# The musl-backed classes (the zicfilp LP class and the =both musl both-edges
# class) additionally need a LARGER memory node than the default 0x8000000
# (128 MiB): the fully static corpus (~150-260 MB) would die in the initramfs
# load/unpack path.  STRICTLY gated on CFI_EXTENSIONS being exactly `zicfilp` or
# `zicfiss,zicfilp` (the interposer runs for EVERY condition lane, so an
# unguarded patch would repoint the plain/=zicfiss DTs and break those re-stamp
# lanes' memory invariance): the memory@ node's reg size is rewritten to
# NEMU_VENUE_MUSL_CFI_MEM_SIZE in place, ahead of the layout check above.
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
      if [ -f "$1" ]; then input=$1; args+=("$1"); else args+=("$1"); fi
      shift ;;
  esac
done
[ -n "$input" ] || { echo "dtc-cfi: no input .dts in the dtc argument list" >&2; exit 1; }

# In-place rewrite of $input (the advertisement always; the memory node for the
# musl-backed classes only), then the real dtc compiles the SAME file so
# workload-builder's later read of it sees the patch.
python3 - "$input" <<'PY'
import os, re, sys

src = sys.argv[1]
ext_env = os.environ.get("CFI_EXTENSIONS", "")
is_musl = ext_env in ("zicfilp", "zicfiss,zicfilp")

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

# The musl-backed classes' raised memory node, STRICTLY gated on the two musl
# values of CFI_EXTENSIONS.  address-cells=2 size-cells=2: keep the memory@
# node's base (cells 0,1) and rewrite its size (cells 2,3) to
# NEMU_VENUE_MUSL_CFI_MEM_SIZE.
if is_musl:
    newsize = int(os.environ.get("NEMU_VENUE_MUSL_CFI_MEM_SIZE", "0"), 0)
    if newsize <= 0:
        sys.exit("dtc-cfi: the musl-backed class %r needs NEMU_VENUE_MUSL_CFI_MEM_SIZE set (got %r)" % (ext_env, os.environ.get("NEMU_VENUE_MUSL_CFI_MEM_SIZE")))
    def patch_mem(match):
        node = match.group(0)
        def reg_sub(rm):
            cells = re.findall(r'0x[0-9a-fA-F]+|\d+', rm.group(1))
            if len(cells) < 4:
                return rm.group(0)
            hi = (newsize >> 32) & 0xffffffff
            lo = newsize & 0xffffffff
            return 'reg = <%s %s 0x%x 0x%x>' % (cells[0], cells[1], hi, lo)
        return re.sub(r'reg\s*=\s*<([^>]+)>', reg_sub, node, count=1)
    text, n_mem = re.subn(r'[A-Za-z0-9,_-]*memory(?:@[^{]*)?\s*\{[^}]*\};', patch_mem, text, count=1)
    if n_mem != 1:
        sys.exit("dtc-cfi: the DTS carries no memory node (cannot raise the musl-backed class's boot memory)")

with open(src, "w", encoding="utf-8") as fh:
    fh.write(text)
PY

exec "$real_dtc" "${args[@]}"
