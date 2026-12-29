#!/usr/bin/env python3
"""Fehlerhafte Sektoren je Verschiebung von Schreibzeitpunkt (--start) und Uebertragung (--link) zaehlen."""
import sys, pathlib; sys.path[:0] = [str(pathlib.Path(__file__).resolve().parents[1] / d) for d in ('src', 'tests')]
import argparse, functools, multiprocessing as mp, random
import build, vice_test as vt


@functools.lru_cache(None)
def program(st, ln, ppm):
    return build.c64_program(st, ln, ppm=ppm)[0]


def job(a):
    st, ln, seed, track = a
    try:
        r = vt.run(program(st, ln, o.ppm), random.Random(seed), track=track)
        return a, len(r['bad']), r['status'], r['rest_ok'], r['lage']
    except Exception as e:
        return a, 99, repr(e)[:60], None, None


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('--start', type=int, nargs='+', default=[0])
    ap.add_argument('--link', type=float, nargs='+', default=[0])
    ap.add_argument('--track', type=int, nargs='+', default=[13])
    ap.add_argument('--ppm', type=float, default=0)
    ap.add_argument('-n', type=int, default=1)
    ap.add_argument('--seed', type=int, default=1)
    o = ap.parse_args()
    jobs = [(s, l, o.seed + i, t) for t in o.track for s in o.start for l in o.link for i in range(o.n)]
    if len(o.start) * len(o.link) == 1:            # einmal bauen, bevor die Prozesse starten
        program(o.start[0], o.link[0], o.ppm)
    res, lagen = {}, {}
    with mp.get_context('fork').Pool(8) as p:
        for (s, l, _, t), bad, st, rest, lg in p.imap_unordered(job, jobs):
            res.setdefault((t, s, l), []).append((bad, st, rest)); lagen.setdefault((t, s, l), set()).add(lg)
    for t in o.track:
        print(f'Spur {t}: schlechte Sektoren (Laeufe fehlerfrei/gesamt); Spalten = link', o.link)
        for s in o.start:
            row = []
            for l in o.link:
                v = res[t, s, l]
                good = sum(b == 0 and st == build.OK and rest for b, st, rest in v)
                row.append(f'{sum(b for b, _, _ in v):3d}({good}/{len(v)})')
            print(f'  start {s:+d}: ', ' '.join(row))
            print('     Lage:', *(sorted(lagen[t, s, l], key=str) for l in o.link))
    odd = {(st, rest) for v in res.values() for _, st, rest in v}
    print('Status/uebrige Spuren unveraendert:', sorted(odd, key=str))
