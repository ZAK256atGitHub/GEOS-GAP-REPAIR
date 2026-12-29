#!/usr/bin/env python3
"""Eine Spur in VICE bearbeiten wie ein Anwender: RUN, F1 oder F5, RETURN. Danach vergleichen.
Das Programm kennt nur eine Diskette. Der Test wechselt sie trotzdem zwischen Lesen und Schreiben (Hold), damit
sicher ist, dass die Daten wirklich neu geschrieben wurden."""
import sys, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'src'))
import argparse, os, random, shutil, signal, socket, struct, subprocess, sys, tempfile, time
from pathlib import Path
import build
from monitor import Monitor, free_port

SPT = [21] * 17 + [19] * 7 + [18] * 6 + [17] * 5


def size(track):
    return SPT[track - 1] * 256


def pos(track):
    return sum(SPT[:track - 1]) * 256


class Hold:
    """Haelt den C64 an einer Marke des Programms fest (Sprung auf sich selbst), bis release() den Befehl zurueckschreibt."""
    def __init__(self, m, label):
        if not build.LABELS:                       # noch nichts gebaut
            build.c64_program()
        self.m, self.pc = m, build.LABELS[label]
        self.old = m.mem_get(self.pc, self.pc + 2)
        m.mem_set(self.pc, bytes([0x4C, self.pc & 255, self.pc >> 8])); m.resume()

    def reached(self):
        pc = int.from_bytes(self.m.call(0x31, b'\0')[4:6], 'little'); self.m.resume()
        return pc == self.pc

    def release(self):
        self.m.mem_set(self.pc, bytes(self.old)); self.m.resume()


def gate_cycles(m, track, start):
    """Let the drive run from head on to head off; time in drive cycles from
    VIA 1 timer 1, started here (modulo 65536, the rest is known from the track layout). Fails unless there is exactly one on and one off."""
    info = next(z for z in build.c64_program()[1]['zones'] if z['zone'] is build.zone_of(track))
    points = [info['gate_on'], info['labels']['gate_off']]
    for pc in points:                              # exec checkpoints in the drive
        m.call(0x12, struct.pack('<HHBBBBB', pc, pc, 1, 1, 4, 0, 1))
    start()
    seen, times = [], []
    m.sock.settimeout(60)
    while len(seen) < 2 or seen[-1] != 1:
        m.resume()
        while m._read_response()[0] != 0x62:       # stopped event
            pass
        if not times:
            m.mem_set(0x1804, b'\xff\xff', 1)     # start the timer with its longest period
        lo, hi = m.mem_get(0x1804, 0x1805, 1)
        pc = int.from_bytes(m.call(0x31, b'\1')[4:6], 'little')
        seen.append(0 if build.BOOT <= pc < 0x800 else 1)   # VICE meldet den PC etwas spaeter
        times.append(hi * 256 + lo)
    m.resume()
    assert seen == [0, 1], seen
    return 'einmal ein, einmal aus'


def attach(port, disk):
    """Change the disk through the text monitor (the binary one cannot). Returns the connection:
    it must stay open, VICE blocks the binary monitor once it is closed."""
    s = socket.create_connection(('127.0.0.1', port), 5)
    s.settimeout(5)
    for line in ('', f'attach "{disk}" 8'):
        s.sendall(line.encode() + b'\n')
        t = b''
        while b'(C:$' not in t:
            t += s.recv(4096)
        assert b'Failed' not in t, t
        time.sleep(0.2)
    s.sendall(b'x\n'); time.sleep(0.2)
    return s


def emulator():
    """Emulator, drive type and ROMs for VICE from the environment. Without variables: C64 and
    1541 with the original ROMs.
    GAP_EMU=x128: C128 in C64 mode (needs C128 ROMs, see matrix_test.py). GAP_KERNAL: C64 KERNAL, only
    for the C64: VICE 3.9 ignores -kernal64, matrix_test.py puts the file into the data folder instead.
    One of GAP_DOS (1541, 16 KB), GAP_DOS2 (1541-II), GAP_DOS71 (1571), GAP_DOS71CR (1571CR, x128 only)."""
    e = os.environ
    c128 = e.get('GAP_EMU') == 'x128'
    args = ['x128', '-default', '-go64', '-40col'] if c128 else ['x64sc', '-default']
    if e.get('GAP_KERNAL') and not c128:
        args += ['-kernal', e['GAP_KERNAL']]
    for var, kind, option in (('GAP_DOS2', '1542', '-dos1541II'), ('GAP_DOS71', '1571', '-dos1571'),
                              ('GAP_DOS71CR', '1573', '-dos1571cr'), ('GAP_DOS', '1541', '-dos1541')):
        if e.get(var):
            return args + ['-drive8type', kind, option, e[var]]
    return args + ['-drive8type', '1541']


def prepare(m):
    """GAP_MODE71=1: put the 1571 into its own mode (2 MHz), as a C128 does before GO64."""
    if os.environ.get('GAP_MODE71'):
        m.feed('OPEN15,8,15,"U0>M1":CLOSE15\r'); m.resume(); time.sleep(1)
        assert m.mem_get(0x1801, 0x1801, 1)[0] & 0x20, 'drive is not at 2 MHz'
        m.resume()


def screen(m):
    box = dict(zip((0x40, 0x5D, 0x70, 0x72, 0x6E, 0x6B, 0x5B, 0x73, 0x6D, 0x71, 0x7D, 0x7A), '─│┌┬┐├┼┤└┴┘✓')) | {27: '[', 29: ']', 30: '^'}
    t = ''.join(chr(c + 96) if 0 < c < 27 else chr(c) if 32 <= c < 64 or 65 <= c < 91 else box.get(c, '.') for c in m.mem_get(0x0400, 0x07E7))
    return '\n'.join(filter(None, (t[i:i + 40].rstrip() for i in range(0, 1000, 40))))


def lage(m):
    """(gewaehlte Lage, Zahl der guten Lagen) des Abgleichs, None wenn er nichts angezeigt hat"""
    text = screen(m)
    a, n = m.mem_get(build.LAGE, build.GUTE)
    row = text.split('\n')
    if '│Lage-4' in text and 'Verbindung' in text:                # waehrend des Laufs
        assert ('Verbindung gut ' if n >= 3 else 'Verbindung knapp') in text, (a, n)
        i = next(i for i, z in enumerate(row) if z.startswith('│Lage-4'))
        marks = [row[i + 1][4 + 4 * k:7 + 4 * k].strip() for k in range(9)]; left, right = row[i][4 + 4 * a], row[i][7 + 4 * a]
    elif '├Abgleich─' in text:                                    # Tabelle am Ende, letzte gemessene Zone
        z = next((z for z in reversed(row) if z.startswith('│Zone') and '[' in z), None)
        if z is None:
            return None
        assert z[33:39].strip() == ('gut' if n >= 3 else 'knapp'), z
        marks = [z[7 + 3 * k].replace('✓', 'gut') for k in range(9)]; left, right = z[6 + 3 * a], z[8 + 3 * a]
    else:
        return None
    good = [x == 'gut' for x in marks]
    assert all(x in ('gut', 'x') for x in marks) and left == '[' and right == ']' and good[a] and sum(good) >= n, text
    return a - build.SHIFTS, n


def vice(prg, source, target=None, rpm=None, gate=False, spoil=False, readonly=False, verbose=False, shot=None, track=13, tries=3):
    """Whole run of the program. target: disk to put in between reading and writing, None = same disk. spoil: change the data in memory after
    the GCR conversion: correct track, but the final comparison must fail. rpm: only for a G64 whose track length fits the speed, because VICE
    maps every written byte to one byte of the image (see g64_test.py)."""
    port, text = free_port(), free_port()
    env = {k: v for k, v in os.environ.items() if k != 'WAYLAND_DISPLAY'}
    cmd = ['xvfb-run', '-a', '-s', '-screen 0 1024x768x24', *emulator(), '-pal', '-warp',
           '-sounddev', 'dummy', '-drive8truedrive', '+virtualdev8', '-8', str(source),
           '-remotemonitor', '-remotemonitoraddress', f'ip4://127.0.0.1:{text}',
           '-binarymonitor', '-binarymonitoraddress', f'ip4://127.0.0.1:{port}']
    if rpm:
        cmd += ['-drive8rpm', str(rpm), '-drive8wobbleamplitude', '0']
    if readonly:
        cmd += ['-attach8ro']
    if shot:
        cmd += ['-exitscreenshot', str(shot)]
    p = subprocess.Popen(cmd, env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                         start_new_session=True)
    r = dict(status=0, ms=None, gate=None, read=b'')
    try:
        m = Monitor(port, alive=lambda: p.poll() is None)
        m.sock.settimeout(15)

        def peek(a, b):
            d = m.mem_get(a, b); m.resume(); return d

        def wait_for(*stages, limit=90):
            end = time.monotonic() + limit
            while time.monotonic() < end:
                time.sleep(0.2)
                st, sg = peek(build.STATUS, build.STATUS)[0], peek(build.STAGE, build.STAGE)[0]
                if st or sg in stages:
                    return st
            raise TimeoutError(f'stage {stages}:\n' + screen(m))
        m.resume(); time.sleep(1.5)
        prepare(m)
        m.mem_set(0x0801, prg); m.mem_set(0x2D, (0x0801 + len(prg)).to_bytes(2, 'little') * 3)
        m.mem_set(build.STATUS, b'\0'); m.mem_set(build.STAGE, b'\0')
        m.resume(); m.feed('RUN\r'); m.resume()
        def go(k, stage):
            m.mem_set(build.STAGE, b'\0'); m.resume(); m.feed(k); m.resume(); wait_for(stage)
        wait_for(build.S_MENU); m.mem_set(build.VERS, bytes([tries])); m.resume()
        if track == build.TRACK:
            go('\x85', build.S_BATCH)                               # F1
        else:
            go('\x87', build.S_RANGE); m.mem_set(build.SEL, bytes(t == track for t in range(1, 36))); go('  \r', build.S_BATCH)
        assert '\n1 Spur, etwa 1 min' in screen(m), screen(m)
        hold = Hold(m, 'dowrite'); m.feed('\r'); m.resume()          # gelesen und umgewandelt, noch nichts geschrieben
        end = time.monotonic() + 90
        while True:
            time.sleep(0.1)
            st = peek(build.STATUS, build.STATUS)[0]
            if st or hold.reached():
                break
            assert time.monotonic() < end, screen(m)
        if not st:
            r['read'] = peek(build.RAW, build.RAW + size(track) - 1)
            if target:
                keep_open = attach(text, target)  # noqa: F841
            if spoil:                          # the GCR tables for writing are complete by now
                m.mem_set(build.RAW + 1234, bytes([r['read'][1234] ^ 1])); m.resume()
            if gate:
                r['gate'] = gate_cycles(m, track, hold.release)
            else:
                hold.release()
            time.sleep(0.1)
            st = wait_for()
        r['status'] = st
        if st == build.OK:
            r['ms'] = round((0xFFFFFFFF - int.from_bytes(peek(0xDD04, 0xDD07), 'little')) / 985.248, 2)
        time.sleep(0.3)
        r['screen'] = screen(m)
        r['lage'] = lage(m)
        if verbose:
            print(r['screen'])
        m.quit(); p.wait(20)
    finally:
        if p.poll() is None:
            os.killpg(p.pid, signal.SIGTERM)       # xvfb-run, Xvfb and VICE
    return r


def batch(prg, disk, tracks=range(1, 36), limit=500):
    """Batch-Lauf auf einer Diskette, ohne Stoerungen; Rueckgabe wie vice()."""
    port = free_port()
    p = subprocess.Popen(['xvfb-run', '-a', '-s', '-screen 0 1024x768x24', *emulator(), '-pal', '-warp', '-sounddev', 'dummy',
                          '-drive8truedrive', '+virtualdev8', '-8', str(disk), '-binarymonitor', '-binarymonitoraddress', f'ip4://127.0.0.1:{port}'],
                         env={k: v for k, v in os.environ.items() if k != 'WAYLAND_DISPLAY'},
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    try:
        m = Monitor(port, alive=lambda: p.poll() is None); m.sock.settimeout(30)

        def go(k, *stages):
            m.mem_set(build.STAGE, b'\0'); m.resume(); m.feed(k); m.resume(); end = time.monotonic() + limit
            while m.mem_get(build.STAGE, build.STAGE)[0] not in stages:
                m.resume(); time.sleep(0.2)
                assert time.monotonic() < end, screen(m)
            m.resume()
        m.resume(); time.sleep(1.5); prepare(m)
        m.mem_set(0x0801, prg); m.mem_set(0x2D, (0x0801 + len(prg)).to_bytes(2, 'little') * 3)
        go('RUN\r', build.S_MENU); go('\x87', build.S_RANGE)
        m.mem_set(build.SEL, bytes(t in tracks for t in range(1, 36))); go('  \r', build.S_BATCH); go('\r', build.S_END, build.S_HALT)
        r = dict(status=m.mem_get(build.STATUS, build.STATUS)[0], screen=screen(m))
        m.quit(); p.wait(20)
        return r
    finally:
        if p.poll() is None:
            os.killpg(p.pid, signal.SIGTERM)


def make_d64(path, rng, disk_id='ab'):
    """Formatted disk with random data everywhere but on track 18."""
    subprocess.run(['c1541', '-format', f'test,{disk_id}', 'd64', str(path)], check=True, capture_output=True)
    img = path.read_bytes()
    body, d = rng.randbytes(len(img)), sum(SPT[:17]) * 256
    e = d + 19 * 256
    img = body[:d] + img[d:e] + body[e:]
    path.write_bytes(img)
    return img


def run(prg, rng, same=False, keep=None, track=13, **kw):
    """Copy between two random disks (or on one) and compare every sector of the target."""
    with tempfile.TemporaryDirectory(prefix='gaprepair-') as tmp:
        src, dst = Path(tmp) / 'q.d64', Path(tmp) / 'z.d64'
        T21, SIZE = pos(track), size(track)
        a = make_d64(src, rng, 'qq')
        b = a if same else make_d64(dst, rng, 'zz')
        if same:
            dst = src
        r = vice(prg, src, None if same else dst, track=track, **kw)
        data, out = a[T21:T21 + SIZE], dst.read_bytes()[:len(b)]   # VICE haengt bei Lesefehlern eine Fehlertabelle an
        r['read_ok'] = r.pop('read') == data
        r['bad'] = [s for s in range(SPT[track - 1]) if out[T21 + s * 256:T21 + s * 256 + 256] != data[s * 256:s * 256 + 256]]
        r['rest_ok'] = out[:T21] == b[:T21] and out[T21 + SIZE:] == b[T21 + SIZE:] and (same or src.read_bytes() == a)
        r['unchanged'] = out == b
        if keep:
            shutil.copy(dst, keep)
            Path(str(keep) + '.data').write_bytes(data)
        return r


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('-n', type=int, default=1)
    ap.add_argument('--seed', type=int, default=1)
    ap.add_argument('--track', type=int, default=13)
    ap.add_argument('--start', type=int, default=0)
    ap.add_argument('--link', type=float, default=0)
    ap.add_argument('--ppm', type=float, default=0, help='Sender fuer einen C64 mit abweichendem Quarz')
    ap.add_argument('--same', action='store_true', help='source = target')
    ap.add_argument('--keep')
    ap.add_argument('--shot', help='save a picture of the final screen (PNG)')
    ap.add_argument('-v', action='store_true')
    o = ap.parse_args()
    prg, _ = build.c64_program(o.start, o.link, ppm=o.ppm)
    good = 0
    for i in range(o.n):
        r = run(prg, random.Random(o.seed + i), o.same, o.keep, o.track, verbose=o.v, shot=o.shot)
        r.pop('screen', None)
        ok = r['status'] == build.OK and r['read_ok'] and not r['bad'] and r['rest_ok']
        good += ok
        print(o.seed + i, 'OK' if ok else 'FEHLER', r, flush=True)
    print(f'{good}/{o.n} fehlerfrei')
    sys.exit(good != o.n)
