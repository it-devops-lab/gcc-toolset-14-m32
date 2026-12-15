# gcc-toolset-14 mit 32-bit-libstdc++ (RHEL 8.10)

Rebuild von Red Hats `gcc-toolset-14-gcc-14.2.1-11.el8_10` mit einem zusätzlichen
Unterpaket **`gcc-toolset-14-libstdc++-devel-32bit`**, damit `g++ -m32` aus dem
Toolset linken kann.

## Hintergrund

In `gcc-toolset-14-gcc-c++.x86_64` sind die 32-bit-Bibliotheken nur Symlinks:

```
/opt/rh/gcc-toolset-14/root/usr/lib/gcc/x86_64-redhat-linux/14/32/libstdc++.a
    -> ../../../i686-redhat-linux/14/libstdc++.a
.../32/libstdc++_nonshared.a -> ../../../i686-redhat-linux/14/libstdc++_nonshared.a
.../32/libstdc++fs.a         -> ../../../i686-redhat-linux/14/libstdc++fs.a
```

Bei Red Hat kommen die Ziele aus einem separaten i686-Build desselben SRPMs.
Einen i686-Buildroot gibt es für RHEL 8 aber nicht. Der x86_64-Build kompiliert
die 32-bit-libstdc++ (Multilib) ohnehin mit, die Archive werden nur verworfen.
Beide Varianten bauen mit derselben Ziel-Architektur (`--with-arch=x86-64` bzw.
`--with-arch_32=x86-64`).

Das neue Unterpaket übernimmt diese Archive aus dem Multilib-Build und legt sie
genau an den Pfad, auf den die Symlinks zeigen.

| Datei | Inhalt |
|---|---|
| `.../i686-redhat-linux/14/libstdc++.a` | statische libstdc++ (32 bit) |
| `.../i686-redhat-linux/14/libstdc++fs.a` | `std::filesystem` (Altlast) |
| `.../i686-redhat-linux/14/libstdc++_nonshared.a` | Symbole, die in der System-libstdc++ (GCC 8) fehlen |
| `.../i686-redhat-linux/14/libstdc++.so` | Linker-Script |

Das Paket zieht `libstdc++.i686` und `glibc-devel.i686` nach. Zur Laufzeit
nutzen 32-bit-Programme, wie beim Original-Toolset, die System-
`/usr/lib/libstdc++.so.6`. Auf Zielsystemen muss also `libstdc++.i686`
installiert sein, oder man linkt mit `-static-libstdc++`.

Das Paket stellt `gcc-toolset-14-libstdc++-devel(x86-32)` bereit und
kollidiert mit Red Hats `gcc-toolset-14-libstdc++-devel.i686`, weil beide
dieselben Dateien enthalten.

## Änderungen gegenüber Red Hat

Alle Änderungen stecken in `gcc.spec`. Der erste Commit ist der unveränderte
Import, daher zeigt `git diff HEAD~1 -- gcc.spec` genau die Abweichungen:

- neues Unterpaket `gcc-toolset-14-libstdc++-devel-32bit` (x86_64)
- Build-Schalter `--without docs`, `--without nvptx`, `--without m32_libstdcxx`
- Release `11.el8_10.1`

## Bauen

Voraussetzungen: RHEL 8.10 x86_64 mit aktiver Subscription, `mock`, Benutzer
in der Gruppe `mock`, ca. **30 GB** frei unter `/var/lib/mock`.

```bash
scripts/build.sh                      # ohne libstdc++-docs und offload-nvptx (Standard)
scripts/build.sh --with docs --with nvptx   # vollständig, braucht deutlich mehr Platz
scripts/test-m32.sh                   # Test in einer frischen chroot
```

- `scripts/fetch-sources.sh` holt die Quell-Tarballs aus dem RHEL-SRPM und
  prüft sie gegen `sources`. `build.sh` ruft es automatisch auf.
- Die Ergebnisse landen in `results/rpm/`.
- Dauer: etwa 1:45 h auf 4 Kernen (profilgesteuerter Bootstrap + libgccjit),
  ohne Testsuite (`--nocheck`).

## Installation

```bash
sudo dnf install results/rpm/gcc-toolset-14-{gcc,gcc-c++,libstdc++-devel,libstdc++-devel-32bit}-14.2.1-11.el8_10.1.x86_64.rpm
scl enable gcc-toolset-14 -- g++ -std=c++20 -m32 foo.cpp
```

Erwartete Ausgabe von `scripts/test-m32.sh`:

```
== g++ -m32
ELF 32-bit LSB executable, Intel 80386
sizeof(void*)=4 gcc=14.2 squares: 1 4 9 16 25
cwd exists: 1
== g++ -m64
ELF 64-bit LSB executable, x86-64
sizeof(void*)=8 gcc=14.2 squares: 1 4 9 16 25
cwd exists: 1
== g++ -m32 -static-libstdc++
ELF 32-bit LSB executable, Intel 80386
sizeof(void*)=4 gcc=14.2 squares: 1 4 9 16 25
cwd exists: 1
```
