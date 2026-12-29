#!/usr/bin/env python3
"""Schnelllader in VICE, direkt aufgerufen und Byte fuer Byte mit der Diskette verglichen.

  lader_test.py [--tracks 1-35] [--disks N]   alle Spuren von N Zufallsdisketten lesen, je Zone auch vergleichen
  --dos            dasselbe mit dem normalen DOS (zum Zeitvergleich)
  --slow N, --slow64 N   Wartezeit je Bit in Floppy oder C64 verlaengern (NOPs)
  --ntsc           C64 als NTSC
  --fault KIND     Stoerung: checksum | dead64 | deaddrive | deadreset | badsector | nodisk | wrongdata"""
import sys, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'src'))
import argparse, os, random, signal, struct, subprocess, sys, tempfile, time
from pathlib import Path
import build, schnelllader, vice_test as vt
from asm6502 import Asm

STUB = 0xCF00


def stub(lab):
    a = Asm(STUB)
    for n in ('flag', 'grp', 'carry', 'mode'):
        a.label(n); a.data([0])
    a.label('time'); a.data(bytes(4))
    a.label('start'); a.lda('abs', 'flag'); a.beq('start')
    a.lda('abs', 'grp'); a.bne('same'); a.jsr('abs', 'setzone'); a.label('same')      # setzone kopiert bis in RAW hinein
    a.lda('abs', 0xDC0E); a.ora('#', 0x80); a.sta('abs', 0xDC0E); a.lda('abs', 0xDC0F); a.and_('#', 0x7F); a.sta('abs', 0xDC0F)
    a.lda('#', 0)
    for r in (0xDC0B, 0xDC0A, 0xDC09, 0xDC08):
        a.sta('abs', r)
    a.lda('abs', 'grp'); a.sta('zp', 0x0E)
    a.lda('abs', 'mode'); a.beq('fast'); a.cmp('#', 1); a.beq('dos')
    a.jsr('abs', 'rdtrk'); a.jmp('abs', 'end')
    a.label('dos'); a.jsr('abs', 'rddos'); a.jmp('abs', 'end')
    a.label('fast'); a.jsr('abs', 'lfast')
    a.label('end'); a.lda('#', 0); a.adc('#', 0); a.sta('abs', 'carry')
    for i, r in enumerate((0xDC0B, 0xDC0A, 0xDC09, 0xDC08)):
        a.lda('abs', r); a.sta('abs', 'time', i)
    a.lda('#', 0); a.sta('abs', 'flag'); a.jmp('abs', 'start')
    a.labels.update({n: lab[n] for n in ('setzone', 'rdtrk', 'rddos', 'lfast')})
    return a.link(), a.labels


class Lader:
    def __init__(self, disk, ntsc=False):
        prg, info = build.c64_program(); self.lab = info['c64_labels']
        code, self.s = stub(self.lab)
        self.port, self.text = vt.free_port(), vt.free_port()
        self.p = subprocess.Popen(['xvfb-run', '-a', '-s', '-screen 0 1024x768x24', *vt.emulator(), '-ntsc' if ntsc else '-pal', '-warp', '-sounddev', 'dummy',
                                   '-drive8truedrive', '+virtualdev8', *(['-8', str(disk)] if disk else []), '-remotemonitor', '-remotemonitoraddress', f'ip4://127.0.0.1:{self.text}',
                                   '-binarymonitor', '-binarymonitoraddress', f'ip4://127.0.0.1:{self.port}'],
                                  env={k: v for k, v in os.environ.items() if k != 'WAYLAND_DISPLAY'}, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        m = self.m = vt.Monitor(self.port, alive=lambda: self.p.poll() is None); m.sock.settimeout(30)
        m.resume(); time.sleep(1.5); vt.prepare(m)
        m.mem_set(0x0801, prg); m.mem_set(0x2D, (0x0801 + len(prg)).to_bytes(2, 'little') * 3); m.mem_set(build.STAGE, b'\0'); m.resume()
        m.feed('RUN\r'); m.resume()
        while self.peek(build.STAGE) != build.S_MENU:
            time.sleep(0.1)
        self.poke(build.STAGE, 0); m.feed('\x03'); m.resume(); time.sleep(0.5)      # zurueck ins BASIC
        m.mem_set(STUB, code); m.resume(); m.feed(f'SYS{self.s["start"]}\r'); m.resume(); time.sleep(0.2)
        self.disk = disk

    def peek(self, a, n=1):
        d = self.m.mem_get(a, a + n - 1); self.m.resume(); return bytes(d) if n > 1 else d[0]

    def poke(self, a, *v):
        self.m.mem_set(a, bytes(v)); self.m.resume()

    def start(self, track, grp=0, mode=0):
        m = self.m
        m.mem_set(build.SPUR, bytes([track])); m.mem_set(self.s['grp'], bytes([grp, 0, mode])); m.mem_set(self.s['flag'], b'\1'); m.resume()

    def wait(self, limit=60):
        end = time.monotonic() + limit
        while self.peek(self.s['flag']):
            time.sleep(0.02)
            assert time.monotonic() < end, 'haengt\n' + vt.screen(self.m)
        h, mi, s, t = self.peek(self.s['time'], 4)
        bcd = lambda v: (v >> 4 & 7) * 10 + (v & 15)
        return self.peek(self.s['carry']), self.peek(7), bcd(mi) * 60 + bcd(s) + (t & 15) / 10

    def close(self):
        try:
            self.m.quit(); self.p.wait(10)
        except Exception:
            pass
        if self.p.poll() is None:
            os.killpg(self.p.pid, signal.SIGTERM)


def tracks(text):
    a, _, b = text.partition('-')
    return range(int(a), int(b or a) + 1)


def reading(o):
    good = total = 0; times, timev = {}, {}
    for n in range(o.disks):
        with tempfile.TemporaryDirectory(prefix='gaplad-') as tmp:
            disk = Path(tmp) / 'd.d64'; img = vt.make_d64(disk, random.Random(o.seed + n), 'qq')
            v = Lader(disk, o.ntsc)
            try:
                for t in tracks(o.tracks):
                    want = img[vt.pos(t):vt.pos(t) + vt.size(t)]
                    v.m.mem_set(build.RAW, bytes(b ^ 0xFF for b in want)); v.start(t, 0, int(o.dos)); c, bits, s = v.wait()
                    ok = not c and v.peek(build.RAW, vt.size(t)) == want
                    times.setdefault(vt.SPT[t - 1], []).append(s)
                    if t in (17, 21, 28, 35):                       # vergleichen: gleich, dann ein Bit falsch
                        v.start(t, 1, int(o.dos)); c, bits, s = v.wait(); ok &= not c and not bits; timev.setdefault(vt.SPT[t - 1], []).append(s)
                        k = random.randrange(vt.size(t)); v.poke(build.RAW + k, want[k] ^ 1)
                        v.start(t, 1, int(o.dos)); c, bits, _ = v.wait(); ok &= not c and bits > 0
                    total += 1; good += ok
                    if not ok:
                        print('FEHLER Diskette', o.seed + n, 'Spur', t, 'Carry', c, 'Unterschiede', bits)
                assert disk.read_bytes() == img
            finally:
                v.close()
    print('OK' if good == total else 'FEHLER', f'{good}/{total} Spuren', ', '.join(f'{k} Sektoren {min(x):.1f}-{max(x):.1f} s' for k, x in times.items()), '| vergleichen', ', '.join(f'{k}: {max(x):.1f} s' for k, x in timev.items()))
    return good == total


def fault(o):
    lab = None
    with tempfile.TemporaryDirectory(prefix='gaplad-') as tmp:
        disk = Path(tmp) / 'd.d64'; img = vt.make_d64(disk, random.Random(o.seed), 'qq'); t = 14
        want = img[vt.pos(t):vt.pos(t) + vt.size(t)]
        if o.fault == 'badsector':                                 # Fehlertabelle: Sektor 14/7 mit falscher Pruefsumme
            e = bytearray(b'\1' * 683); e[sum(vt.SPT[:t - 1]) + 7] = 5; disk.write_bytes(img + e)
        v = Lader(None if o.fault == 'nodisk' else disk, o.ntsc)
        try:
            lab = v.lab; m = v.m; res = []; v.poke(0x0F, 0)

            def middle():
                """anhalten, wenn drei Sektoren gelesen sind und der C64 gerade ein Byte empfaengt"""
                while True:
                    pc = int.from_bytes(m.call(0x31, b'\0')[4:6], 'little')
                    if m.mem_get(0x0F, 0x0F)[0] >= 3 and lab['lrx'] <= pc < lab['lstep']:
                        return
                    m.resume(); time.sleep(0.003)
            if o.fault == 'checksum':                              # der Sender zaehlt falsch: 40-mal ein Byte im Puffer aendern
                v.start(t)
                late = 0; end = time.monotonic() + 40      # $0F (IDX) ist nur nach dem Berechnen der Summen ungleich 0
                while late < 40 and time.monotonic() < end and m.mem_get(v.s['flag'], v.s['flag'])[0]:
                    if m.mem_get(0x0F, 0x0F, 1)[0] or o.early:
                        k = 0x0300 + random.randrange(256); m.mem_set(k, bytes([m.mem_get(k, k, 1)[0] ^ 1 << random.randrange(8)]), 1); late += 1
                    m.resume(); time.sleep(0.01)
                c, bits, s = v.wait(); res.append((f'{late} Aenderungen, nie falsche Daten', late > 3 and (c or v.peek(build.RAW, len(want)) == want)))
            elif o.fault == 'wrongdata':                           # ein Bit auf der Leitung falsch: der C64 aendert sein Empfangsbyte
                v.start(t); hit = 0
                for _ in range(60):
                    m.mem_set(6, bytes([random.randrange(256)])); m.resume(); hit += 1; time.sleep(0.005)
                c, bits, s = v.wait(); res.append(('nie falsche Daten', c or v.peek(build.RAW, len(want)) == want))
            elif o.fault in ('deaddrive', 'deadreset'):            # die Floppy bleibt mitten im Sektor stehen oder startet neu
                v.start(t, 0, 2)
                middle()
                if o.fault == 'deadreset':
                    m.call(0xCC, b'\x08')
                else:
                    m.mem_set(0x0400, b'\x78\x4c\x01\x04', 1)
                    m.call(0x32, b'\1' + struct.pack('<H', 1) + b'\3' + bytes([3]) + struct.pack('<H', 0x0400))
                m.resume()
                try:
                    c, bits, s = v.wait(40 if o.fault == 'deadreset' else 15); res.append((f'kein Haenger, {s:.0f} s, Carry {c}', c or v.peek(build.RAW, len(want)) == want))
                    if o.fault == 'deadreset':
                        res.append(('Rueckfall auf das DOS', not c and v.peek(build.LFAIL) == 1))
                except AssertionError as x:                    # eine abgestuerzte Floppy blockiert danach das KERNAL, wie bei jedem Programm
                    pc = int.from_bytes(m.call(0x31, b'\0')[4:6], 'little'); m.resume()
                    res.append((f'Schnelllader gibt auf, danach wartet das KERNAL (PC {pc:04X})', o.fault == 'deaddrive' and pc >= 0xE000))
            elif o.fault == 'dead64':                              # der C64 bricht mitten im Sektor ab: die Floppy muss frei werden
                v.start(t)
                middle()
                m.call(0x32, b'\0' + struct.pack('<H', 1) + b'\3' + bytes([3]) + struct.pack('<H', lab['ldead'])); m.resume()
                c, bits, s = v.wait(); res.append((f'abgebrochen, {s:.0f} s', c == 1))
                v.start(t); c, bits, s = v.wait(); res.append(('danach wieder schnell', not c and v.peek(build.RAW, len(want)) == want))
            elif o.fault == 'badsector':
                v.start(t, 0, 2); c, bits, s = v.wait(); res.append((f'gemeldet nach {s:.0f} s', c == 1)); res.append(('kein Rueckfall gezaehlt', v.peek(build.LFAIL) == 0))
                v.start(15, 0, 0); c, bits, s = v.wait(); res.append(('naechste Spur schnell', not c))
            elif o.fault == 'nodisk':
                v.start(t, 0, 2); c, bits, s = v.wait(); res.append((f'gemeldet nach {s:.0f} s', c == 1 and v.peek(build.RDERR) != 0))
                con = vt.attach(v.text, disk); v.start(t, 0, 0); c, bits, s = v.wait(); res.append(('danach gut', not c and v.peek(build.RAW, len(want)) == want))
        finally:
            v.close()
    ok = all(x for _, x in res)
    print('OK' if ok else 'FEHLER', o.fault, *(f'{n}: {"ja" if x else "NEIN"}' for n, x in res), sep=' | ')
    return ok


if __name__ == '__main__':
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--tracks', default='1-35'); ap.add_argument('--disks', type=int, default=1); ap.add_argument('--seed', type=int, default=1)
    ap.add_argument('--dos', action='store_true'); ap.add_argument('--ntsc', action='store_true'); ap.add_argument('--fault'); ap.add_argument('--early', action='store_true', help='checksum: auch vor dem Berechnen der Summen aendern (kann niemand bemerken)')
    ap.add_argument('--stall', type=int, default=0, help='Floppy schaut verspaetet nach dem Loslassen (mal 5 Takte, wie ein Interrupt)'); ap.add_argument('--stall64', type=int, default=0)
    ap.add_argument('--slow', type=int, default=0); ap.add_argument('--slow64', type=int, default=0); ap.add_argument('--step', help='z. B. 21:17,19:15'); ap.add_argument('--stepv')
    o = ap.parse_args()
    schnelllader.SLOW, schnelllader.SLOW64, schnelllader.STALL, schnelllader.STALL64 = o.slow, o.slow64, o.stall, o.stall64
    if o.step:
        schnelllader.STEP.update({int(a): int(b) for a, b in (x.split(':') for x in o.step.split(','))})
    if o.stepv:
        schnelllader.STEPV.update({int(a): int(b) for a, b in (x.split(':') for x in o.stepv.split(','))})
    sys.exit(not (fault(o) if o.fault else reading(o)))
