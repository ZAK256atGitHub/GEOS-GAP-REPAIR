#!/usr/bin/env python3
"""Write one track of a G64 whose track is full of junk and false headers, then check every bit
of the raw track: one write from head on to head off, exact layout, nothing old left."""
import sys, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'src'))
import argparse, random, re, struct, subprocess, sys, tempfile
from pathlib import Path
import build, vice_test as vt
from build import gcr

_ap = argparse.ArgumentParser(add_help=False)
_ap.add_argument('--track', type=int, default=13)
TRACK = _ap.parse_known_args()[0].track    # the constants below depend on it

ZONE = build.zone_of(TRACK)
SECTORS, FIXED = ZONE.sectors, ZONE.fixed
ID = b'k7'
HGAP, DGAP = (b'\x55' * (n - 4) + build.GAPEND for n in (build.HEADGAP, ZONE.tailgap))


def junk():
    """Valid looking headers of another disk, separated by a pattern that is no gap."""
    out = b''
    for s in range(70):
        n = s % SECTORS
        out += b'\xff' * 5 + gcr(bytes([8, n ^ TRACK, n, TRACK, 0x5A, 0x5A, 15, 15])) + b'\x4b' * 110
    return out


def set_id(raw, track):
    """c1541 writes $A0 $A0 as the ID into every header; use two different bytes instead."""
    bits, n = ''.join(f'{b:08b}' for b in raw), 0
    for s in range(vt.SPT[track - 1]):
        old, new = (''.join(f'{b:08b}' for b in gcr(bytes([8, s ^ track ^ i2 ^ i1, s, track, i2, i1, 15, 15])))
                    for i2, i1 in ((0xA0, 0xA0), (ID[1], ID[0])))
        n += bits.count(old)
        bits = bits.replace(old, new)
    assert n == vt.SPT[track - 1], n
    return bytes(int(bits[i:i + 8], 2) for i in range(0, len(bits), 8))


def check(raw, data):
    """Return (list of errors, bytes in the closing gap)."""
    bits, err = ''.join(f'{b:08b}' for b in raw), []
    first = (bits * 2).find('1' * 40 + ''.join(f'{b:08b}' for b in header(0)))
    if first < 0:
        return ['no sector 0'], 0
    bits = bits[first:] + bits[:first]
    pos = 0
    for s in range(SECTORS):
        want = b'\xff' * 5 + header(s) + HGAP + b'\xff' * 6
        d = data[s * 256:s * 256 + 256]
        chk = 0
        for b in d:
            chk ^= b
        want += gcr(bytes([7]) + d + bytes([chk, 0, 0])) + (DGAP if s < SECTORS - 1 else b'')
        w = ''.join(f'{b:08b}' for b in want)
        if bits[pos:pos + len(w)] != w:
            bad = next(i for i in range(len(w)) if bits[pos + i:pos + i + 1] != w[i])
            err.append(f'sector {s}: differs from byte {bad // 8}')
        pos += len(w)
    assert pos == FIXED * 8
    # closing gap: first a normal GEOS gap, then the erased track (alternating bits), one splice allowed
    if bits[pos:pos + 8 * len(DGAP)] != ''.join(f'{b:08b}' for b in DGAP):
        err.append('no GEOS gap behind the last sector')
    rest, end = bits[pos + 8 * len(DGAP):-32], bits[-32:]
    if end != f"{0x67555567:032b}":
        err.append('closing gap does not end like a GEOS gap')
    breaks = [m.start() for m in re.finditer('(?=00|11)', rest)]
    if '111' in rest or (breaks and breaks[-1] - breaks[0] > 8):
        err.append(f'old data in the closing gap: {breaks[:9]}')
    return err, len(rest) / 8 + 4 + len(DGAP)


def header(s):
    return gcr(bytes([8, s ^ TRACK ^ ID[0] ^ ID[1], s, TRACK, ID[1], ID[0], 15, 15]))


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('--seed', type=int, default=1)
    ap.add_argument('--rpm', type=int)
    ap.add_argument('--track', type=int, default=13)
    ap.add_argument('--raw', type=Path, help='save the raw track and the sector data here')
    ap.add_argument('--case', choices=['good', 'badspeed', 'readonly', 'plaingaps', 'spoil'], default='good',
                    help='readonly: must refuse to write; badspeed (with --rpm 32000 or 29200): must be '
                         'reported; plaingaps: gaps of $55 must fail the GEOS '
                         'check; spoil: changed data must fail the comparison')
    ap.add_argument('--start', type=int, default=0)
    ap.add_argument('--link', type=float, default=0)
    o = ap.parse_args()
    rng = random.Random(o.seed)
    with tempfile.TemporaryDirectory(prefix='spur21g64-') as tmp:
        src, g64 = Path(tmp) / 'q.d64', Path(tmp) / 'z.g64'
        data = vt.make_d64(src, rng)[vt.pos(TRACK):vt.pos(TRACK) + vt.size(TRACK)]
        subprocess.run(['c1541', '-format', f'test,{ID.decode()}', 'g64', str(g64)], check=True, capture_output=True)
        img = bytearray(g64.read_bytes())
        off = struct.unpack_from('<I', img, 12 + 4 * 2 * (TRACK - 1))[0]
        size = struct.unpack_from('<H', img, off)[0]
        o18 = struct.unpack_from('<I', img, 12 + 4 * 2 * 17)[0] + 2
        n18 = struct.unpack_from('<H', img, o18 - 2)[0]
        for t in range(1, 36):                     # gleiche ID auf allen Spuren: Nach dem Reset steht der Kopf
            o1 = struct.unpack_from('<I', img, 12 + 4 * 2 * (t - 1))[0] + 2      # evtl. auf der Nachbarspur
            n1 = struct.unpack_from('<H', img, o1 - 2)[0]
            img[o1:o1 + n1] = set_id(img[o1:o1 + n1], t)
        if o.rpm:                                  # slower disk = more bytes per track, as on a real one
            new, new18 = round(size * 30000 / o.rpm), round(n18 * 30000 / o.rpm)
            img[o18 + n18:o18 + new18] = b'\x55' * max(0, new18 - n18)
            struct.pack_into('<H', img, off, new); struct.pack_into('<H', img, o18 - 2, new18)
            size = new
        if TRACK != 18:                            # dort liest das DOS vor dem Schreiben die ID
            img[off + 2:off + 2 + size] = junk()[:size]
        g64.write_bytes(img)
        assert check(img[off + 2:off + 2 + size], data)[0], 'the check must fail before writing'
        good = o.case == 'good'
        r = vt.vice(build.c64_program(o.start, o.link, geos=o.case != 'plaingaps')[0], src, g64, o.rpm, gate=good,
                    spoil=o.case == 'spoil', readonly=o.case == 'readonly', track=TRACK)
        out = g64.read_bytes()
        text = r.pop('screen')
        assert r.pop('read') == data

    def tracks(b):
        for h in range(84):
            p = struct.unpack_from('<I', b, 12 + 4 * h)[0]
            yield h, b[p + 2:p + 2 + struct.unpack_from('<H', b, p)[0]] if p else b''
    a, b = dict(tracks(img)), dict(tracks(out))
    changed = [h / 2 + 1 for h in a if a[h] != b[h]]
    want = dict(good=build.OK, badspeed=r['status'] if r['status'] in (build.E_GEOS, build.E_DATA) else -1,
                readonly=build.E_DISK, plaingaps=build.E_GEOS,
                spoil=build.E_DATA)[o.case]
    ok = r['status'] == want and changed == ([] if want == build.E_DISK else [TRACK])
    info = ''
    if o.case in ('good', 'spoil'):
        err, gap = check(b[2 * (TRACK - 1)], data)
        ok = ok and not err
        if o.raw:
            o.raw.write_bytes(b[2 * (TRACK - 1)] + data)
        info = f'track {len(b[2 * (TRACK - 1)])} bytes, closing gap {gap}, {err}'
    print('OK' if ok else 'FEHLER', o.case, o.rpm or '', r, 'changed tracks', changed, info)
    if not good or not ok:
        print('\n'.join('    ' + x for x in text.split('\n')[-16:]))
    sys.exit(not ok)
