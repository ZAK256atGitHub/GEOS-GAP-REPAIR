#!/usr/bin/env python3
"""Sucht den Taktplan der Schreibschleife: 4 Gruppen = 16 Live-Bytes + 4 Pufferbytes = 520 Takte.

Laufwerk und C64 werden gemeinsam optimiert.
Laufwerk, feste Folge je Live-Byte: R asl R asl asl asl R asl R sta. Dazwischen duerfen liegen:
4 x (LDX abs,Y ... STX $1C01), JMP, und am Ende DEY BPL.
C64: siehe timing.transitions(). 512 C64-Takte ohne Luecke entsprechen hier 520 Laufwerkstakten.
Gesucht: groesster Abstand m jeder Lesung zu den Ausgaben davor und danach. Die Kandidaten werden
danach mit dem echten PAL-Takt fuer einen ganzen Sektor nachgerechnet (timing.c64_schedule)."""
import sys, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'src'))
import multiprocessing as mp, sys
import timing as t

LIVE = [('R', 4), ('s', 2), ('R', 4), ('s', 2), ('s', 2), ('s', 2), ('R', 4), ('s', 2), ('R', 4), ('W', 4)]
BODY = LIVE * 16
R = 520 / 512
LIVES, BASE = [0], [0]
for _k, _c in BODY:
    LIVES.append(LIVES[-1] + (_k == 'W')); BASE.append(BASE[-1] + _c)
N = len(BODY)


def states():
    s0 = (None, None, 0)
    seen, todo = {s0}, [s0]
    while todo:
        for d, s, extra, ops in t.transitions(todo.pop()):
            if s not in seen:
                seen.add(s); todo.append(s)
    return sorted(seen, key=str)


STATES = states()


def forward(m, off, wlo, slack, origins, trail=None):
    """Alle erreichbaren Zustaende (X-Schritte, JMP, C64-Zeit, C64-Zustand) -> Bitmaske der Anfaenge."""
    lay = {}
    for n, (c, s) in enumerate(origins):
        lay[0, 0, c, s] = 1 << n

    def ok(i, x, j):
        """Darf X-Schritt x jetzt kommen?"""
        if x % 2:
            return okw(i, x, j) and (x < 7 or LIVES[i] == 14)     # letztes STX = erstes Byte des Sektors ($55)
        return x < 6 or LIVES[i] <= 13

    def okw(i, x, j):
        return wlo <= BASE[i] + 4 * x + 3 * j + 3 - (LIVES[i] + x // 2) * 26 <= wlo + 26 - slack

    def put(d, k, v, i, old, op):
        d[k] = d.get(k, 0) | v
        if trail is not None:
            trail.setdefault((i, k), (old, op))

    for i in range(N + 1):
        for j in (0, 1):                             # Zusatzbefehle vor Befehl i
            for x in range(8):
                for k, v in [q for q in lay.items() if q[0][0] == x and q[0][1] == j]:
                    if ok(i, x, j):
                        put(lay, (x + 1, j) + k[2:], v, i, (i, k), 'stx' if x % 2 else 'ldx')
            if j == 0:
                for k, v in [q for q in lay.items() if q[0][1] == 0]:
                    put(lay, (k[0], 1) + k[2:], v, i, (i, k), 'jmp')
        if i == N:
            return lay
        new, kind = {}, BODY[i][0]
        for k, v in lay.items():
            x, j, c, s = k
            if kind == 'R':
                q = BASE[i] + 4 * x + 3 * j + 3
                if off + c * R > q - m:
                    continue
                for d, s2, extra, _ in t.transitions(s):
                    if not extra and off + (c + d) * R >= q + m:
                        put(new, (x, j, c + d, s2), v, i + 1, (i, k), 'R')
            elif kind == 's' or okw(i, x, j):
                put(new, k, v, i + 1, (i, k), kind)
        lay = new
        if not lay:
            return lay


def job(a):
    m, off, wlo, slack = a
    origins = [(c, s) for c in range(-12, 4) for s in STATES if off + c * R <= 3 - m]
    lay = forward(m, off, wlo, slack, origins)
    plans = set()
    for n, (c, s) in enumerate(origins):
        if lay and lay.get((8, 1, c + 512, s), 0) >> n & 1:
            trail = {}
            forward(m, off, wlo, slack, [(c, s)], trail)
            k, plan = (N, (8, 1, c + 512, s)), []
            while k in trail:
                k, op = trail[k]
                plan.append(op)
            plans.add(' '.join(plan[::-1] + ['dey', 'bpl']))
    return a, sorted(plans)


def rate(plan):
    p = plan.split()
    try:
        reads, stores, what, end = t.trace(p)
        if what[0] != ('X',) or len(what) != 323:
            return -1, plan
        return min(t.c64_schedule(-60 + o / 5, reads)[0] for o in range(5)), plan
    except (ValueError, TypeError):
        return -1, plan


if __name__ == '__main__':
    lo = float(sys.argv[1]) if len(sys.argv) > 1 else 1.75
    jobs = [(m / 16, off / 8, w, slack) for m in range(int(lo * 16), 40) for slack in (8, 7, 6, 5)
            for w in range(2, 26) for off in range(8)]
    found = {}
    with mp.get_context('fork').Pool(8) as pool:
        for (m, off, w, slack), plans in pool.imap_unordered(job, jobs, 4):
            for p in plans:
                found[p] = max(found.get(p, (0, 0)), (m, slack))
        print(len(found), 'Kandidaten; Modell:', sorted(set(found.values()))[-6:], flush=True)
        some = sorted(found, key=lambda p: (-found[p][0], -found[p][1]))[:250]
        for mm, p in sorted(pool.imap_unordered(rate, some), reverse=True)[:4]:
            print(f'Sektor {mm:.3f}, Modell und Schreibreserve {found[p]}: {p}')
