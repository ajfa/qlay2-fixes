#!/bin/sh
# Builds qlay2.exe with MSYS2 (MINGW32 toolchain: pacman -S mingw-w64-i686-gcc).
# Run from an MSYS2 shell in the source directory. Output goes to build/.
set -e
PATH="${MINGW_PREFIX:-/mingw32}/bin:$PATH"
mkdir -p build
windres qlayw.rc -O coff -o build/qlayw_res.o
gcc -std=gnu89 -O2 -w -fcommon -DWIN32 -DNDEBUG -D_WINDOWS -mwindows -o build/qlay2.exe \
    cfg-win.c debug.c exe68k.c getopt.c keybuf.c main.c \
    op68k0.c op68k1.c op68k2.c op68k3.c op68k4.c op68k5.c op68k6.c op68k7.c \
    op68k8.c op68k9.c op68kA.c op68kB.c op68kC.c op68kD.c op68kdefs.c op68kE.c op68kF.c \
    op68kstbl.c op68ktbl.c os.c qldisk.c qlio.c qlmem.c qlvers.c readcpu.c \
    ser-win.c spc-win.c winmain.c \
    build/qlayw_res.o -lgdi32 -lcomdlg32 -lwinmm -lshell32 -lddraw
echo "built build/qlay2.exe"
