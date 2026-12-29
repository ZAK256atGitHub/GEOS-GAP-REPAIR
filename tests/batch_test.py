#!/usr/bin/env python3
"""Batch-Lauf in VICE auf einer G64 mit Zufallsdaten und normalen Luecken: Danach muessen alle Sektoren gleich sein, genau
die gewaehlten Spuren GEOS-Luecken haben und alle anderen unveraendert sein.

  batch_test.py --von 1 --bis 35 [--case good|unreadable|always|once|readonly|stop|nodisk|keys|giveup|ntsc] [--tries N]"""
import sys, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'src'))
import argparse, re, os, random, signal, struct, subprocess, sys, tempfile, time
from pathlib import Path
import build, bedienung, original_test as ot, vice_test as vt
from build import gcr


def make_disk(path, seed, bad=None):
    """G64 mit Zufallsdaten, Spur 18 wie frisch formatiert; bad = Spur ganz ohne Sektoren"""
    subprocess.run(['c1541', '-format', 'test,qq', 'g64', str(path)], check=True, capture_output=True)
    raw = bytearray(path.read_bytes())
    data, did = ot.read(raw)
    rng = random.Random(seed)
    data = {k: v if k[0] == 18 else rng.randbytes(256) for k, v in data.items()}
    for t in range(1, 36):
        b = b''
        for s in range(vt.SPT[t - 1]):
            d, c = data[t, s], 0
            for v in d:
                c ^= v
            b += b'\xff' * 5 + gcr(bytes([8, s ^ t ^ did[0] ^ did[1], s, t, *did, 15, 15])) + b'\x55' * 9
            b += b'\xff' * 5 + gcr(bytes([7]) + d + bytes([c, 0, 0])) + b'\x55' * 8
        if t == bad:
            b = b''
        p = ot.offset(raw, t); n = struct.unpack_from('<H', raw, p)[0]
        raw[p + 2:p + 2 + n] = b + b'\x55' * (n - len(b))
    path.write_bytes(raw)
    return bytes(raw), data


def geos_gaps(raw, t):
    """Zahl der gueltigen GEOS-Luecken: hinter jedem Header und hinter allen Datenbloecken bis auf den letzten"""
    bits = ''.join(f'{b:08b}' for b in ot.track_bytes(raw, t))
    i = bits.find('0', bits.find('1' * 10)); n = len(bits); bits = (bits[i:] + bits[:i]) * 2
    good, a = 0, 0
    while a < n:
        kind = ot.ungcr(bits[a:a + 10])[0]
        q = a + {8: 80, 7: 2600}.get(kind, 0)
        last = 0
        while int(bits[q:q + 8], 2) in (0x55, 0x67):
            last = int(bits[q:q + 8], 2); q += 8
        good += kind in (7, 8) and last == 0x67 and bits[q:q + 10] == '1' * 10
        end = bits.find('1' * 10, a)
        a = bits.find('0', end)
    return good


def run(o):
    prg, info = build.c64_program(link_shift=o.link)
    lab = info['c64_labels']
    with tempfile.TemporaryDirectory(prefix='gapbatch-') as tmp:
        disk = Path(tmp) / 'k.g64'
        before, data = make_disk(disk, o.seed, o.track if o.case == 'unreadable' else None)
        port, text = vt.free_port(), vt.free_port()
        env = {k: v for k, v in os.environ.items() if k != 'WAYLAND_DISPLAY'}
        cmd = ['xvfb-run', '-a', '-s', '-screen 0 1024x768x24', *vt.emulator(), '-ntsc' if o.case == 'ntsc' else '-pal', '-warp', '-sounddev', 'dummy', '-drive8truedrive',
               '+virtualdev8', '-remotemonitor', '-remotemonitoraddress', f'ip4://127.0.0.1:{text}',
               '-binarymonitor', '-binarymonitoraddress', f'ip4://127.0.0.1:{port}']
        cmd += [] if o.case == 'nodisk' else ['-8', str(disk)]
        cmd += ['-attach8ro'] if o.case == 'readonly' else []
        cmd += ['-exitscreenshot', o.shot] if o.shot else []
        p = subprocess.Popen(cmd, env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        seen, log, keep, guess = [], [], None, []
        try:
            m = vt.Monitor(port, alive=lambda: p.poll() is None); m.sock.settimeout(30)

            def peek(ad, n=1):
                d = m.mem_get(ad, ad + n - 1); m.resume(); return d if n > 1 else d[0]

            def poke(ad, *v):
                m.mem_set(ad, bytes(v)); m.resume()

            def key(k):
                m.feed(k); m.resume()

            def stage(want, limit=30):
                end = time.monotonic() + limit
                while peek(build.STAGE) != want:
                    time.sleep(0.1)
                    assert time.monotonic() < end, f'STAGE {peek(build.STAGE)} statt {want}\n' + vt.screen(m)
            m.resume(); time.sleep(1.5); vt.prepare(m)
            m.mem_set(0x0801, prg); m.mem_set(0x2D, (0x0801 + len(prg)).to_bytes(2, 'little') * 3)
            m.mem_set(build.STATUS, b'\0'); m.mem_set(build.STAGE, b'\0'); m.resume(); key('RUN\r')
            stage(build.S_MENU); poke(build.VERS, o.tries)
            if len(o.tracks) == 35:
                key('\x86')                                    # F3
            else:
                key('\x87'); stage(build.S_RANGE); poke(build.SEL, *(t in o.tracks for t in range(1, 36))); key('  \r')     # zweimal umschalten: Auswahl neu einlesen
            stage(build.S_BATCH)
            m.mem_set(0xDC0E, bytes([m.mem_get(0xDC0E, 0xDC0E)[0] | 0x80])); m.mem_set(0xDC0F, bytes([m.mem_get(0xDC0F, 0xDC0F)[0] & 0x7F]))
            for r in (0xDC0B, 0xDC0A, 0xDC09, 0xDC08):
                m.mem_set(r, b'\0')
            ask = vt.screen(m); m.resume(); key('\r')
            end, spoiled, stopped, halts, tries = time.monotonic() + o.limit, False, False, 0, 0
            while True:
                time.sleep(0.05)
                st, sp, step, tr = peek(build.STAGE), peek(build.SPUR), peek(lab['stepno']), peek(build.TRY)
                if sp and (not seen or seen[-1] != sp):
                    bcd = lambda v: (v >> 4 & 7) * 10 + (v & 15); clock = [m.mem_get(r, r)[0] for r in (0xDC0B, 0xDC0A, 0xDC09, 0xDC08)]
                    rest = re.search(r'noch etwa (\d+) min', vt.screen(m)); m.resume(); guess.append((sp, bcd(clock[1]) + bcd(clock[2]) / 60, int(rest[1]) if rest else -1))
                    seen.append(sp)
                    if o.v:
                        print(sp, end=' ', flush=True)
                    if len(seen) == 3:
                        log = [vt.screen(m)]; m.resume()
                if o.case in ('always', 'once', 'giveup') and sp == o.track:
                    if step in (2, 3) and tr == 1 and not spoiled:     # Tabellen sind fertig, der Vergleich muss scheitern
                        keep = peek(build.RAW + 700); poke(build.RAW + 700, keep ^ 1); spoiled = True
                    if spoiled and keep is not None and o.case == 'once' and tr == 2:
                        poke(build.RAW + 700, keep); keep = None
                if o.case == 'stop' and sp == o.track and step >= 2 and not stopped:
                    key('\x03'); stopped = True
                if o.case == 'keys' and len(seen) > 1 and random.random() < .1:
                    key(random.choice('tT +\r\x85\x86\x1d'))        # andere Tasten bewirken nichts
                if st == build.S_HALT:
                    halts += 1; tries = tr; log.append(vt.screen(m)); m.resume()
                    status = peek(build.STATUS)
                    if o.case == 'always' and halts == 1:
                        assert peek(build.RESULT + sp - 1) == bedienung.R_BAD and tr == o.tries
                        poke(build.RAW + 700, keep); poke(build.STAGE, 0); key('\r'); continue
                    if o.case == 'nodisk' and halts == 1:
                        con = vt.attach(text, disk); poke(build.STAGE, 0); key('\r'); continue
                    poke(build.STAGE, 0); key('\x03')
                    continue
                if st == build.S_END:
                    break
                assert time.monotonic() < end, vt.screen(m)
            status, res = peek(build.STATUS), peek(build.RESULT, 35)
            log.append(vt.screen(m))
            h, mi, s = (m.mem_get(r, r)[0] for r in (0xDC0B, 0xDC0A, 0xDC09))
            bcd = lambda v: (v >> 4 & 7) * 10 + (v & 15)
            secs = bcd(mi) * 60 + bcd(s)
            m.resume(); key('\r'); stage(build.S_MENU)
            m.quit(); p.wait(20)
        finally:
            if p.poll() is None:
                os.killpg(p.pid, signal.SIGTERM)
        after = disk.read_bytes()
    order = list(o.tracks)
    skip = {o.track} if o.case == 'unreadable' else set()
    if o.case == 'stop':
        order = order[:order.index(o.track) + 1]
    if o.case in ('readonly', 'giveup', 'ntsc'):
        order = order[:1]; skip = set(order)
    done = [t for t in order if t not in skip]
    same = [t for t in range(1, 36) if ot.track_bytes(before, t) == ot.track_bytes(after, t)]
    if o.case == 'unreadable':                                 # read() verlangt alle Sektoren
        a2 = bytearray(after); q = ot.offset(a2, o.track); full, _ = make_disk(Path(tempfile.mkdtemp(prefix='gapb-')) / 'x.g64', o.seed)
        n = struct.unpack_from('<H', a2, q)[0] + 2; a2[q:q + n] = full[q:q + n]; after = bytes(a2)
    c = dict(reihenfolge=seen == order, sektoren=ot.read(after)[0] == data or o.case == 'giveup', luecken=all(geos_gaps(after, t) >= 2 * vt.SPT[t - 1] - 1 for t in done),
             rest=sorted(set(range(1, 36)) - set(done) - ({o.track} if o.case == 'giveup' else set())) == same,
             ergebnis=[t for t in range(1, 36) if res[t - 1] == bedienung.R_GOOD] == sorted(done),
             status=status == {'unreadable': build.E_SOURCE, 'readonly': build.E_STOP, 'stop': build.E_STOP, 'ntsc': build.E_STOP, 'giveup': build.E_DATA}.get(o.case, build.OK),
             halte=halts == dict(always=1, nodisk=1, readonly=1, giveup=1, ntsc=1).get(o.case, 0))
    ok = all(c.values())
    print('OK' if ok else 'FEHLER', o.case, f'{o.von}-{o.bis}' if not o.list else o.list, f'{secs // 60}:{secs % 60:02d} min', '' if ok else (c, seen, status, halts, list(res)))
    if o.v:
        print('Restzeit angezeigt/wirklich:', *(f'{t}: {g}/{secs / 60 - c:.1f}' for t, c, g in guess))
    if o.v or not ok:
        print(*[ask] + log, sep='\n' + '=' * 40 + '\n')
    return ok


if __name__ == '__main__':
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--von', type=int, default=17); ap.add_argument('--bis', type=int, default=19)
    ap.add_argument('--list', help='einzelne Spuren statt --von/--bis, z. B. 3,14,18,21')
    ap.add_argument('--case', default='good'); ap.add_argument('--track', type=int, default=17, help='betroffene Spur')
    ap.add_argument('--tries', type=int, default=3); ap.add_argument('--seed', type=int, default=1)
    ap.add_argument('--link', type=float, default=0); ap.add_argument('--limit', type=int, default=500)
    ap.add_argument('--shot'); ap.add_argument('-v', action='store_true')
    o = ap.parse_args()
    o.tracks = sorted(int(t) for t in o.list.split(',')) if o.list else list(range(o.von, o.bis + 1))
    sys.exit(not run(o))
