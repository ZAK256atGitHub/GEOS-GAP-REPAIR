# GEOS GAP REPAIR

**English** | [Deutsch](README.de.md)

**Repairs copies of GEOS disks on a real C64, with a stock 1541 and the normal serial cable.** Version 0.96.

> **Made with AI:** The program and its documentation were created with the help of AI (Claude Opus 5.6 by Anthropic).

![The program while repairing track 21](docs/bilder/lauf.png)

GEOS checks the gaps between the sectors of a disk track. Ordinary copy programs only transfer the sector data, so the gaps of a copy are wrong and GEOS refuses to start. GEOS GAP REPAIR reads the sectors of a track and writes the whole track again with the right gaps, in a single pass: the write head is switched on once and off once. The drive has too little memory for a whole track, so the C64 sends the data while the disk is turning.

- Repairs any of the 35 tracks: track 21 (GEOS 2.0 system disk), all tracks, or your own selection
- Normal 1541 format, no hardware modification, no parallel cable
- Tests the drive and adjusts the transfer timing before it writes
- Checks every track afterwards: gaps by the GEOS rule, data byte by byte
- The program itself speaks German only for now

## Before you start

> **Never use the original disk. The program overwrites the selected tracks of the disk in the drive.** Work on a copy that you can make again.

**State of testing:** V0.96 has been tested only in the emulator VICE. On real hardware, the prototype V0.04 is confirmed (C64 with 1541, all four speed zones). Two devices did not work with earlier versions, and the cause is unknown: a C128DCR with JiffyDOS and a 1541 with MeGALoDOS. Reports from real hardware are very welcome, please use the issue template "Hardware-Testbericht" (English is fine).

| You need | |
|---|---|
| Computer | PAL C64, or PAL C128 in C64 mode. NTSC does not work, the program stops before writing |
| Drive | 1541, 1541-II or 1571 as device 8, no other devices on the serial bus |
| Disk | a copy, not write-protected |

## Quick start

1. Download the program from the [releases](https://github.com/ZAK256atGitHub/GEOS-GAP-REPAIR/releases) (D64 or PRG), or build it (see below).
2. `LOAD"GEOS GAP REPAIR",8` and `RUN`
3. Press **F1** (track 21), **F3** (all tracks, about 15 minutes) or **F5** (choose tracks). The program tests the drive.
4. **Take out the program disk and insert the copy**, then press **RETURN**. The screen goes dark for a moment while the C64 calibrates and writes. This is intended.
5. `Fertig` and `1 Spur repariert` mean that the track was written and checked.

| Message | Meaning |
|---|---|
| `Laufwerk antwortet nicht` | Drive does not respond. Switch it off and on **before** pressing RETURN |
| `Laufwerkstakt nicht 1 MHz` | Drive runs at the wrong speed, for example because of a speeder |
| `Übertragung zu unsicher` | No safe transfer timing found, nothing was written to this track |
| `Spur nicht lesbar` | No disk or drive |
| `Nichts geschrieben` | Write protection, or track 18 is unreadable |
| `Spur ist unvollständig`, `Lücken falsch`, `Daten stimmen nicht` | Writing failed. **Leave the C64 on and press RETURN**, the data is still in memory |

A copy of a repaired disk needs to be repaired again. D64 images cannot store gaps at all.

## Build

Python 3.11 or later is enough, there are no other packages:

```bash
python3 src/build.py          # dist/geos-gap-repair.prg
python3 src/build.py --d64    # also a disk image
python3 src/build.py --asm    # also the assembler source in asm/
```

**Looking for the assembler source?** The 6502 code is written in Python ([src/](src/)), because the cycle-exact loops are calculated. The same program as readable source for 64tass is in [asm/](asm/); it assembles to exactly the same PRG.

The tests run in VICE 3.9 on Linux, for example `python3 tests/vice_test.py -n 3 --track 21`. All of them are listed in [TECHNIK.md](docs/TECHNIK.md#18-tests).

## Documentation (German)

| | |
|---|---|
| [HANDBUCH.md](docs/HANDBUCH.md) | Manual, with a simple explanation of how it works |
| [TECHNIK.md](docs/TECHNIK.md) | All technical details |
| [ENTWICKLUNG.md](docs/ENTWICKLUNG.md) | How the program came about: problems, solutions, dead ends |
| [TESTERGEBNISSE.md](docs/TESTERGEBNISSE.md) | Test results of all versions |
| [OFFENE_PUNKTE.md](docs/OFFENE_PUNKTE.md) | Open points on the way to V1.0 |
| [animation.html](docs/animation.html) | Interactive animation, download and open it in a browser |

## License

[MIT](LICENSE) for the project's own code and texts. GEOS, geoPublish, JiffyDOS and all ROMs belong to their owners and are not included, see [NOTICE.md](NOTICE.md). This project is not connected with them. It is meant for copies of disks you own.

The program and its documentation were created with the help of AI: Claude Opus 5.6 by Anthropic.
