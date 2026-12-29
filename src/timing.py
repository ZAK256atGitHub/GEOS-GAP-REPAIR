"""Taktmodell: ein Taktplan je Zone (26, 28, 30 oder 32 Takte pro Byte)."""
# Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
import functools, itertools
RATIO = 1e6 / 985248          # Laufwerkstakte je Takt des PAL-C64
ROWS = 16
MAX_SLOW = 50
SYNC2 = 6                     # $FF vor dem Datenblock
# Ergebnis von taktplan.py: 520 Takte, 16 Live-Bytes, 4 Pufferbytes
PLAN = ('R s R s s s R s R W R s R s s s R s R W ldx R s R s s s R stx s R W R s R s s s R s R W R s '
        'R s s s R ldx s R W R s R s s s R s R W R stx s R s s s R s R W R s R s s s R ldx s R W R s R '
        's s s R s R W R s R s s s R s R W R s stx R s s s R jmp s R W R s R s s s R s R W R s R s s '
        's R s R W R ldx s R s s s R s R W R stx s R s s s R s R W R s R s s s R s R W dey bpl').split()
CYC = dict(R=4, s=2, W=4, ldx=4, stx=4, jmp=3, dey=2, bpl=3, nop=2)
# Ergebnisse von zonenplan.py fuer die langsameren Zonen; IDLES: so viele NOP darf der C64 einschieben
PLANS = {26: PLAN,
    28: ('jmp R s R s s s R s R W R s ldx R s s s R s R nop W R nop s R s s s R s stx R W R s R s s s R s R '
         'W nop nop nop nop R s R s s s R s R W R s ldx R s s s R s R nop W R nop s R s s s R s stx R W R s R s s '
         's R s R W nop nop nop nop R s R s s s R s R W R s ldx R s s s R s R nop W R nop s R s s s R s stx R W R '
         's R s s s R s R W nop nop nop nop R s R s s s R s R W R s ldx R s s s R s R nop W R nop s R s s s R s '
         'stx R W R s R s s s R s R W dey bpl').split(),
    30: ('jmp R s nop R s ldx s s R nop s R W nop R nop s R s s nop s R s stx R W nop R s R s s s R s R W R s nop R s '
         's s R s R W nop nop nop nop R s nop R s ldx s s R nop s R W nop R nop s R s s nop s R s stx R W nop R s R s s s '
         'R s R W R s nop R s s s R s R W nop nop nop nop R s nop R s ldx s s R nop s R W nop R nop s R s s nop s R s stx '
         'R W nop R s R s s s R s R W R s nop R s s s R s R W nop nop nop nop R s nop R s ldx s s R nop s R W nop R nop '
         's R s s nop s R s stx R W nop R s R s s s R s R W R s nop R s s s R s R W dey bpl').split(),
    32: ('jmp ldx R nop s R s s s R nop s R nop W nop R nop s R s s s R s nop R W R stx s R s s nop s R s nop R nop W R nop '
         's R s s nop s R s nop R W nop nop nop nop ldx R nop s R s s s R nop s R nop W nop R nop s R s s s R s nop R W R stx '
         's R s s nop s R s nop R nop W R nop s R s s nop s R s nop R W nop nop nop nop ldx R nop s R s s s R nop s R nop W nop '
         'R nop s R s s s R s nop R W R stx s R s s nop s R s nop R nop W R nop s R s s nop s R s nop R W nop nop nop nop ldx '
         'R nop s R s s s R nop s R nop W nop R nop s R s s s R s nop R W R stx s R s s nop s R s nop R nop W R nop s R '
         's s nop s R s nop R W dey bpl').split()}
IDLES = {26: 0, 28: 5, 30: 5, 32: 5}
assert all(sum(CYC[k] for k in p) == 20 * slot for slot, p in PLANS.items())


def entry(plan=PLAN):
    """Einsprung: der Anfang des Live-Bytes, in dem das letzte Pufferbyte (STX) geschrieben wird."""
    stx = max(k for k, x in enumerate(plan) if x == 'stx')
    w = max(k for k in range(stx) if plan[k] == 'W')
    assert max(k for k, x in enumerate(plan) if x == 'ldx') < w
    return w + 1


def trace(plan=PLAN):
    """Ablauf eines Sektors ab dem Einsprung: Lesezeiten, Speicherzeiten und was gespeichert wird:
    ('X',) = Startwert von X, ('L', n) = Live-Byte n, ('B', Spalte, Zeile) = Pufferbyte."""
    t, reads, stores, what, y, x, live, col = 0, [], [], [], ROWS, ('X',), 0, 0
    pc = entry(plan)
    while True:
        k = plan[pc]
        if k == 'R':
            reads.append(t + 3)
        elif k == 'W':
            stores.append(t + 3); what.append(('L', live)); live += 1
        elif k == 'stx':
            stores.append(t + 3); what.append(x)
        elif k == 'ldx':
            x = ('B', col, y); col = (col + 1) % 4
        elif k == 'dey':
            y -= 1
        t += CYC[k]
        pc = (pc + 1) % len(plan)
        if k == 'bpl' and y < 0:
            return reads, stores, what, t - 1        # Sprung nicht ausgefuehrt: 1 Takt weniger


@functools.lru_cache(None)
def transitions(state, idle=0):
    """Befehlsfolgen des C64 von einer Ausgabe zur naechsten.
    state = (A, X, geladen): A = (Paar bereit, zweites Paar in Bit 7/6, halb geschoben), X = Paar,
    Paare relativ zur naechsten Ausgabe, geladen = Bitmaske. LDA kann zwei Bitpaare auf einmal laden,
    ALR #$C0 und LSR holen das zweite nach vorn. Ergebnis: (Takte, Zustand, Zusatztakte, Befehle)."""
    best, todo = {}, [(0, state, 0, ())]
    dec = lambda v: None if v is None else v - 1
    def done(d, s, extra, ops):
        if (d, s) not in best or extra < best[d, s][0]:
            best[d, s] = extra, ops
    while todo:
        d, (A, X, mask), extra, ops = todo.pop()
        if d > 14:
            continue
        if A and A[0] == 0:
            done(d + 4, (None if A[1] is None else (None, A[1] - 1, 0), dec(X), mask >> 1), extra, ops + (('sta',),))
        if X == 0:
            done(d + 4, (A and (dec(A[0]), dec(A[1]), A[2]), None, mask >> 1), extra, ops + (('stx',),))
        if A and A[0] is None:
            todo.append((d + 2, ((A[1], None, 0) if A[2] else (None, A[1], 1), X, mask), extra,
                         ops + (('lsr',) if A[2] else ('alr',),)))
        free = [p for p in range(5) if not mask >> p & 1][:3]
        for slow in (0, 1) if not extra else (0,):          # +1 Takt: Zugriff ueber die Seitengrenze
            if A is None:
                for p, q in [(free[0], None), (free[1], None)] + [(free[0], q) for q in free[1:]]:
                    todo.append((d + 4 + slow, ((p, q, 0), X, mask | 1 << p | (0 if q is None else 1 << q)),
                                 extra + slow, ops + (('lda', p, q, slow),)))
            if X is None:
                for p in free[:2]:
                    todo.append((d + 4 + slow, (A, p, mask | 1 << p), extra + slow, ops + (('ldx', p, None, slow),)))
    for (d, s), (extra, ops) in list(best.items()):          # bis zu idle NOP vor der Ausgabe
        for k in range(1, idle + 1):
            done(d + 2 * k, s, extra, ops[:-1] + (('nop',),) * k + ops[-1:])
    return tuple((d, s, e, o) for (d, s), (e, o) in best.items())


def c64_schedule(offset, reads, idle=0, at_least=None):
    """Befehlsfolge des C64 fuer einen Sektor. Ergebnis (Reserve, Plan), Plan = Liste
    (Zeit der Ausgabe in C64-Takten, Takte seit der vorigen Ausgabe, Befehle)."""
    empty = (None, None, 0)

    def solve(m):
        c0 = int((reads[0] - offset) / RATIO)
        cur = {(c, empty): (0, None, None) for c in range(max(1, c0 - 34), c0)}
        layers, prev = [], -1e9
        for rd in reads:
            new = {}
            for (c, s), (cost, _, _) in cur.items():
                for d, s2, extra, ops in transitions(s, idle):
                    if prev + m <= offset + (c + d) * RATIO <= rd - m:
                        k = c + d, s2
                        if k not in new or cost + extra < new[k][0]:
                            new[k] = cost + extra, (c, s), ops
            if not new:
                return None
            layers.append(new); cur, prev = new, rd
        ends = [k for k in cur if k[1] == empty]
        if not ends:
            return None
        k, path = min(ends, key=lambda k: cur[k][0]), []
        for lay in reversed(layers):
            _, old, ops = lay[k]
            path.append((k[0], k[0] - old[0], ops)); k = old
        return path[::-1]

    if at_least is not None:                         # nur Ja/Nein fuer die Suche
        return solve(at_least) is not None
    lo, hi, best = 0.0, 4.0, None
    for _ in range(8):
        mid = (lo + hi) / 2
        s = solve(mid)
        if s:
            lo, best = mid, s
        else:
            hi = mid
    # Lange Zugriffe brauchen je einen eigenen Tabellenplatz: lieber etwas weniger Reserve
    while best and sum(op[3] for _, _, ops in best for op in ops if op[0] in ('lda', 'ldx')) > MAX_SLOW:
        lo -= 0.05
        best = solve(lo)
    return lo, best


# Einrasten: Das Laufwerk schaltet DATA zu den Zeiten EDGES, der C64 fragt erst in einer Schleife
# (7 Takte) ab und halbiert dann seine Unsicherheit. DIFF: Zeitunterschied der beiden Zweige.
EDGES = (0, 18, 32, 46, 60, 70)
DIFF = (4, 2, 1, 1)


def c64_sync_model(first_read, gaps, edges=EDGES, diff=DIFF):
    t = first_read + 3
    for i, d in enumerate(diff):
        rd = t + gaps[i] + 3
        seen = rd * RATIO >= edges[i + 1]
        t = rd + 1 + (3 if seen else 3 + d)
    return t


def tune_sync(edges=EDGES, diff=DIFF):
    """Beste Wartezeiten: Schritt fuer Schritt, je Stufe die Streuung am kleinsten."""
    phases = [i / 40 for i in range(281)]
    best = None
    pads = [0] + list(range(2, 16))
    for gaps in itertools.product(pads, repeat=len(diff)):
        t = 7 + 3
        ok = True                                    # Abtastung nur in der Naehe der Flanke pruefen
        for i, g in enumerate(gaps):
            lo_rd = t - 7 + g + 3
            if not -1 <= edges[i + 1] / RATIO - lo_rd <= 8:
                ok = False; break
            t += g + 4 + 3
        if not ok:
            continue
        ts = [c64_sync_model(p, gaps, edges, diff) for p in phases[::8]]
        key = max(ts) - min(ts)
        if best is None or key < best[0]:
            ts = [c64_sync_model(p, gaps, edges, diff) for p in phases]
            key = max(ts) - min(ts)
            if best is None or key < best[0]:
                best = key, gaps, min(ts), max(ts)
    return best[1:] if best else None


if __name__ == '__main__':
    print('Einrasten', tune_sync())
    for slot, p in PLANS.items():
        r, s, w, end = trace(p)
        d = [x - slot * i for i, x in enumerate(s)]
        print(slot, 'Bytes', len(s), 'Bitpaare', len(r), 'Schreiben', min(d), max(d), 'Reserve',
              min(round(c64_schedule(-60 + o / 3, r, IDLES[slot])[0], 3) for o in range(3)))
