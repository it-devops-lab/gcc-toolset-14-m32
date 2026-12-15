#!/bin/bash
# Baut SRPM und RPMs in Mock. Zusaetzliche Argumente gehen an 'mock --rebuild',
# z. B. --with docs --with nvptx (Standard hier: beides aus) oder --without m32_libstdcxx.
set -euo pipefail
cd "$(dirname "$0")/.."
CFG=mock/rhel8-gts14-x86_64.cfg
OPTS=(--without docs --without nvptx)
[ $# -gt 0 ] && OPTS=("$@")
scripts/fetch-sources.sh
avail=$(df --output=avail -BG /var/lib/mock | tail -1 | tr -dc 0-9)
[ "$avail" -lt 30 ] && echo "WARNUNG: nur ${avail} GB frei unter /var/lib/mock, der Build braucht ca. 30 GB." >&2
rm -rf results/srpm results/rpm; mkdir -p results/srpm results/rpm
mock -r "$CFG" --buildsrpm --spec gcc.spec --sources . "${OPTS[@]}" --resultdir results/srpm
mock -r "$CFG" --rebuild results/srpm/*.src.rpm --nocheck "${OPTS[@]}" --resultdir results/rpm
ls results/rpm/*.rpm
