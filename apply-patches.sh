#!/bin/bash
# Apply the Odin 2 Mini sleep fix (armada-os/armada PR #731) to an upstream
# Armada checkout. Usage: apply-patches.sh <path-to-armada-checkout>
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
kdir="$1/packages/kernel"
series="$kdir/patches/series"

insert_after() {
    local anchor="$1" new="$2"
    grep -qxF "$new" "$series" && return 0
    grep -qxF "$anchor" "$series" || { echo "anchor not found in series: $anchor" >&2; exit 1; }
    sed -i "/^$(printf '%s' "$anchor" | sed 's/[.[\*^$/]/\\&/g')\$/a $new" "$series"
}

for p in "$here"/patches/*.patch; do
    name="$(basename "$p")"
    if [ -e "$kdir/patches/$name" ]; then
        echo "upstream already ships $name"
    else
        cp "$p" "$kdir/patches/$name"
    fi
done
insert_after 0058_AYN-Odin2-Mini--backlight.patch 0058a-backlight-odin2mini-power-down-across-system-suspend.patch
insert_after 0059_AYN-Odin2-Mini--hynitron--cstxxx.patch 0059a-input-hynitron-cstxxx-power-down-across-system-suspend.patch
# Host-tools fix for kernel-headers >= 7.3 on aarch64 builders (upstream
# carries it after dfed5d6; harmless if already present).
n=0000-tools-linux-types.h-Add-128-bit-integer-types-for-arm64-UAPI-structures.patch
grep -qxF "$n" "$series" || echo "$n" >> "$series"
grep -nE '^005[89]|^0000-tools' "$series"

# The pinned Fedora builder ships libzstd 1.6.0 but dnf installs the zstd CLI
# at 1.5.7, which refuses to run against the newer library. Make them match
# before the tarball is compressed.
bsh="$kdir/build.sh"
if ! grep -q 'sleepfix: zstd' "$bsh"; then
    python3 - "$bsh" <<'PY'
import sys
p = sys.argv[1]; s = open(p).read()
anchor = "    findutils diffutils gawk grep sed coreutils hostname gzip tar ccache kmod\n"
assert anchor in s, "dnf install line not found in kernel build.sh"
fix = '''# sleepfix: zstd CLI and libzstd must be the same version
lv="$(rpm -q --qf '%{VERSION}-%{RELEASE}' libzstd)"
if [ "$(rpm -q --qf '%{VERSION}-%{RELEASE}' zstd)" != "$lv" ]; then
    dnf -y install "zstd-${lv}" || dnf -y distro-sync zstd libzstd
fi
zstd -V
'''
open(p, "w").write(s.replace(anchor, anchor + fix, 1))
PY
fi
