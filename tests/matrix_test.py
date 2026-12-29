#!/usr/bin/env python3
"""Run the tests with every combination of C64 / C128 (in C64 mode), 1541 / 1541-II / 1571 and
original / JiffyDOS ROMs in VICE and print a table.

  --jiffy DIR  JiffyDOS ROMs: c64.bin, 1541.bin (16 KB), 1541ii.bin, 1571.bin, 1571-505.bin,
               1571-600.bin, 1571cr.bin (copyrighted, not part of this project)
  --c128 DIR   data folder for x128 (used as XDG_DATA_HOME): DIR/vice with C64, C128, DRIVES.
               The C128 needs a KERNAL with the Z80 BIOS; its BASIC ROMs may be dummies.
  --publish G64, --boot G64
               geoPublish and an installed GEOS 2.0 system disk for original_test.py (only read);
               default: the files in testdata/lokal/. Missing files are reported, not counted as passed
"""
import argparse
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

VICE = Path.home() / '.local/share/vice'
LOCAL = Path(__file__).resolve().parents[1] / 'testdata/lokal'
DRIVES = [('1541', 'GAP_DOS', 'dos1541-325302-01+901229-05.bin', '1541.bin'),
          ('1541-II', 'GAP_DOS2', 'dos1541ii-251968-03.bin', '1541ii.bin'),
          ('1571', 'GAP_DOS71', 'dos1571-310654-05.bin', '1571.bin')]
TRACKS = (1, 14, 17, 18, 21, 25, 28, 31, 35)
FULL = [*[['vice_test.py', '-n', '2', '--seed', str(3000 + t), '--track', str(t)] for t in TRACKS],
        *[['vice_test.py', '-n', '1', '--same', '--track', t] for t in ('14', '21')],
        *[['vice_test.py', '-n', '1', '--track', t, '--link', sign + v] for t, v in
          (('14', '1'), ('21', '1.25'), ('28', '1.25'), ('33', '2')) for sign in ('', '-')],
        *[['g64_test.py', f'--track={t}'] for t in (14, 21, 28, 33)],
        *[['g64_test.py', f'--track={t}', '--rpm', r] for t in (14, 21) for r in ('29600', '30400')],
        *[['g64_test.py', f'--track={t}', '--case', c] for t in (14, 21) for c in ('readonly', 'plaingaps', 'spoil')],
        ['g64_test.py', '--track=14', '--case', 'badspeed', '--rpm', '32000'],
        *[['dialog_test.py', c] for c in ('source', 'nodisk', 'stop', 'retry')],
        ['dos_read_test.py', '14'], ['dos_read_test.py', '21'], ['batch_test.py', '--limit', '300'], ['batch_test.py', '--limit', '300', '--list', '14,18,21,33'],
        *[['lader_test.py', '--tracks', t] for t in ('17-18', '24-25', '30-31')]]
SHORT = [*[['vice_test.py', '-n', '2', '--seed', str(3200 + t), '--track', str(t)] for t in (14, 21, 28, 33)],
         ['g64_test.py', '--track=14'], ['g64_test.py', '--track=21'], ['dialog_test.py', 'retry'], ['batch_test.py', '--limit', '300'],
        *[['lader_test.py', '--tracks', t] for t in ('17-18', '24-25', '30-31')]]


def cells(jiffy, c128):
    """number -> (name, environment, tests)"""
    r, n = {}, 0

    def add(name, tests, emu, kernal, var, dos, **more):
        nonlocal n
        n += 1
        env = {'GAP_KERNAL': str(kernal), var: str(dos), **more}
        if emu == 'C128':
            env.update(GAP_EMU='x128', XDG_DATA_HOME=str(c128 / kernal.stem))
        r[n] = name, env, tests
    kernals = [('Orig', VICE / 'C64/kernal-901227-03.bin'), ('JD', jiffy / 'c64.bin')]
    for emu in ('C64', 'C128'):
        for kn, kernal in kernals:
            for dn, var, orig, jd in DRIVES:
                for rn, dos in (('Orig', VICE / 'DRIVES' / orig), ('JD', jiffy / jd)):
                    add(f'{emu} {kn} + {dn} {rn}', FULL, emu, kernal, var, dos)
    for emu in ('C64', 'C128'):
        o71 = VICE / 'DRIVES' / DRIVES[2][2]
        add(f'{emu} Orig + 1571 Orig, 2 MHz', SHORT, emu, kernals[0][1], 'GAP_DOS71', o71, GAP_MODE71='1')
        add(f'{emu} JD + 1571 JD, 2 MHz', SHORT, emu, kernals[1][1], 'GAP_DOS71', jiffy / '1571.bin', GAP_MODE71='1')
        add(f'{emu} JD + 1571 JD 5.05', SHORT, emu, kernals[1][1], 'GAP_DOS71', jiffy / '1571-505.bin')
        add(f'{emu} JD + 1571 JD 6.0', SHORT, emu, kernals[1][1], 'GAP_DOS71', jiffy / '1571-600.bin')
    add('C128 Orig + 1571CR Orig', SHORT, 'C128', kernals[0][1], 'GAP_DOS71CR', VICE / 'DRIVES/dos1571cr-318047-01.bin')
    add('C128 JD + 1571CR JD', SHORT, 'C128', kernals[1][1], 'GAP_DOS71CR', jiffy / '1571cr.bin')
    return r


def rom_check():
    """Child process: do KERNAL and DOS in the emulated machines equal the given files?"""
    import vice_test as vt
    e, port = os.environ, vt.free_port()
    p = subprocess.Popen(['xvfb-run', '-a', '-s', '-screen 0 1024x768x24', *vt.emulator(), '-pal', '-warp',
                          '-sounddev', 'dummy', '-drive8truedrive', '+virtualdev8', '-binarymonitor',
                          '-binarymonitoraddress', f'ip4://127.0.0.1:{port}'],
                         env={k: v for k, v in e.items() if k != 'WAYLAND_DISPLAY'},
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    try:
        m = vt.Monitor(port); m.sock.settimeout(15); m.resume(); time.sleep(2)
        kernal, dos = bytes(m.mem_get(0xE000, 0xFFFF)), bytes(m.mem_get(0xC000, 0xFFFF, 1))
        low = bytes(m.mem_get(0x8000, 0xBFFF, 1))
        m.quit()
    finally:
        time.sleep(0.5)
        if p.poll() is None:
            os.killpg(p.pid, signal.SIGTERM)
    want = Path(next(e[v] for v in ('GAP_DOS2', 'GAP_DOS71', 'GAP_DOS71CR', 'GAP_DOS') if e.get(v))).read_bytes()
    ok = kernal == Path(e['GAP_KERNAL']).read_bytes() and dos == want[-0x4000:] and \
        (len(want) != 0x8000 or low == want[:0x4000])
    print('OK roms' if ok else 'FEHLER roms')
    sys.exit(not ok)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--jiffy', type=Path, required=True)
    ap.add_argument('--c128', type=Path, required=True)
    ap.add_argument('--publish', type=Path, default=LOCAL / 'geopublish_d1.g64')
    ap.add_argument('--boot', type=Path, default=LOCAL / 'geos64_v2.0_system_installiert.g64')
    ap.add_argument('--cells', help='numbers like 1-6,17 (default: all)')
    ap.add_argument('--jobs', type=int, default=8)
    ap.add_argument('--log', type=Path, required=True, help='folder for the output of every call')
    o = ap.parse_args()
    tmp = tempfile.TemporaryDirectory(prefix='gapc128-')
    todo = cells(o.jiffy.resolve(), Path(tmp.name))
    for _, env, _ in todo.values():                # one x128 data folder per C64 KERNAL
        if 'XDG_DATA_HOME' in env and not Path(env['XDG_DATA_HOME']).exists():
            shutil.copytree(o.c128, env['XDG_DATA_HOME'])
            shutil.copyfile(env['GAP_KERNAL'], Path(env['XDG_DATA_HOME']) / 'vice/C128/kernal64-901227-03.bin')
    if o.cells:
        want = set()
        for part in o.cells.split(','):
            a, _, b = part.partition('-')
            want |= set(range(int(a), int(b or a) + 1))
        todo = {k: v for k, v in todo.items() if k in want}
    real = [['original_test.py', k, str(d.resolve()), '--keep', '{keep}']
            for k, d in (('publish', o.publish), ('boot', o.boot)) if d.exists()]
    for d in (o.publish, o.boot):
        if not d.exists():
            print(f'UEBERSPRUNGEN: {d} fehlt, siehe testdata/README.md')
    todo = {n: (name, env, real + tests) for n, (name, env, tests) in todo.items()}
    o.log.mkdir(parents=True, exist_ok=True)
    here = Path(__file__).resolve().parent

    def go(job):
        n, env, args = job
        args = [str(o.log.resolve() / f'{n:02d}_disks') if x == '{keep}' else x for x in args]
        try:
            p = subprocess.run([sys.executable, '-B', *args], cwd=here, env={**os.environ, **env},
                               capture_output=True, text=True, timeout=400)
            rc, out = p.returncode, p.stdout + p.stderr
        except subprocess.TimeoutExpired as x:
            rc, out = 99, f'timeout\n{x.stdout}'
        (o.log / (f'{n:02d}_' + re.sub(r'\W+', '_', ' '.join(Path(a).name for a in args)))).write_text(out)
        return n, args, rc
    jobs = [(n, env, a) for n, (_, env, tests) in todo.items() for a in [['matrix_test.py', '--rom-check'], *tests]]
    bad = {n: [] for n in todo}
    with ThreadPoolExecutor(o.jobs) as ex:
        for n, args, rc in ex.map(go, jobs):
            if rc:
                bad[n].append(' '.join(Path(a).name for a in args))
    for n, (name, _, tests) in todo.items():
        print(f'{n:2d} {name:32s} {len(tests) + 1 - len(bad[n])}/{len(tests) + 1}', *bad[n], sep='  ', flush=True)
    print(sum(not b for b in bad.values()), 'von', len(todo), 'Feldern fehlerfrei')
    sys.exit(any(bad.values()))


if __name__ == '__main__':
    rom_check() if '--rom-check' in sys.argv else main()
