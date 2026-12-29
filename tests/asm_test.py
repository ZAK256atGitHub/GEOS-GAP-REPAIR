#!/usr/bin/env python3
"""Prueft asm/ ohne VICE: Die Dateien gehoeren zum aktuellen src/, und 64tass macht daraus Byte fuer Byte dasselbe PRG.

Aufruf: asm_test.py [--asm ORDNER] [--tass PROGRAMM]. Ohne 64tass endet der Test mit Code 77 (uebersprungen)."""
import sys, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'src'))
import argparse, shutil, subprocess, tempfile
from pathlib import Path
import build, listing

p = argparse.ArgumentParser()
p.add_argument('--asm', type=Path, default=listing.FOLDER)
p.add_argument('--tass', default='64tass')
o = p.parse_args()
texts, prg = listing.files()
bad = 0


def result(name, ok, more=''):
    global bad
    bad += not ok
    print('ok    ' if ok else 'FEHLER', name, more)


have = {f.name: f.read_bytes() for f in o.asm.glob('*.asm')}
old = sorted(n for n in have.keys() | texts.keys() if have.get(n) != texts.get(n, '').encode())
result('asm/ passt zu src/', not old, f'{", ".join(old)}: python3 src/build.py --asm' if old else '')
if not shutil.which(o.tass):
    print('64tass fehlt, Vergleich mit dem PRG uebersprungen'); sys.exit(1 if bad else 77)
with tempfile.TemporaryDirectory() as tmp:
    for name, want in ((listing.MAIN, prg), ('floppy-pruefung.asm', build.CHECK.to_bytes(2, 'little') + build.drive_check(21)[0])):
        out = Path(tmp) / 'out.prg'
        out.unlink(missing_ok=True)
        r = subprocess.run([o.tass, '-C', '-q', '-o', str(out), str(o.asm / name)], capture_output=True, text=True)
        got = out.read_bytes() if out.exists() else b''
        first = next((i for i in range(max(len(got), len(want))) if got[i:i + 1] != want[i:i + 1]), None)
        result(f'{name}: {len(want)} Byte gleich', not r.returncode and first is None,
               r.stderr[:2000] if r.returncode else f'erster Unterschied bei {first}, Laenge {len(got)}' if first is not None else '')
sys.exit(bool(bad))
