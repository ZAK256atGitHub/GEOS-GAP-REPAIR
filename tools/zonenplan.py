#!/usr/bin/env python3
"""Sucht die Taktplaene fuer die Zonen mit 28, 30 und 32 Takten pro Byte.

Anders als bei 26 Takten (taktplan.py) bleibt hier Zeit uebrig. Deshalb sind alle vier Gruppen der
Schleife gleich: 4 Live-Bytes, 1 Pufferbyte, NOPs zum Auffuellen und am Ende 8 Takte fuer
DEY BPL JMP (in den ersten drei Gruppen 4 NOPs). Gesucht wird durch zufaelliges Verschieben."""
import sys, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'src'))
import multiprocessing as mp, random, sys, time
import timing as t

LIVE = 'R s R s s s R s R W'.split()
GROUP = LIVE * 4
IDLE = 5
SPARE = 8                                      # Reserve fuer die Schreibzeitpunkte


def tokens(state):
    ldx, stx, nops = state
    out = []
    for i in range(41):
        out += ['ldx'] * (i == ldx) + ['stx'] * (i == stx) + ['nop'] * nops.count(i)
        if i < 40:
            out.append(GROUP[i])
    return out


def times(tok, slot):
    now, reads, stores = 0, [], []
    for k in tok:
        if k == 'R':
            reads.append(now + 3)
        if k in ('W', 'stx'):
            stores.append(now + 3)
        now += t.CYC[k]
    return reads, stores, now


def valid(state, slot):
    ldx, stx, nops = state
    w = [9, 19, 29, 39]
    j = sum(stx > x for x in w)                # Live-Bytes vor dem Pufferbyte
    if j not in (1, 2) or ldx > w[j - 1]:
        return False
    _, stores, _ = times(tokens(state), slot)
    d = [s - slot * i for i, s in enumerate(stores)]
    return max(d) - min(d) <= slot - SPARE


def good(state, slot, m):
    r = times(tokens(state), slot)[0]
    reads = [x + 5 * slot * g for g in range(3) for x in r]
    return all(t.c64_schedule(-60 + o, reads, IDLE, m) for o in (0, .5))


def plan(state):
    g = tokens(state)
    return ['jmp'] + (g + ['nop'] * 4) * 3 + g + ['dey', 'bpl']


def climb(a):
    slot, seed, limit = a
    rng, stop = random.Random(seed), time.monotonic() + limit
    n = (5 * slot - 136) // 2
    best, m = None, 1.0
    while time.monotonic() < stop:
        if best is None or rng.random() < 0.02:
            new = rng.randrange(20), rng.randrange(10, 30), [rng.randrange(41) for _ in range(n)]
        else:
            ldx, stx, nops = best[0], best[1], list(best[2])
            for _ in range(rng.choice((1, 1, 2, 3))):
                k = rng.randrange(n + 2)
                if k == n:
                    ldx = max(0, min(28, ldx + rng.randint(-4, 4)))
                elif k == n + 1:
                    stx = max(10, min(29, stx + rng.randint(-4, 4)))
                else:
                    nops[k] = max(0, min(40, nops[k] + rng.randint(-6, 6)))
            new = ldx, stx, nops
        if valid(new, slot) and good(new, slot, m + 0.03):
            best = new
            while good(new, slot, m + 0.03):
                m += 0.03
    return m, slot, best and plan(best)


def whole(a):
    m, slot, p = a
    reads = t.trace(p)[0]
    return min(t.c64_schedule(-60 + o / 3, reads, IDLE)[0] for o in range(3)), m, slot, p


if __name__ == '__main__':
    limit = float(sys.argv[1]) if len(sys.argv) > 1 else 50
    with mp.get_context('fork').Pool(9) as pool:
        res = [r for r in pool.map(climb, [(s, i, limit) for i in range(3) for s in (28, 30, 32)], 1) if r[2]]
        for full, m, slot, p in sorted(pool.map(whole, res, 1), key=lambda r: (r[2], -r[0])):
            print(slot, f'Gruppe {m:.2f} Sektor {full:.2f}', ' '.join(p), flush=True)
