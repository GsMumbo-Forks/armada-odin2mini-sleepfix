#!/bin/bash
set -euxo pipefail
shopt -s nullglob
tarballs=(/packages/kernel/armada-kernel-*.tar.zst)
[ "${#tarballs[@]}" -eq 1 ] || { echo "expected one kernel tarball, got ${#tarballs[@]}" >&2; exit 1; }
TARBALL="${tarballs[0]}"
KVER="${TARBALL##*/armada-kernel-}"; KVER="${KVER%.tar.zst}"
( cd /packages/kernel && sha256sum -c "$(basename "${TARBALL}").sha256" )

rm -rf /usr/lib/modules/*
tar --extract --zstd -f "${TARBALL}" -C /usr/
depmod -a "${KVER}" -b /

# Same initramfs step the upstream image runs (copied from the matching
# upstream revision by the workflow).
bash /ctx/55-generate-initramfs.sh
ls -la "/usr/lib/modules/${KVER}/"
