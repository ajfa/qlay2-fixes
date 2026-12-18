# QLAY2 fixes

Fixes and additions to QLAY2 0.95, the Windows Sinclair QL emulator by
Jimmy Montesinos and Raphael Zhou, a port of QLAY by Jan Venema.

The first commit is the QLAY2 source as it was distributed. The second
commit holds every change, so `git show HEAD~1..` (or the diff between
the two) is the whole patch. All new options are off by default: an
existing `QLAY2.INI` behaves as before, except for the microdrive FORMAT
fix, which is always on.

## Microdrive FORMAT works again

`FORMAT mdv1_name` always ended with `format failed`, with any ROM and any
speed, and left the cartridge unreadable. Two problems:

- **All ROMs.** QLAY2 skips the 8-byte preamble of a sector block when the
  ROM sends `(02 02)` to the ZX8302. The normal sector read sends it after
  the 4 block-header bytes, but the FORMAT verify pass sends one at gap
  sync and then compares the whole block against what it wrote. QLAY2 also
  skipped there, every block came back 8 bytes off and every sector was
  bad. The skip is now armed only at byte `0x2c`, after the block header.
- **Minerva.** Its FORMAT (`md/formt.asm` in the Minerva source) requires
  sectors 254 and 255 to have been overwritten by the end of the pass, and
  fails if every sector is good: "the splice hasn't been seen". QLAY2's
  tape is exactly 255 frames with no splice. While a cartridge is being
  formatted (a write with no read since the motor started) the loop is now
  254 frames, with a splice half a turn after the starting point that keeps
  nothing written to it. Normal reading and the `.MDV` file layout do not
  change.

Tested on copies of real setups, then `SAVE`, `NEW`, `LOAD`, `LIST` and
`DIR` on the new cartridge:

| ROM | Before | After (example) |
|---|---|---|
| QL PM | `format failed` | `252/253 sectors` |
| Minerva 1.98 | `format failed` | `250/253 sectors` |
| JS + CST Thor 4.00 | `format failed` | `252/253 sectors` |

Existing cartridges read as before.

## Mouse as a joystick-port QL mouse

QLAY2 emulates the QIMI mouse. Many 1980s QL desktops instead read the
cursor keys and SPACE, the way the early QL mice plugged into the
joystick port worked. With `-K` the Windows mouse drives those keys:
moving it presses the cursor keys, the left button is SPACE and the right
button is ENTER.

- **J.A.M. 2.7** polls the keyboard all the time and toggles a mark while
  SPACE is down, so a click must be one short pulse (`-P 1`).
- **Eidersoft ICE 1.12** reads the keyboard once per 50 Hz frame, so each
  key press must last a whole frame (`-Q` = one frame of instructions).
  ICE times a double click by counting IPC keyrow calls, not by time, and
  QLAY2 answers those calls instantly, so no human double click was ever
  fast enough. With `-B` the right button becomes a double click: the next
  keyrow reads answer SPACE down, up, down.

## GST 68K/OS

- IPC command 0 (init) has no reply. QLAY2 kept the IPC waiting for reply
  reads after it, and 68K/OS, which sends it at boot, had no keyboard.
- `-E`: the hardware clock counts from 1 January 1983, as 68K/OS expects,
  instead of 1961. Without it the date shows 22 years ahead.
- `-X`: continuous-tape microdrives. 68K/OS writes its own record format
  (1 KB blocks), not the QDOS sectors QLAY2 models. With `-X 1` each drive
  is a loop of byte cells and gaps; what is written between gaps is kept
  as written. 68K/OS can then FORMAT a cartridge, write files and read them
  back. The image file (named in `-l mdvN@file`) starts with `QLAYMDX1`; a
  missing or all-zero file is a blank tape, and a QDOS `.MDV` with data is
  left untouched. `-X 2` also logs each record to `QLAY2.LOG`.
- `-R file` feeds SER1 receive from a file.

## CST Thor

`-Z` emulates the Thor battery clock, an MC146818-style RTC reached at
`$FFC0` (register) and `$FF80` (data). The Thor ROM uses short absolute
addresses, which the 68000 sign-extends to `$FFFFC0` and `$FFFF80`. The
other I/O in that page (the keyboard UART) reads as idle. With `-Z`, the JS
ROM and the CST Thor ROM 4.00 in the ROM port, QLAY2 boots to the Thor
banner and BASIC, and `DATE$` gives the Windows date.

## New options

| Option | Meaning |
|---|---|
| `-K n` | Mouse drives cursor keys, SPACE and ENTER; one key tick per `n` host pixels |
| `-Y n` | Vertical step for `-K` (default: same as `-K`) |
| `-Q n` | Length of a `-K` key tick, in 68000 instructions (default 4000) |
| `-U n` | Movement kept per axis, in ticks (default 6) |
| `-P n` | A click is a SPACE or ENTER pulse of `n` ticks (default 1) |
| `-B n` | Right button is a double SPACE, `n` keyrow reads per phase |
| `-N` | Start without the configuration dialog |
| `-E` | Clock epoch 1983 (68K/OS) |
| `-X n` | Continuous-tape microdrives; 2 also logs them |
| `-Z` | CST Thor battery clock and idle I/O page |
| `-R file` | SER1 receives the bytes of `file` |
| `-T n` | Debug: log the PC at each 50 Hz frame for `n` frames |

With `-K`, every mouse button message and every SPACE or ENTER pulse is
also written to `QLAY2.LOG`.

Settings used in testing, with `-f 100000`:

```
J.A.M.:   -K 3 -Q 5000 -P 1
ICE:      -K 2 -Y 1 -Q 2000000 -U 30 -P 1 -B 4
68K/OS:   -E -X 1
CST Thor: -r JS.rom -c 0000c000@cst_thor_400.rom -Z
```

## Building

With MSYS2 and its 32-bit MinGW toolchain (`pacman -S
mingw-w64-i686-gcc`), from an MSYS2 shell in this directory:

```
sh build.sh
```

The result is `build/qlay2.exe`. The original Visual C++ 6 project files
(`qlay2.dsp`, `QLAY2.dsw`) are kept but were not used.

## License

GNU General Public License version 2, the license of QLAY2. See
`LICENSE`, and `NOTICE.md` for the QLAY permission notice and the
third-party material that is not included (no ROMs are needed to build).

## AI assistance

Written with Claude Opus 5.5 (model claude-opus-5-5, Anthropic) through
Claude Code.
