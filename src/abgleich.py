"""Automatischer Abgleich: misst vor dem Lesen, bei welcher Verschiebung (ganze C64-Takte) die
Uebertragung zwischen genau diesem C64 und diesem Laufwerk fehlerfrei ist, und nimmt die Mitte.

Das Laufwerk fuehrt dafuer dieselbe Schleife wie beim Schreiben aus (build.timed_part), legt die
Live-Bytes aber in 16 RAM-Zellen statt in $1C01. Der Kopf bleibt aus. Sichtbar sind jeweils die letzten
16 Live-Bytes; 17 Durchlaeufe mit 1 bis 17 Zeilen decken deshalb den ganzen Sektor ab.

Davor misst der C64 den Takt des Laufwerks (drive_clock): einmal beim Rechnen, einmal bei Zugriffen auf $1800. Nur wenn
beide Werte bei 1 MHz liegen, folgt der Abgleich. Grund eines Abbruchs in build.WHY, die Werte in kHz in build.KHZ."""
# Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
import random
import build
from texte import petscii
from asm6502 import Asm
from timing import CYC, ROWS, entry

PATTERNS = 2                               # Testsektoren
REPEAT, CONFIRM = 2, 4                     # Wiederholungen je Lage und zur Bestaetigung der Mitte
MINIMUM = 2                                # so viele gute Lagen nebeneinander muessen es sein
EXPLEN = (ROWS + 1) * 16                   # Sollwerte je Testsektor
CODE, EXPECT = 0x0300, 0x0800 - PATTERNS * EXPLEN
QUIT = 0xFF
KHZ_MIN, KHZ_MAX = 990, 1010               # so weit darf der Takt des Laufwerks von 1 MHz abweichen
W_NOANS, W_CLOCK, W_FEW = 1, 2, 3          # build.WHY: keine Antwort, falscher Takt, zu wenige gute Lagen
HEAD = 96                                  # so viele Byte am Anfang sind bei drive_test() in allen Zonen gleich


def drive_clock():
    """Taktmessung ab $0300: CLK ist low, solange eine Schleife mit bekannter Zahl von Takten laeuft. Rueckgabe: Code, Takte je Schleife"""
    a, cycles = Asm(CODE), []
    a.sei(); a.lda('#', 2); a.sta('abs', 0x1800)           # DATA low: bereit
    a.label('b0'); a.lda('abs', 0x1800); a.and_('#', 4); a.beq('b0')
    a.lda('#', 0); a.sta('abs', 0x1800)
    a.label('b1'); a.lda('abs', 0x1800); a.and_('#', 4); a.bne('b1')
    for n, (outer, inner) in enumerate(((51, 5), (28, 9))):
        a.ldx('#', 0); a.ldy('#', 8); a.label(f'p{n}'); a.dex(); a.bne(f'p{n}'); a.dey(); a.bne(f'p{n}')      # 10 ms: der C64 stellt seine Uhr
        a.lda('#', 8); a.sta('abs', 0x1800)
        a.ldy('#', outer); a.label(f'c{n}')
        if n:
            a.bit('abs', 0x1800)
        a.dex(); a.bne(f'c{n}'); a.dey(); a.bne(f'c{n}')
        a.lda('#', 0); a.sta('abs', 0x1800)
        cycles.append(2 + outer * (256 * inner - 1 + 5) - 1 + 2 + 4)
    a.cli(); a.rts()
    assert a.pc < CODE + 256                               # keine Schleife kreuzt eine Seitengrenze
    return a.link(), cycles


def test_sectors():
    rng = random.Random(1541)
    return [rng.randbytes(256) for _ in range(PATTERNS)]


def expected(zone):
    """Sollwerte: Zeile y, Platz k = Live-Byte, das nach einem Lauf mit Startwert y in Zelle k steht."""
    plan = zone.plan
    out = b''
    for raw in test_sectors():
        chk = 0
        for b in raw:
            chk ^= b
        block = build.gcr(b'\7' + raw + bytes([chk, 0, 0]))
        live = [block[i - zone.lead] for i, w in enumerate(zone.what) if w[0] == 'L']
        for y0 in range(ROWS + 1):
            cells, y, pc, n = [0] * 16, y0, entry(plan), 0
            while True:
                k = plan[pc]
                if k == 'W':
                    cells[plan[:pc].count('W')] = live[n]; n += 1
                y -= k == 'dey'
                pc = (pc + 1) % len(plan)
                if k == 'bpl' and y < 0:
                    break
            assert y0 < ROWS or n == len(live)
            out += bytes(cells)
    return out


def drive_test(zone):
    """Laeuft ab $0300 in den DOS-Puffern, gestartet mit M-E, kehrt mit RTS ins DOS zurueck."""
    for front in range(0, 40):
        a = Asm(CODE)
        try:
            _drive_test(a, zone, front)
        except AssertionError:                 # Sprung ueber eine Seitengrenze: etwas verschieben
            continue
        code = a.link()
        assert a.pc <= EXPECT, (hex(a.pc), hex(EXPECT))
        return code, a.labels
    raise SystemExit('Abgleich: Laufwerkscode passt nicht')


def _drive_test(a, zone, front):
    TMP = 0x0F                                 # Header-Kopie von Puffer 4, hier unbenutzt
    a.jmp('abs', 'begin')
    a.label('cells'); a.data(bytes(16)); a.label('dummy'); a.data([0])
    # Byte holen wie beim Vorpuffer: Startimpuls auf CLK, 8 Bit auf DATA, Abstand 18 Takte
    a.label('rx'); a.lda('abs', 0x1800); a.and_('#', 4); a.beq('rx')
    a.ldx('#', 9); a.nop(); a.nop()
    a.label('rxb'); a.lsr(); a.rorm('zp', TMP); a.nop(); a.lda('abs', 0x1800); a.dex(); a.bne('rxb')
    a.lda('zp', TMP); a.rts()
    assert a.labels['rx'] >> 8 == a.pc >> 8
    a.label('begin')
    a.sei(); a.lda('#', 2); a.sta('abs', 0x1800)           # DATA low: bereit
    a.label('b0'); a.lda('abs', 0x1800); a.and_('#', 4); a.beq('b0')
    a.lda('#', 0); a.sta('abs', 0x1800)
    a.label('b1'); a.lda('abs', 0x1800); a.and_('#', 4); a.bne('b1')
    a.label('t1'); a.jsr('abs', 'rx'); a.label('dst'); a.sta('abs', EXPECT)
    a.inc('abs', 'dst', 1); a.bne('t1'); a.inc('abs', 'dst', 2)
    a.lda('abs', 'dst', 2); a.cmp('#', 8); a.bne('t1')
    # --- ein Durchlauf: Startwert von Y, Adresse der Sollwerte; $FF = Ende
    a.label('main'); a.jsr('abs', 'rx'); a.bpl('go'); a.jmp('abs', 'quit'); a.label('go'); a.sta('abs', 'rows', 1)
    a.jsr('abs', 'rx'); a.sta('abs', 'want', 1); a.jsr('abs', 'rx'); a.sta('abs', 'want', 2)
    a.ldx('#', 15); a.lda('#', 0)
    a.label('cl'); a.sta('absx', 'cells'); a.dex(); a.bpl('cl')
    a.lda('#', 8); a.sta('abs', 0x1800)                    # CLK low: gleich kommt ein Sektor
    a.ldy('#', 100); a.label('w0'); a.dey(); a.bne('w0')   # 500 Takte, solange braucht der C64 dafuer nicht
    for _ in range(front):
        a.nop()
    build.timed_part(a, zone, 0, a.labels['cells'], a.labels['dummy'])
    a.label('exit')                                        # kurzer Lauf: warten, bis der C64 fertig ist
    a.lda('#', ROWS + 1); a.sec(); a.sbc('abs', 'rows', 1); a.tax()
    a.label('x1'); a.ldy('#', zone.slot * 4 + 2); a.label('x2'); a.dey(); a.bne('x2'); a.dex(); a.bne('x1')
    a.ldx('#', 15)
    a.label('c1'); a.lda('absx', 'cells'); a.label('want'); a.cmp('absx', 0); a.bne('bad'); a.dex(); a.bpl('c1')
    a.lda('#', 8); a.bne('res'); a.label('bad'); a.lda('#', 10)
    a.label('res'); a.sta('abs', 0x1800)                   # CLK low: fertig, DATA low: falsch
    a.ldy('#', 80); a.label('r1'); a.dey(); a.bne('r1')
    a.lda('#', 0); a.sta('abs', 0x1800); a.jmp('abs', 'main')
    a.label('quit'); a.cli(); a.rts()


def module(L):
    """C64-Teil, liegt ab build.MODULE. L = Labels des Hauptprogramms. Rueckgabe in A: 0 = gut."""
    a = Asm(build.MODULE)
    ptr, tp, cnt, sec, acc, pos, blk = 0xFB, 0xFD, 0x03, 0x04, 0x06, 0x0F, 0x10
    row, rep, shift, sp = 0x11, 0x12, 0x13, 0x14
    IDLE, CLK, DAT, S = build.IDLE, build.CLK, build.DAT, build.SHIFTS
    tests = [drive_test(z)[0] for z in build.ZONES]
    assert len({t[:HEAD] for t in tests}) == 1
    clock, cycles = drive_clock()
    PHASE = 0x15                               # 0 = Taktmessung, 1 = Abgleich

    def say(name):
        a.lda('#', name + '_lo'); a.ldy('#', name + '_hi'); a.jsr('abs', L['print'])

    def load(code, blocks, error):
        a.lda('#', code + '_lo'); a.sta('zp', ptr); a.lda('#', code + '_hi'); a.sta('zp', ptr + 1); a.ldy('#', blocks)
        a.lda('#', CODE & 255); a.ldx('#', CODE >> 8); a.jsr('abs', L['mwsend']); a.bcs(error)

    def launch():
        a.lda('#', 1); a.sta('zp', blk); a.lda('#', 'me_lo'); a.ldy('#', 'me_hi'); a.jsr('abs', L['send'])
    a.jmp('abs', 'start'); a.jmp('abs', 'show')            # MODULE = messen, MODULE + 3 = Messwerte zeigen
    a.lda('#', 1); a.bne('st1')                            # MODULE + 6 = nur der Laufwerkstest (Takt), braucht keine Diskette

    a.label('start'); a.lda('#', 0); a.label('st1'); a.sta('abs', 'only')
    a.lda('#', 0xFF); a.sta('abs', build.LAGE)       # $FF = keine Lage gewaehlt
    a.lda('#', 0); a.ldx('#', build.KHZ + 3 - build.GOODT); a.label('z0'); a.sta('absx', build.GOODT); a.dex(); a.bpl('z0'); a.sta('zp', PHASE)
    a.tsx(); a.stx('zp', sp)
    a.jsr('abs', L['open15']); a.bcs('nodrv')
    a.lda('#', 1); a.sta('zp', blk); a.lda('#', L['init'] & 255); a.ldy('#', L['init'] >> 8); a.jsr('abs', L['send']); a.bcs('nodrv')
    load('clock', -(-len(clock) // 32), 'nodrv'); launch(); a.bcs('nodrv')
    a.jsr('abs', 'quiet'); a.jmp('abs', 'measure')
    a.label('nodrv'); a.lda('#', build.E_SOURCE); a.sta('abs', 'result'); a.jmp('abs', 'le1')

    # --- Ruhe wie beim Schreiben: kein IRQ, Bildschirm aus. Dann warten, bis das Laufwerk bereit ist
    a.label('quiet')
    a.sei()
    a.lda('#', 0); a.sta('abs', 0xD015)
    a.lda('abs', 0xD011); a.and_('#', 0x6F); a.sta('abs', 0xD011)
    a.lda('#', IDLE); a.sta('abs', 0xDD00)
    for n, name in enumerate(('vback', 'vtime')):
        a.lda('#', f'{name}_lo'); a.sta('abs', L[name]); a.lda('#', f'{name}_hi'); a.sta('abs', L[name], 1)
    a.ldy('#', 40); a.label('q1'); a.ldx('#', 0); a.label('q2'); a.dex(); a.bne('q2'); a.dey(); a.bne('q1')
    a.label('q3'); a.dex(); a.bne('q4'); a.dey(); a.beq('qx')
    a.label('q4'); a.bit('abs', 0xDD00); a.bmi('q3')
    a.lda('#', CLK); a.sta('abs', 0xDD00)
    a.label('q5'); a.dex(); a.bne('q7'); a.dey(); a.beq('qx')
    a.label('q7'); a.bit('abs', 0xDD00); a.bpl('q5')
    a.lda('#', IDLE); a.sta('abs', 0xDD00); a.rts()
    a.label('qx'); a.jmp('abs', 'broken')

    # --- Takt des Laufwerks: Dauer beider Schleifen mit CIA 2 messen, Ergebnis nach el0 und el1 (je 3 Byte)
    a.label('measure')
    for n in range(2):
        a.ldx('#', 3 * n); a.jsr('abs', 'meas')
    for n in range(2):
        a.ldx('#', 3 * n); a.ldy('#', 4 * n); a.jsr('abs', 'khz')
        a.lda('zp', row); a.sta('abs', build.KHZ + 2 * n); a.lda('zp', rep); a.sta('abs', build.KHZ + 2 * n + 1)
    a.ldx('#', 2)                                          # beide zwischen KHZ_MIN und KHZ_MAX?
    a.label('v1'); a.sec(); a.lda('absx', build.KHZ); a.sbc('#', KHZ_MIN & 255); a.tay()
    a.lda('absx', build.KHZ + 1); a.sbc('#', KHZ_MIN >> 8); a.bne('v2'); a.cpy('#', KHZ_MAX - KHZ_MIN + 1); a.bcs('v2')
    a.dex(); a.dex(); a.bpl('v1'); a.bmi('v3')
    a.label('v2'); a.lda('#', W_CLOCK); a.jmp('abs', 'fail')
    a.label('v3'); a.lda('abs', 'only'); a.beq('v5'); a.lda('#', 0); a.jmp('abs', 'leave')
    a.label('v5'); load('head', HEAD // 32, 'nodrv2')
    a.ldx('abs', L['zidx']); a.lda('absx', 'tlo'); a.sta('zp', ptr); a.lda('absx', 'thi'); a.sta('zp', ptr + 1)
    a.lda('absx', 'tn'); a.tay(); a.lda('#', CODE + HEAD & 255); a.ldx('#', CODE + HEAD >> 8); a.jsr('abs', L['mwsend']); a.bcs('nodrv2')
    launch(); a.bcc('v4')
    a.label('nodrv2'); a.jmp('abs', 'nodrv')
    a.label('v4'); a.inc('zp', PHASE); a.jsr('abs', 'quiet')
    a.lda('#', 0x36); a.sta('zp', 1)
    a.ldy('#', 40); a.label('q6'); a.dey(); a.bne('q6')
    a.jmp('abs', 'values')

    a.label('meas')
    a.lda('#', 0); a.sta('abs', 0xDD0E); a.lda('#', 0xFF)
    for r in range(4, 8):
        a.sta('abs', 0xDD00 + r)
    a.lda('#', 0x59); a.sta('abs', 0xDD0F)                 # Timer B zaehlt die Unterlaeufe von Timer A
    a.stx('zp', pos); a.ldx('#', 0); a.ldy('#', 0); a.lda('#', 0x11)
    a.label('t0'); a.bit('abs', 0xDD00); a.bvc('t3'); a.dex(); a.bne('t0'); a.dey(); a.bne('t0'); a.label('t9'); a.jmp('abs', 'broken')
    a.label('t3'); a.sta('abs', 0xDD0E); a.lda('#', 0)
    a.label('t4'); a.bit('abs', 0xDD00); a.bvs('t5'); a.dex(); a.bne('t4'); a.dey(); a.bne('t4'); a.beq('t9')
    a.label('t5'); a.sta('abs', 0xDD0E); a.ldx('zp', pos)
    for r in range(3):
        a.lda('abs', 0xDD04 + r); a.eor('#', 0xFF); a.sta('absx', 'el', r)
    a.rts()

    # --- kHz = (Takte der Schleife * C64-Takt in kHz) / gemessene C64-Takte, durch Abziehen. Ergebnis in row/rep
    a.label('khz')
    for r in range(3):
        a.lda('absx', 'el', r); a.sta('zp', (cnt, sec, acc)[r])
    a.lda('abs', 0x02A6); a.bne('d0'); a.tya(); a.ora('#', 8); a.tay()             # 0 = NTSC
    a.label('d0')
    for r in range(4):
        a.lda('absy', 'konst', r); a.sta('zp', (ptr, ptr + 1, tp, tp + 1)[r])
    a.lda('#', 0); a.sta('zp', row); a.sta('zp', rep)
    a.label('d1'); a.sec()
    for r in range(3):
        a.lda('zp', (ptr, ptr + 1, tp)[r]); a.sbc('zp', (cnt, sec, acc)[r]); a.sta('zp', (ptr, ptr + 1, tp)[r])
    a.lda('zp', tp + 1); a.sbc('#', 0); a.sta('zp', tp + 1); a.bcc('d9')
    a.inc('zp', row); a.bne('d1'); a.inc('zp', rep); a.lda('zp', rep); a.cmp('#', 0x27); a.bne('d1')       # hoechstens 9984
    a.label('d9'); a.rts()

    a.label('values')
    # --- Sollwerte senden
    a.ldx('abs', L['zidx']); a.lda('absx', 'elo'); a.sta('zp', ptr); a.lda('absx', 'ehi'); a.sta('zp', ptr + 1)
    a.lda('#', PATTERNS * EXPLEN & 255); a.sta('zp', cnt); a.lda('#', PATTERNS * EXPLEN >> 8); a.sta('zp', blk)
    a.label('e1'); a.ldy('#', 0); a.lda('indy', ptr); a.jsr('abs', 'tx')
    a.inc('zp', ptr); a.bne('e2'); a.inc('zp', ptr + 1); a.label('e2')
    a.lda('zp', cnt); a.bne('e3'); a.dec('zp', blk); a.label('e3'); a.dec('zp', cnt)
    a.lda('zp', cnt); a.ora('zp', blk); a.bne('e1')
    a.lda('#', 0x38); a.sta('abs', 0xDD02)
    # --- alle Lagen durchprobieren
    a.lda('#', 2 * S); a.sta('zp', shift)
    a.label('s1'); a.lda('#', REPEAT); a.jsr('abs', 'try'); a.ldx('zp', shift); a.sta('absx', build.GOODT)
    a.dec('zp', shift); a.bpl('s1')
    # laengste Folge guter Lagen: pos = Ende + 1, blk = Laenge
    a.ldx('#', 0); a.stx('zp', blk); a.stx('zp', cnt); a.stx('zp', pos)
    a.label('f1'); a.lda('absx', build.GOODT); a.bne('f2'); a.sta('zp', cnt); a.beq('f3')
    a.label('f2'); a.inc('zp', cnt); a.lda('zp', cnt); a.cmp('zp', blk); a.bcc('f3'); a.beq('f3')
    a.sta('zp', blk); a.stx('zp', pos)
    a.label('f3'); a.inx(); a.cpx('#', 2 * S + 1); a.bne('f1')
    a.lda('zp', blk); a.cmp('#', MINIMUM); a.bcc('few')
    # Mitte = Ende - (Laenge - 1) / 2; bei gerader Laenge die Lage, die naeher an 0 ist
    a.sec(); a.sbc('#', 1); a.lsr(); a.sta('zp', cnt); a.bcc('g1')
    a.lda('zp', pos); a.sec(); a.sbc('zp', cnt); a.cmp('#', S + 1); a.bcc('g1'); a.inc('zp', cnt)
    a.label('g1'); a.lda('zp', pos); a.sec(); a.sbc('zp', cnt); a.sta('zp', shift)
    a.lda('#', CONFIRM); a.jsr('abs', 'try'); a.beq('few')
    a.lda('#', 0); a.beq('leave')
    a.label('few'); a.lda('#', W_FEW); a.bne('fail')
    a.label('broken'); a.lda('#', W_NOANS)
    a.label('fail'); a.sta('abs', build.WHY); a.ldx('zp', sp); a.txs(); a.lda('#', build.E_CAL)
    a.label('leave'); a.sta('abs', 'result')
    a.lda('#', 0x3F); a.sta('abs', 0xDD02); a.lda('#', IDLE); a.sta('abs', 0xDD00)
    a.ldy('#', 200); a.label('l0'); a.nop(); a.nop(); a.nop(); a.dey(); a.bne('l0')
    a.lda('zp', PHASE); a.beq('le1'); a.lda('#', QUIT); a.jsr('abs', 'tx')
    a.label('le1'); a.lda('#', 0x37); a.sta('zp', 1)
    a.lda('#', L['back1'] & 255); a.sta('abs', L['vback']); a.lda('#', L['back1'] >> 8); a.sta('abs', L['vback'], 1)
    a.lda('#', L['exit'] & 255); a.sta('abs', L['vtime']); a.lda('#', L['exit'] >> 8); a.sta('abs', L['vtime'], 1)
    a.lda('abs', 0xD011); a.and_('#', 0x7F); a.ora('#', 0x10); a.sta('abs', 0xD011); a.cli()
    # Antwortet das Laufwerk nicht, wuerde das KERNAL beim Schliessen endlos warten: nur die Dateitabelle leeren
    a.lda('abs', build.WHY); a.cmp('#', W_NOANS); a.beq('le2'); a.jsr('abs', L['shut']); a.jmp('abs', 'le3')
    a.label('le2'); a.jsr('abs', 0xFFE7); a.label('le3')
    a.lda('abs', 'result'); a.bne('l9')
    # --- Ergebnis fuer Anzeige und Fehlersuche: PEEK(681) = Lage + 4, PEEK(682) = Zahl der guten Lagen
    a.lda('zp', shift); a.sta('abs', build.LAGE); a.lda('zp', blk); a.sta('abs', build.GUTE); a.lda('#', 0)
    a.label('l9'); a.rts()

    # --- Lage 'shift' (0 = -4) mit A Wiederholungen pruefen: A = 1 gut, 0 schlecht
    a.label('try')
    a.sta('zp', rep)
    a.lda('abs', L['zslide']); a.sec(); a.sbc('zp', shift); a.clc(); a.adc('#', S); a.sta('abs', L['goslide'], 1)
    a.lda('#', L['slide'] >> 8); a.sta('abs', L['goslide'], 2)
    a.label('y0'); a.lda('#', PATTERNS - 1); a.sta('zp', pos)
    a.label('y1'); a.lda('#', ROWS); a.sta('zp', row)
    a.label('y2'); a.jsr('abs', 'run'); a.bcs('y9')
    a.dec('zp', row); a.bpl('y2'); a.dec('zp', pos); a.bpl('y1'); a.dec('zp', rep); a.bne('y0')
    a.lda('#', 1); a.rts()
    a.label('y9'); a.lda('#', 0); a.rts()

    # --- ein Durchlauf mit Testsektor pos und Startwert row; Carry = falsch
    a.label('run')
    a.ldy('#', 0); a.ldx('#', 0)
    a.label('r1'); a.bit('abs', 0xDD00); a.bvs('r2'); a.dex(); a.bne('r1'); a.dey(); a.bne('r1'); a.jmp('abs', 'broken')
    a.label('r2'); a.ldy('#', 20); a.label('r3'); a.dey(); a.bne('r3')
    a.lda('zp', row); a.jsr('abs', 'tx')
    a.lda('zp', row); a.asl(); a.asl(); a.asl(); a.asl(); a.sta('zp', tp); a.lda('#', 0); a.adc('#', 0); a.sta('zp', tp + 1)
    a.ldx('zp', pos); a.clc(); a.lda('zp', tp); a.adc('absx', 'plo'); a.php(); a.jsr('abs', 'tx'); a.plp()
    a.lda('zp', tp + 1); a.adc('absx', 'phi'); a.jsr('abs', 'tx')
    a.lda('zp', pos); a.sta('zp', sec); a.jmp('abs', L['ws'])
    a.label('mret')
    a.ldy('#', 0); a.ldx('#', 0)
    a.label('m1'); a.bit('abs', 0xDD00); a.bvc('m2'); a.dex(); a.bne('m1'); a.dey(); a.bne('m1'); a.jmp('abs', 'broken')
    a.label('m2'); a.nop(); a.nop(); a.nop(); a.nop(); a.lda('abs', 0xDD00); a.eor('#', 0x80); a.asl(); a.rts()

    # --- ein Byte senden wie beim Vorpuffer; X bleibt
    a.label('tx'); a.sta('zp', acc)
    a.lda('#', CLK); a.sta('abs', 0xDD00)
    for _ in range(8):
        a.lsrm('abs', acc); a.lda('#', 0x38); a.ror(); a.lsr(); a.lsr(); a.sta('abs', 0xDD00)
    a.pad(14); a.lda('#', IDLE); a.sta('abs', 0xDD00)
    a.ldy('#', 14); a.label('tg'); a.dey(); a.bne('tg'); a.rts()

    a.label('me'); a.data(b'\x05M-E' + CODE.to_bytes(2, 'little'))
    a.label('result'); a.data([0]); a.label('only'); a.data([0]); a.label('el'); a.data(bytes(6))
    a.label('konst')                           # PAL, NTSC; eine halbe Einheit dazu, damit gerundet wird
    for mhz in (985.248, 1022.727):
        for c in cycles:
            a.data(round(c * (mhz + 0.5)).to_bytes(4, 'little'))

    # --- Zeile mit den Messwerten ab dem Cursor; ohne Messung nichts
    a.label('show')
    a.lda('abs', build.KHZ + 2); a.ora('abs', build.KHZ + 3); a.beq('h9')
    say('t_takt'); a.ldx('#', 0); a.jsr('abs', 'mhz'); say('t_bus'); a.ldx('#', 2); a.jsr('abs', 'mhz'); say('t_mhz')
    a.label('h9'); a.rts()
    a.label('mhz')                             # 1,234 aus kHz (unter 10000) in KHZ + X
    a.lda('absx', build.KHZ); a.sta('zp', cnt); a.lda('absx', build.KHZ + 1); a.sta('zp', sec); a.ldx('#', 3)
    a.label('h1'); a.ldy('#', 0x30)
    a.label('h2'); a.sec(); a.lda('zp', cnt); a.sbc('absx', 'zlo'); a.pha(); a.lda('zp', sec); a.sbc('absx', 'zhi'); a.bcc('h3')
    a.sta('zp', sec); a.pla(); a.sta('zp', cnt); a.iny(); a.bne('h2')
    a.label('h3'); a.pla(); a.tya(); a.jsr('abs', 0xFFD2)
    a.cpx('#', 3); a.bne('h4'); a.lda('#', 0x2C); a.jsr('abs', 0xFFD2)
    a.label('h4'); a.dex(); a.bpl('h1'); a.rts()
    a.label('zlo'); a.data(10 ** i & 255 for i in range(4)); a.label('zhi'); a.data(10 ** i >> 8 for i in range(4))
    for name, t in (('t_takt', 'Takt '), ('t_bus', ' MHz, Buszugriff '), ('t_mhz', ' MHz')):
        a.label(name); a.data(petscii(name, t))
    a.label('clock'); a.data(clock + bytes(-len(clock) % 32))
    a.label('head'); a.data(tests[0][:HEAD]); tests = [t[HEAD:] for t in tests]
    a.label('plo'); a.data((EXPECT + i * EXPLEN) & 255 for i in range(PATTERNS))
    a.label('phi'); a.data((EXPECT + i * EXPLEN) >> 8 for i in range(PATTERNS))
    code_len = a.pc - build.MODULE
    a.label('tn'); a.data(-(-len(t) // 32) for t in tests)
    tabs = ('tlo', 'thi', 'elo', 'ehi')
    for t in tabs:
        a.label(t); a.data(bytes(4))
    where = {}
    for i, z in enumerate(build.ZONES):
        e = expected(z)
        if e not in where:
            where[e] = a.pc; a.data(e)
        a.out[a.labels['elo'] - build.MODULE + i], a.out[a.labels['ehi'] - build.MODULE + i] = where[e] & 255, where[e] >> 8
    for i, t in enumerate(tests):
        a.out[a.labels['tlo'] - build.MODULE + i], a.out[a.labels['thi'] - build.MODULE + i] = a.pc & 255, a.pc >> 8
        a.data(t + bytes(-len(t) % 32))
    a.data(bytes(-a.pc % 256)); raw = a.pc >> 8
    for t in test_sectors():
        a.data(t)
    for name, target in [('vback', 'mret'), ('vtime', 'broken')] + [(n, n) for n in ('me', 'clock', 'head', 't_takt', 't_bus', 't_mhz')]:
        a.labels[name + '_lo'], a.labels[name + '_hi'] = a.labels[target] & 255, a.labels[target] >> 8
    assert a.pc <= build.GCRBUF, hex(a.pc)
    return a.link(), raw, dict(ende=hex(a.pc), code=code_len, laufwerk=[HEAD + len(t) for t in tests], frei=build.GCRBUF - a.pc, sollwerte=len(where))
