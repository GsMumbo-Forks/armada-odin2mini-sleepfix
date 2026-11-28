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
