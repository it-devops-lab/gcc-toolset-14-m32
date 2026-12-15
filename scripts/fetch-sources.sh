#!/bin/bash
# Holt die Quell-Tarballs aus dem originalen RHEL-SRPM und prueft sie gegen 'sources'.
set -euo pipefail
cd "$(dirname "$0")/.."
NVR=gcc-toolset-14-gcc-14.2.1-11.el8_10
if sha512sum --quiet -c sources >/dev/null 2>&1; then echo "Quellen bereits vorhanden."; exit 0; fi
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
dnf download --source --enablerepo=rhel-8-for-x86_64-appstream-source-rpms \
    --destdir "$tmp" "$NVR"
( cd "$tmp" && rpm2cpio "$NVR".src.rpm | cpio -idm --quiet '*.tar.xz' '*.tar.bz2' )
mv "$tmp"/*.tar.* .
sha512sum -c sources
