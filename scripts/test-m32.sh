#!/bin/bash
# Installiert die gebauten Pakete in einer frischen Mock-chroot und testet g++ -m32 / -m64.
set -euo pipefail
cd "$(dirname "$0")/.."
CFG=mock/rhel8-gts14-x86_64.cfg; R=results/rpm
mock -r "$CFG" -q --clean
mock -r "$CFG" -q --init
mock -r "$CFG" -q --install $R/gcc-toolset-14-gcc-14*.x86_64.rpm $R/gcc-toolset-14-gcc-c++-14*.x86_64.rpm \
    $R/gcc-toolset-14-libstdc++-devel-14*.x86_64.rpm $R/gcc-toolset-14-libstdc++-devel-32bit-14*.x86_64.rpm
mock -r "$CFG" -q --copyin tests/m32test.cpp /builddir/t.cpp
mock -r "$CFG" -q --chroot 'set -e; cd /builddir
for m in -m32 -m64 "-m32 -static-libstdc++"; do
  echo "== g++ $m"
  scl enable gcc-toolset-14 -- g++ -std=c++20 -O2 $m t.cpp -o t
  file -b t | cut -d, -f1-2
  ./t
done'
mock -r "$CFG" -q --clean
