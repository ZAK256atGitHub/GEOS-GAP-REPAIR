#!/usr/bin/env python3
"""Real protected disks in VICE: make a plain DOS copy (gaps of $55 only), repair one track with the
program built from src/, then let the disk's own protection decide.

  original_test.py publish [DISK.g64]  geoPublish 1.0, track 14: runs the check code of sector 14/18
  original_test.py boot [DISK.g64]     installed GEOS 2.0 system disk, track 21: boots it

Without DISK the file in testdata/lokal/ is used (originals are copyrighted and not part of the repository);
if it is missing the test is skipped with exit code 77. The disk is only read, all work is done on temporary copies. Emulator, drive and ROMs: see
vice_test.emulator(). --keep DIR saves screen shots and the repaired disk."""
import sys, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'src'))
import argparse, os, shutil, signal, struct, subprocess, sys, tempfile, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import build, vice_test as vt
from build import gcr

G = [0x0A, 0x0B, 0x12, 0x13, 0x0E, 0x0F, 0x16, 0x17, 0x09, 0x19, 0x1A, 0x1B, 0x0D, 0x1D, 0x1E, 0x15]
D = {g: i for i, g in enumerate(G)}

LOCAL = Path(__file__).resolve().parents[1] / 'testdata/lokal'
DISKS = dict(publish='geopublish_d1.g64', boot='geos64_v2.0_system_installiert.g64')


def ungcr(bits):
    n = [D.get(int(bits[i:i + 5], 2), 0) for i in range(0, len(bits) // 10 * 10, 5)]
    return bytes(a * 16 + b for a, b in zip(n[::2], n[1::2]))


def offset(raw, t):
    return struct.unpack_from('<I', raw, 12 + 8 * (t - 1))[0]


def track_bytes(raw, t):
    p = offset(raw, t)
    return raw[p + 2:p + 2 + struct.unpack_from('<H', raw, p)[0]]


def read(raw):
    """(track, sector) -> 256 bytes, and the disk ID as it stands in the header"""
    out, did = {}, None
    for t in range(1, 36):
        bits = ''.join(f'{b:08b}' for b in track_bytes(raw, t))
        i = bits.find('0', bits.find('1' * 10))
        bits, n, a, sec = (bits[i:] + bits[:i]) * 2, len(bits), 0, None
        while a < n or (sec is not None and (t, sec) not in out):   # the last data block may cross the end
            end = bits.find('1' * 10, a)
            if end < 0:
                break
            h = ungcr(bits[a:a + 80])
            if h[0] == 8:
                if a >= n:
                    break
                sec, did = h[2], did or h[4:6]
            elif h[0] == 7 and sec is not None:
                d = ungcr(bits[a:a + 2600])
                chk = 0
                for v in d[1:258]:
                    chk ^= v
                assert not chk, (t, sec)
                out[t, sec] = d[1:257]
            a = bits.find('0', end)
    assert len(out) == 683, len(out)
    return out, did


def dos_copy(raw):
    """Same sectors, gaps as DOS writes them ($55 only)."""
    data, (id2, id1) = read(raw)
    img = bytearray(raw)
    for t in range(1, 36):
        b = b''
        for s in range(vt.SPT[t - 1]):
            d, c = data[t, s], 0
            for v in d:
                c ^= v
            b += b'\xff' * 5 + gcr(bytes([8, s ^ t ^ id2 ^ id1, s, t, id2, id1, 15, 15])) + b'\x55' * 9
            b += b'\xff' * 5 + gcr(bytes([7]) + d + bytes([c, 0, 0])) + b'\x55' * 8
        p = offset(raw, t)
        n = struct.unpack_from('<H', raw, p)[0]
        assert len(b) <= n
        img[p + 2:p + 2 + n] = b + b'\x55' * (n - len(b))
    assert read(img)[0] == data
    return bytes(img)


class Vice:
    """VICE with a disk in drive 8, for use in a with statement."""
    def __init__(self, disk):
        self.port = vt.free_port()
        env = {k: v for k, v in os.environ.items() if k != 'WAYLAND_DISPLAY'}
        self.p = subprocess.Popen(
            ['xvfb-run', '-a', '-s', '-screen 0 1024x768x24', *vt.emulator(), '-pal', '-warp', '-sounddev', 'dummy',
             '-drive8truedrive', '+virtualdev8', '-8', str(disk), '-binarymonitor',
             '-binarymonitoraddress', f'ip4://127.0.0.1:{self.port}'],
            env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)

    def __enter__(self):
        m = self.m = vt.Monitor(self.port, alive=lambda: self.p.poll() is None)
        m.sock.settimeout(30); m.resume(); time.sleep(2)
        return m

    def __exit__(self, *_):
        try:
            self.m.quit(); self.p.wait(10)
        except Exception:
            pass
        if self.p.poll() is None:
            os.killpg(self.p.pid, signal.SIGTERM)


STUB = bytes.fromhex('78a200bd00059d0007e8d0f72005078d82038e8103a5008d80035860')   # $0500 -> $0700, JSR $0705
BASIC = f'''10 open15,8,15,"i0":open2,8,2,"#2":print#15,"u1";2;0;14;18:input#15,e,m$,t,u:poke830,e
20 a$="":fori=1to{len(STUB)}:reada:a$=a$+chr$(a):next
30 print#15,"m-w"chr$(0)chr$(3)chr$({len(STUB)})a$
40 print#15,"u1";2;0;14;18
50 print#15,"m-e"chr$(0)chr$(3)
60 print#15,"m-r"chr$(128)chr$(3)chr$(3)
70 fori=0to2:get#15,b$:poke831+i,asc(b$+chr$(0)):next:poke2,1
80 data {",".join(map(str, STUB))}
'''


def publish(disk, shot=None):
    """True/False: what the check code on the disk says about track 14."""
    with tempfile.TemporaryDirectory(prefix='gaporig-') as tmp:
        d, q = Path(tmp) / 'd.g64', Path(tmp) / 'q.prg'
        d.write_bytes(disk)
        subprocess.run(['petcat', '-w2', '-o', str(q)], input=BASIC.encode(), check=True, capture_output=True)
        prg = q.read_bytes()[2:]
        with Vice(d) as m:
            m.mem_set(0x801, prg); m.mem_set(0x2D, (0x801 + len(prg)).to_bytes(2, 'little') * 3)
            m.mem_set(2, b'\0'); m.mem_set(830, b'\xee' * 4); m.resume(); m.feed('RUN\r'); m.resume()
            end = time.monotonic() + 60
            while m.mem_get(2, 2)[0] != 1:
                m.resume(); time.sleep(0.3)
                assert time.monotonic() < end, vt.screen(m)
            err, result = m.mem_get(830, 831)
    assert err == 0 and result in (1, 2), (err, result)
    return result == 1


def picture(m, path):
    from PIL import Image
    b, t, vic = m.mem_get(0xA000, 0xBF3F), m.mem_get(0x0400, 0x07E7), m.mem_get(0xD011, 0xD011)[0]
    m.resume()
    if not vic & 0x20:
        path.with_suffix('.txt').write_text(vt.screen(m)); m.resume(); return
    im = Image.new('1', (320, 200))
    for y in range(200):
        for x in range(320):
            im.putpixel((x, y), not b[(y // 8) * 320 + (x // 8) * 8 + y % 8] >> (7 - x % 8) & 1)
    im.save(path)


def boot(disk, shot=None):
    """True: GEOS ends in the deskTop. False: GEOS found the copy and reset the computer."""
    with tempfile.TemporaryDirectory(prefix='gaporig-') as tmp:
        d = Path(tmp) / 'd.g64'
        d.write_bytes(disk)
        with Vice(d) as m:
            m.mem_set(0x03FA, b'GAP')              # cleared by a reset of the computer only
            m.feed('LOAD"GEOS",8,1\r'); m.resume()
            end = time.monotonic() + 50
            while True:
                time.sleep(0.3)
                text, bitmap = vt.screen(m), m.mem_get(0xD011, 0xD011)[0] & 0x20
                desk = bitmap and bytes(m.mem_get(0x8403, 0x8406)) == b'DESK'
                mark = bytes(m.mem_get(0x03FA, 0x03FC))
                m.resume()
                reset = not bitmap and 'ready.' in text and 'load' not in text and mark != b'GAP'
                if desk or reset:
                    break
                assert time.monotonic() < end, f'{mark} {bitmap}\n{text}'
            if shot:
                time.sleep(4 if desk else 0.5)     # let the deskTop finish its window
                picture(m, shot)
    return bool(desk)


if __name__ == '__main__':
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('kind', choices=['publish', 'boot'])
    ap.add_argument('disk', type=Path, nargs='?')
    ap.add_argument('--keep', type=Path)
    ap.add_argument('--batch', action='store_true', help='alle 35 Spuren auf einer Diskette reparieren')
    o = ap.parse_args()
    o.disk = o.disk or LOCAL / DISKS[o.kind]
    if not o.disk.exists():
        print(f'UEBERSPRUNGEN {o.kind}: {o.disk} fehlt, siehe testdata/README.md')
        sys.exit(77)
    test, track = dict(publish=(publish, 14), boot=(boot, 21))[o.kind]
    if o.keep:
        o.keep.mkdir(parents=True, exist_ok=True)

    def shot(name):
        return o.keep and o.keep / f'{o.kind}_{name}.png'
    raw = o.disk.read_bytes()
    plain = dos_copy(raw)
    with tempfile.TemporaryDirectory(prefix='gaporig-') as tmp:
        a, b = Path(tmp) / 'q.g64', Path(tmp) / 'z.g64'
        a.write_bytes(plain); b.write_bytes(plain)
        prg = build.c64_program()[0]
        # geoPublish: source = target; GEOS: from one copy to the other
        one = o.kind == 'publish' or o.batch
        r = vt.batch(prg, a) if o.batch else vt.vice(prg, a, None if one else b, track=track)
        fixed = (a if one else b).read_bytes()
        source_ok = one or a.read_bytes() == plain
    changed = [t for t in range(1, 36) if track_bytes(fixed, t) != track_bytes(plain, t)]
    res = {'program OK': r['status'] == build.OK, 'only the chosen tracks changed': changed == (list(range(1, 36)) if o.batch else [track]),
           'all 683 sectors equal': read(fixed)[0] == read(raw)[0], 'source unchanged': source_ok}
    if o.keep:
        (o.keep / f'{o.kind}_repaired.g64').write_bytes(fixed)
    with ThreadPoolExecutor(3) as ex:
        first, second, third = ex.map(test, (raw, plain, fixed), map(shot, ('original', 'plain', 'repaired')))
    res['original passes'], res['plain copy fails'], res['repaired copy passes'] = first, second is False, third
    ok = all(v is True for v in res.values())
    print('OK' if ok else 'FEHLER', o.kind, *(f'{k}: {"ja" if v else "NEIN"}' for k, v in res.items()), sep='\n    ')
    if not ok:
        print(r['screen'])
    sys.exit(not ok)
