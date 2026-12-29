#!/usr/bin/env python3
"""Abgleich in VICE: gleicher Taktablauf wie beim Schreiben, Dauer, und der Kopf schreibt dabei nie."""
import sys, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'src'))
import os, random, signal, struct, subprocess, sys, tempfile
from pathlib import Path
import build, abgleich, vice_test as vt
from asm6502 import Asm


def same_timing(zone):
    """Beide Schleifen bis auf die Adressen von STA/STX/LDX/JMP bytegleich?"""
    code = []
    for cells, dummy in ((None, None), (0x0303, 0x0313)):
        a = Asm(0x0400)
        build.timed_part(a, zone, 0, cells, dummy)
        a.label('exit')
        out, i, raw = [], 0, a.link()
        n = {0x8D: 3, 0x8E: 3, 0xBE: 3, 0x4C: 3, 0xAD: 3, 0x0D: 3, 0x20: 3, 0x2C: 3, 0xA9: 2, 0xA2: 2, 0xA0: 2, 0x10: 2,
             0x24: 2, 0xEA: 1, 0x0A: 1, 0x88: 1}
        while i < len(raw):
            k = n[raw[i]]
            out.append(raw[i:i + 1] if raw[i] in (0x8D, 0x8E, 0xBE, 0x4C) else raw[i:i + k]); i += k
        code.append(out)
    return code[0] == code[1]


def bcd(v):
    return (v >> 4) * 10 + (v & 15)


def run(track):
    prg, info = build.c64_program()
    lab = info['c64_labels']
    with tempfile.TemporaryDirectory(prefix='abgl-') as tmp:
        disk = Path(tmp) / 'q.g64'
        subprocess.run(['c1541', '-format', 'test,qq', 'g64', str(disk)], check=True, capture_output=True)
        before = disk.read_bytes()
        port = vt.free_port()
        env = {k: v for k, v in os.environ.items() if k != 'WAYLAND_DISPLAY'}
        p = subprocess.Popen(['xvfb-run', '-a', '-s', '-screen 0 1024x768x24', *vt.emulator(), '-pal', '-warp', '-sounddev', 'dummy',
                              '-drive8truedrive', '+virtualdev8', '-8', str(disk), '-binarymonitor', '-binarymonitoraddress',
                              f'ip4://127.0.0.1:{port}'], env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        try:
            import time
            m = vt.Monitor(port, alive=lambda: p.poll() is None); m.sock.settimeout(60)

            def stop():
                m.resume()
                while m._read_response()[0] != 0x62:
                    pass
            m.resume(); time.sleep(1.5)
            m.mem_set(0x0801, prg); m.mem_set(0x2D, (0x0801 + len(prg)).to_bytes(2, 'little') * 3); m.mem_set(build.STAGE, b'\0')
            m.resume(); m.feed('RUN\r'); m.resume()
            for want, k in ((build.S_MENU, '\x85'), (build.S_BATCH, '')):
                while m.mem_get(build.STAGE, build.STAGE)[0] != want:
                    m.resume(); time.sleep(0.2)
                m.resume(); m.feed(k); m.resume()
            m.mem_set(build.RESULT, bytes(0 if t == track else 5 for t in range(1, 36)))
            for pc in (build.MODULE, lab['calok'], lab['bl6']):
                m.call(0x12, struct.pack('<HHBBBBB', pc, pc, 1, 1, 4, 0, 0))
            m.feed('\r'); stop()
            m.mem_set(0xDC0E, bytes([m.mem_get(0xDC0E, 0xDC0E)[0] | 0x80]))   # Uhr auf 50 Hz, sonst zeigt sie 1/6 zu wenig
            for r in (0xDC0B, 0xDC0A, 0xDC09, 0xDC08):
                m.mem_set(r, b'\0')
            # jeder Schreibzugriff des Laufwerks auf $1C01/$1C03 haelt an
            for r in (0x1C01, 0x1C03):
                m.call(0x12, struct.pack('<HHBBBBB', r, r, 1, 1, 2, 0, 1))
            stop()
            pc = int.from_bytes(m.call(0x31, b'\0')[4:6], 'little')
            t = [m.mem_get(r, r)[0] for r in (0xDC0B, 0xDC0A, 0xDC09, 0xDC08)]
            m.quit(); p.wait(20)
            sec = bcd(t[1] & 0x7F) * 60 + bcd(t[2] & 0x7F) + (t[3] & 15) / 10
            return abs(pc - lab['calok']) < 4, hex(pc), sec, disk.read_bytes() == before
        finally:
            if p.poll() is None:
                os.killpg(p.pid, signal.SIGTERM)


if __name__ == '__main__':
    good = True
    for z, t in zip(build.ZONES, (14, 21, 28, 33)):
        eq, (ok, pc, sec, img) = same_timing(z), run(t)
        good &= eq and ok and img
        print(f'Spur {t}: Takte gleich {eq}, Kopf blieb aus {ok} ({pc}), {sec:.1f} s, Diskette unveraendert {img}', flush=True)
    sys.exit(not good)
