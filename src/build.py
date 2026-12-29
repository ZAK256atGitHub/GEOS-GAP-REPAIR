#!/usr/bin/env python3
"""GEOS GAP REPAIR bauen: jede Spur (1-35) in einem Durchgang schreiben. Ergebnis in dist/, mit --d64 auch als Diskette,
mit --asm zusaetzlich als lesbarer Assembler-Quelltext in asm/ (listing.py)."""
# Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
import functools, random, subprocess, sys
from pathlib import Path
import timing
from asm6502 import Asm
from texte import TEXTE, VERSION, petscii, IM_PROGRAMM
from timing import DIFF, EDGES, IDLES, PLANS, RATIO, ROWS, SYNC2, c64_schedule, entry, trace, tune_sync

TRACK = 21                                 # GEOS-Systemdiskette, Vorgabe im Menue
GCR = [0x0A, 0x0B, 0x12, 0x13, 0x0E, 0x0F, 0x16, 0x17, 0x09, 0x19, 0x1A, 0x1B, 0x0D, 0x1D, 0x1E, 0x15]
# Speicher im C64
PROG, RAW, GCRBUF, PREBUF, PLO, SENDER, TABLES = 0x080D, 0x4500, 0x5A00, 0x5C00, 0x6180, 0x6A00, 0x8700
TABLES_END = 0xD000                        # beim Senden ist das BASIC-ROM ausgeblendet
IDLE, CLK, DAT = 0x07, 0x17, 0x27          # $DD00: Leitungen frei / CLK low / DATA low
STATUS, STAGE, SPUR = 0x02, 0x02A7, 0x02A8
OK, E_TIMEOUT, E_DISK, E_SOURCE, E_GEOS, E_DATA, E_STOP, E_CAL = range(1, 9)
LABELS = {}                                 # Marken des zuletzt gebauten Programms, fuer die Tests
S_CHECK, S_MENU, S_RANGE, S_BATCH, S_END, S_HALT = range(3, 9)      # STAGE: worauf das Programm wartet
RETURN, F1, F3, F5, F7 = 0x0D, 0x85, 0x86, 0x87, 0x88
SPACE, RIGHT, LEFT = 0x20, 0x1D, 0x9D
# Speicher im Laufwerk: Code ab $0000, Puffer (64 Byte je Sektor) bis zum Ende des RAM
CHUNK = 64
IMAGE, BOOT, DTRK, JOBRES, SCRATCH = 0x0300, 0x0640, 0x07F8, 0x07FE, 0x07E0
CHECK, CHECKRES = 0x0500, 0x0600
BOOTBLOCKS = 9                             # M-W-Befehle zu 32 Byte fuer den Boot-Code
GAPEND = b'\x67\x55\x55\x67'               # GEOS: Luecken aus $55/$67, am Ende $67
HEADGAP, SYNC1 = 9, 5
# Abgleich (abgleich.py): laeuft im C64 vor dem Lesen ab RAW, eine Kopie liegt unter dem KERNAL
MODULE, MODCOPY, MODPAGES = RAW, 0xE000, (GCRBUF - RAW) >> 8
LAGE, GUTE = 0x02A9, 0x02AA               # Ergebnis des Abgleichs
# Bedienung (bedienung.py). CURS = Spur unter dem Cursor, VERS = Versuche, RESULT = Ergebnis je Spur, T0/DUR in 1/60 s
CURS, FREI, VERS, TRY, FREI, FREI, FREI, CALZ, RDERR, DIRTY, STOPREQ, T0, DUR, LFAIL, LSP, LSUMS = (
    0x02AB, 0x02AC, 0x02AD, 0x02AE, 0x02AF, 0x02B0, 0x02B1, 0x02B2, 0x02B3, 0x02B4, 0x02B5, 0x02B6, 0x02B8, 0x02BA, 0x02BB, 0x02BC)
RESULT, GOODT = 0x02C0, 0x02E3             # 35 Byte, 9 Byte (gute Lagen)
WHY, KHZ = 0x02EC, 0x02ED                   # Abgleich: Grund des Abbruchs (abgleich.W_...), Takt des Laufwerks in kHz (Rechnen, Buszugriff; je 2 Byte)
SEL = 0x0340                               # 35 Byte (Kassettenpuffer): 1 = Spur gewaehlt
TEXTS = MODCOPY + (MODPAGES << 8)          # Texte im RAM unter dem KERNAL, im PRG ab GCRBUF
PACKS, PACKPAGES = 0xD000, 5               # Laufwerkscode aller Zonen im RAM unter dem I/O-Bereich, hoechstens 5 Seiten je Zone
ZPACK = RAW - 0x440                        # hier liegt der Code der gewaehlten Zone (kopiert wird bis in RAW hinein)
SHIFTS = 4                                 # Verschiebungen -4 bis +4 C64-Takte


def gcr(data):
    bits = ''.join(f'{GCR[b >> 4]:05b}{GCR[b & 15]:05b}' for b in data)
    return bytes(int(bits[i:i + 8], 2) for i in range(0, len(bits), 8))


DATA_END = gcr(b'\0\0\0\0')[3:]             # die letzten GCR-Byte sind immer gleich
DATA_START = gcr(b'\x07\0\0\0')[0]         # $55, in jedem Datenblock gleich


class Zone:
    """Spuren mit gleicher Sektorzahl und Schreibdichte (Takte pro Byte)."""
    def __init__(self, first, last, sectors, slot, density, tailgap):
        self.first, self.last, self.sectors, self.slot, self.density = first, last, sectors, slot, density
        self.tailgap = tailgap                 # Luecke hinter den Daten
        self.plan, self.idle = PLANS[slot], IDLES[slot]
        self.reads, self.stores, self.what, self.end = trace(self.plan)
        assert self.what[0] == ('X',)
        self.lead = len(self.what) + 2 - 325   # $FF vor dem ersten Datenbyte: Startwert von X
        assert self.lead in (0, 1)
        self.fixed = sectors * (SYNC1 + 10 + HEADGAP + SYNC2 + 325) + (sectors - 1) * tailgap
        self.buf = 0x0800 - sectors * CHUNK    # Puffer im Laufwerk


ZONES = [Zone(1, 17, 21, 26, 0x60, 5), Zone(18, 24, 19, 28, 0x40, 8),
         Zone(25, 30, 18, 30, 0x20, 8), Zone(31, 35, 17, 32, 0x00, 5)]


def zone_of(track):
    return next(z for z in ZONES if z.first <= track <= z.last)


def timed_part(a, zone, start_shift=0, cells=None, dummy=None):
    """Vom Einrasten bis zum Ende der Daten. Beim Abgleich landen die Bytes statt in $1C01 in cells
    (ein Platz je STA der Schleife) und dummy, sonst ist jeder Takt gleich."""
    SLOT, PLAN, LEAD = zone.slot, zone.plan, zone.lead
    t, e0, val = 3, 8, 0
    for e in EDGES:
        val ^= 2
        a.pad(e0 + e - 5 - t); a.lda('#', val); a.sta('abs', 0x1800)
        t = e0 + e + 1
    assert val == 0
    d = [s - SLOT * i for i, s in enumerate(zone.stores)]
    lo = (SYNC2 - 1 - LEAD) * SLOT
    start = round(lo + (SLOT - 1 - min(d) - max(d)) / 2) - LOCK_MID + start_shift
    rest = start - t - 4 - 3
    assert rest >= 0 and rest != 1, (start, t)
    a.pad(rest); a.ldx('#', 0xFF if LEAD else DATA_START); a.label('rows'); a.ldy('#', ROWS); a.jmp('abs', 'entry')

    # --- Schreibschleife nach PLAN, im Speicher ab dem Befehl hinter JMP
    jmp = PLAN.index('jmp')
    order = PLAN[jmp + 1:] + PLAN[:jmp + 1]
    ent = (entry(PLAN) - jmp - 1) % len(PLAN)
    nread = PLAN[:jmp].count('R')
    nwrite = PLAN[:jmp].count('W')
    # Zaehlung der Spalten beginnt am Schleifenanfang hinter BPL
    col = PLAN[:jmp].count('ldx')
    a.label('loop')
    for i, k in enumerate(order):
        if i == ent:
            a.label('entry')
        if k == 'R':
            if nread % 4 == 0:
                a.lda('abs', 0x1800)
            else:
                a.ora('abs', 0x1800)
            nread += 1
        elif k == 's':
            a.asl()
        elif k == 'nop':
            a.nop()
        elif k == 'W':
            a.sta('abs', 0x1C01 if cells is None else cells + nwrite); nwrite += 1
        elif k == 'ldx':
            a.label(f'base{col % 4}'); a.ldx('absy', 0 if cells is None else cells); col += 1
        elif k == 'stx':
            a.stx('abs', 0x1C01 if dummy is None else dummy)
        elif k == 'dey':
            a.dey()
        elif k == 'bpl':
            a.bpl('cont'); a.jmp('abs', 'exit'); a.label('cont'); nread = nwrite = 0; col = 0
            assert a.pc >> 8 == (a.pc - 3) >> 8
        elif k == 'jmp':
            a.jmp('abs', 'loop')
    return start, e0


def drive_code(zone, start_shift=0, geos=True):
    """Alles, was waehrend des Schreibens im Laufwerk steht. Der Kopf ist hier schon an und
    schreibt laufend $55, solange der Puffer empfangen wird: Das loescht die Spur."""
    SECTORS, SLOT, PLAN, LEAD, TAILGAP, BUF = (
        zone.sectors, zone.slot, zone.plan, zone.lead, zone.tailgap, zone.buf)
    a = Asm(0x0000)
    end = GAPEND if geos else b'\x55' * 4
    str1 = DATA_END[-1:] + b'\x55' * (TAILGAP - 4) + end + b'\xff'
    str2 = b'\x52' + b'\0' * 9 + b'\x55' * (HEADGAP - 4) + end + b'\xff'
    assert len(str1) == TAILGAP + 2 and len(str2) == STR2_LEN
    a.label('str1'); a.data(str1[::-1])
    a.label('str2'); a.data(str2[::-1])
    a.label('hvar'); a.data([0] * 3 * SECTORS)
    a.label('tmp'); a.data([0])
    a.label('sec'); a.data([0])
    a.label('lo'); a.data([(BUF - CHUNK) & 255])
    a.label('hi'); a.data([(BUF - CHUNK) >> 8])
    assert a.pc < 0x80
    # --- Pufferbyte: Startimpuls auf CLK, dann 8 Bit auf DATA im festen Abstand von 18 Takten
    a.label('rx'); a.lda('abs', 0x1800); a.and_('#', 4); a.beq('rx')
    a.ldx('#', 9); a.nop(); a.nop()
    a.label('rxb'); a.lsr(); a.rorm('zp', 'tmp'); a.nop(); a.lda('abs', 0x1800); a.dex(); a.bne('rxb')
    a.lda('zp', 'tmp'); a.label('dest'); a.sta('abs', BUF)
    a.inc('zp', 'dest', 1); a.bne('rx'); a.inc('zp', 'dest', 2)
    a.lda('zp', 'dest', 2); a.and_('#', 8); a.beq('rx')
    a.clv(); a.ldy('#', 4); a.bne('s1')          # erste Luecke: $55 laufen schon, es fehlt das Ende

    def send(name, table):
        a.label(name); a.lda('absy', table); a.label(name + 'w'); a.bvc(name + 'w'); a.clv()
        a.sta('abs', 0x1C01); a.dey(); a.bpl(name)

    # --- Sektorende: Timing der letzten zwei Datenbyte siehe unten, dann Luecke und Sync
    a.label('tail'); a.ldy('#', TAILGAP + 1)
    send('s1', 'str1')
    a.ldx('zp', 'sec'); a.cpx('#', SECTORS); a.bne('more')      # das $FF ist noch nicht draussen
    a.pad(SLOT - 26)                             # langsame Zonen: das letzte $67 ist noch unterwegs
    a.lda('#', 0xEE); a.label('gate_off'); a.sta('abs', 0x1C0C)
    a.iny(); a.sty('abs', 0x1C03); a.jmp('ind', 0xFFFC)          # Y war $FF: Port wieder auf Lesen
    # --- waehrend das Sync laeuft: Header und Pufferadressen einsetzen (fester Ablauf)
    a.label('more')
    work = len(a.out)
    a.lda('#', 8); a.sta('abs', 0x1800)          # CLK low: gleich kommt ein Sektor
    for k in range(3):
        a.lda('zpx', 'hvar', k * SECTORS); a.sta('zp', 'str2', STR2_HV - k)
    a.inc('zp', 'sec')
    a.lda('zp', 'lo'); a.clc(); a.adc('#', CHUNK); a.sta('zp', 'lo')
    base = [f'base{k}' for k in range(4)]
    a.lda('zp', 'hi'); a.adc('#', 0); a.sta('zp', 'hi')
    for k in range(4):
        a.sta(LMODE[k], base[k], 2)
    a.lda('zp', 'lo')
    for k in range(4):
        a.sta(LMODE[k], base[k], 1)
        if k < 3:
            a.clc(); a.adc('#', ROWS)
    # Takte seit dem Speichern des $FF: dey 2, bpl 2, ldx 3, cpx 2, bne 3, dann die Arbeit
    t = 1 + 2 + 2 + 3 + 2 + 3 + cycles(a.out[work:])
    a.pad(max(0, 4 * SLOT - t) if 4 * SLOT - t != 1 else 2)
    t = max(t, 4 * SLOT)
    assert 4 * SLOT - 7 <= t <= 4 * SLOT + 13, t                     # muss zwischen die 4. und 5. Bytegrenze fallen
    a.clv(); a.ldy('#', STR2_LEN - 1)
    send('s2', 'str2')                           # endet mit dem ersten $FF vor den Daten
    a.label('lock'); a.bvc('lock')               # endet 2..4 Takte nach einer Bytegrenze
    start, e0 = timed_part(a, zone, start_shift)
    # --- das vorletzte Datenbyte in den naechsten Slot, nach Takten statt nach Byte-Ready
    a.label('exit')
    t = zone.end + 3                                 # Zeit seit 'entry', JMP eingerechnet
    n, d = len(zone.stores), [s - SLOT * i for i, s in enumerate(zone.stores)]
    want = n * SLOT + round((min(d) + max(d)) / 2)
    a.pad(want - t - 2 - 3); a.lda('#', DATA_END[-2]); a.sta('abs', 0x1C01)
    a.clv(); a.jmp('abs', 'tail')

    code = a.link()
    return code, a.labels, start - e0


def cycles(code):
    """Takte einer Folge ohne Spruenge."""
    table = {0xA9: (2, 2), 0x8D: (3, 4), 0xB5: (2, 4), 0xBD: (3, 4), 0x85: (2, 3), 0xE6: (2, 5), 0xEE: (3, 6),
             0xA5: (2, 3), 0xAD: (3, 4), 0x18: (1, 2), 0x69: (2, 2)}
    i = t = 0
    while i < len(code):
        n, c = table[code[i]]
        i += n; t += c
    return t


STR2_LEN = 10 + HEADGAP + 1
STR2_HV = STR2_LEN - 2                     # Platz des ersten veraenderlichen Header-Bytes
LMODE = ['abs'] * 4
LOCK_MID = 1                               # in VICE ausgemessen, siehe scan.py
LINK_MID = 1.0                             # ebenso: Mitte der Uebertragung


def drive_boot(zone, length, labels):
    """Laeuft ab $0640: prueft die Diskette, faehrt auf die Zielspur, baut die Header, schaltet den
    Kopf ein und kopiert den Schreibcode nach $0000."""
    SECTORS = zone.sectors
    a = Asm(BOOT)
    n = 0x40
    a.lda('#', 18); a.sta('zp', 0x0A); a.lda('#', 0); a.sta('zp', 0x0B)
    a.lda('#', 0xB0); a.sta('zp', 0x02)        # Seek-Job
    a.cli()
    a.label('job'); a.lda('zp', 0x02); a.bmi('job')
    a.sei()
    a.sta('abs', JOBRES)
    a.cmp('#', 1); a.beq('ok1')
    a.label('bad'); a.jmp('abs', 'wp')
    a.label('ok1')
    a.lda('abs', 0x1C00); a.and_('#', 0x10); a.beq('bad')  # Schreibschutz
    a.lda('#', 0xEE); a.sta('abs', 0x1C0C)
    # --- Schreibdichte, dann von Spur 18 zur Zielspur, zwei Halbschritte pro Spur
    a.lda('abs', 0x1C00); a.and_('#', 0x9F)
    if zone.density:
        a.ora('#', zone.density)
    a.sta('abs', 0x1C00)
    out = zone.last < 18
    if out:
        a.lda('#', 18); a.sec(); a.sbc('abs', DTRK)
    else:
        a.lda('abs', DTRK); a.sec(); a.sbc('#', 18); a.beq('there')
    a.asl(); a.sta('zp', n)
    a.label('st'); a.lda('abs', 0x1C00)
    (a.sec if out else a.clc)(); (a.sbc if out else a.adc)('#', 1)
    a.eor('abs', 0x1C00); a.and_('#', 3); a.eor('abs', 0x1C00); a.sta('abs', 0x1C00)
    a.ldy('#', 12); a.ldx('#', 0)
    a.label('sd'); a.dex(); a.bne('sd'); a.dey(); a.bne('sd')   # 15 ms
    a.dec('zp', n); a.bne('st')
    a.label('there')
    # --- Header: ROM $F6D0 macht aus $52-$55 fuenf GCR-Byte
    a.lda('#', SCRATCH & 255); a.sta('zp', 0x30); a.lda('#', SCRATCH >> 8); a.sta('zp', 0x31)
    a.lda('#', SECTORS - 1); a.sta('zp', 0x54)
    a.label('hd')
    a.lda('#', 8); a.sta('zp', 0x52)
    a.lda('abs', DTRK); a.sta('zp', 0x55)
    a.eor('zp', 0x54); a.eor('zp', 0x12); a.eor('zp', 0x13); a.sta('zp', 0x53)
    a.lda('#', 0); a.sta('zp', 0x34); a.jsr('abs', 0xF6D0)
    a.ldx('zp', 0x54)
    for i in range(3):
        a.lda('abs', SCRATCH + 1 + i); a.sta('absx', IMAGE + labels['hvar'] + i * SECTORS)
    a.dec('zp', 0x54); a.bpl('hd')
    a.lda('zp', 0x13); a.sta('zp', 0x52); a.lda('zp', 0x12); a.sta('zp', 0x53)
    a.lda('#', 0x0F); a.sta('zp', 0x54); a.sta('zp', 0x55)
    a.jsr('abs', 0xF6D0)                       # jetzt $34 = 5
    a.ldx('#', 5); a.ldy('#', 0)
    a.label('hx'); a.lda('absy', SCRATCH + 4); a.sta('absx', IMAGE + labels['str2'] + STR2_LEN - 10); a.iny()
    a.dex(); a.bpl('hx')
    # --- Kopf ein: $55 laeuft ab jetzt von selbst weiter
    a.lda('#', 0x55); a.sta('abs', 0x1C01)
    a.lda('#', 0xFF); a.sta('abs', 0x1C03)
    a.lda('abs', 0x1C0C); a.and_('#', 0x1F); a.ora('#', 0xC0)
    a.label('gate_on'); a.sta('abs', 0x1C0C)
    a.ldx('#', 0)
    a.label('c0')
    for p in range((length + 255) // 256):
        a.lda('absx', IMAGE + p * 256); a.sta('absx', p * 256)
    a.inx(); a.bne('c0')
    a.lda('#', 2); a.sta('abs', 0x1800)        # DATA low: bereit
    a.label('a0'); a.lda('abs', 0x1800); a.and_('#', 4); a.beq('a0')
    a.lda('#', 0); a.sta('abs', 0x1800)
    a.label('a1'); a.lda('abs', 0x1800); a.and_('#', 4); a.bne('a1')
    a.jmp('abs', labels['rx'])
    a.label('wp'); a.lda('#', 8); a.sta('abs', 0x1800)     # CLK low: Fehler
    a.label('wpw'); a.lda('abs', 0x1800); a.and_('#', 1); a.beq('wpw')
    a.jmp('ind', 0xFFFC)
    assert a.pc <= SCRATCH, hex(a.pc)
    return a.link(), a.labels


def drive_check(SECTORS):
    """Rebuild of the GEOS 2.0 gap check, run as an execute job on the new track: skip the known number
    of bytes, then every byte up to the next sync must be $55 or $67. All header gaps and all data
    gaps but the last. Result: job code (1 = passed), gaps passed, offending byte."""
    a = Asm(CHECK)
    a.lda('#', 0); a.sta('abs', CHECKRES + 1); a.sta('abs', CHECKRES + 2)
    a.jsr('abs', 0xF510)                       # ROM: find header of sector 0; ends the job on error
    a.ldy('#', 2); a.jsr('abs', 'skip')
    a.ldx('#', SECTORS); a.bne('hgap')
    a.label('loop')
    a.ldy('#', 0); a.jsr('abs', 'skip')        # data block: 256 + 69 bytes
    a.ldy('#', 69); a.jsr('abs', 'skip')
    a.jsr('abs', 'gap')
    a.ldy('#', 10); a.jsr('abs', 'skip')
    a.label('hgap'); a.jsr('abs', 'gap')
    a.dex(); a.bne('loop')
    a.lda('#', 1); a.jmp('abs', 0xF969)        # ROM: end of job, A = result
    a.label('skip'); a.bvc('skip'); a.clv(); a.lda('abs', 0x1C01); a.dey(); a.bne('skip'); a.rts()
    a.label('gap'); a.ldy('abs', 0x1C00); a.bpl('sync'); a.bvc('gap')
    a.clv(); a.lda('abs', 0x1C01)
    a.cmp('#', 0x55); a.beq('gap'); a.cmp('#', 0x67); a.beq('gap')
    a.sta('abs', CHECKRES + 2)
    a.pla(); a.pla(); a.lda('#', 2); a.jmp('abs', 0xF969)
    a.label('sync'); a.lda('abs', 0x1C01); a.clv(); a.inc('abs', CHECKRES + 1); a.rts()
    a.label('start')                           # entry for M-E
    a.lda('abs', DTRK); a.sta('zp', 0x0A); a.lda('#', 0); a.sta('zp', 0x0B)
    a.lda('#', 0xE0); a.sta('zp', 0x02)
    a.label('w'); a.lda('zp', 0x02); a.bmi('w')
    a.sta('abs', CHECKRES); a.rts()
    return a.link(), a.labels['start']


MODE1541 = b'U0>M0'                        # 1571 at 2 MHz (after GO64) -> 1 MHz; the 1541 ignores it
U1TRACK = 1 + len('U1 2 0 ')               # Platz der Spur im U1-Befehl
U1DIGIT = U1TRACK + 3                      # und des Sektors


SLIDE = 60                                 # Laenge der Warterutsche vor dem Sender
ZROW = 18                                  # Byte je Zeile in ztab


def zone_data(zone, start_shift, link_shift, geos, ppm=0):
    """Alles, was der C64 fuer eine Zone braucht. ppm: der Sender wird fuer einen C64 gebaut, dessen
    Takt um so viel vom Soll abweicht (nur zum Testen: stellt ungenaue Quarze nach)."""
    code, labels, start_rel = drive_code(zone, start_shift, geos)
    assert len(code) <= min(zone.buf, BOOT - IMAGE), len(code)
    boot, blabels = drive_boot(zone, len(code), labels)
    gaps, smin, smax = sync_waits()
    sync_end = (smin + smax) / 2 * RATIO       # Laufwerkstakte nach Flanke 0
    normal = timing.RATIO
    try:
        timing.RATIO = normal * (1 + ppm * 1e-6)
        margin, sched = c64_schedule(sync_end - start_rel + LINK_MID + link_shift, zone.reads, zone.idle)
    finally:
        timing.RATIO = normal
    head = sched[0][2]                         # NOPs vor der ersten Ausgabe zur Wartezeit davor schlagen
    lazy = head.count(('nop',))
    sched[0] = (sched[0][0], sched[0][1] - 2 * lazy, tuple(op for op in head if op != ('nop',)))
    seqs = sorted({ops for _, _, ops in sched}, key=str)
    assert len(seqs) < 256
    ops = [op for _, _, x in sched for op in x]
    size = sum(dict(nop=1, lsr=1, alr=2).get(op[0], 3) for op in ops)
    per_page = (256 - zone.sectors) // zone.sectors
    slow = sum(op[0] in ('lda', 'ldx') and op[3] for op in ops)
    pages = -(-(sum(op[0] in ('lda', 'ldx') for op in ops) - slow) // per_page)
    first = sched[0][0] - sched[0][1] - 1 - 3  # Wartezeit vor dem ersten Befehl, JMP abgezogen
    assert first - SHIFTS >= 5 and first + SHIFTS - 4 <= SLIDE and slow <= pages and TABLES + pages * 256 <= TABLES_END, (first, slow, pages)
    assert SENDER + size + 11 <= TABLES, size
    dest, live = [0xFE] * 325, []              # wohin mit GCR-Byte 0-324
    for i, w in enumerate(zone.what):
        if w[0] == 'L':
            live.append(i - zone.lead); dest[i - zone.lead] = 0xFF
        elif w[0] == 'B':
            dest[i - zone.lead] = w[1] * ROWS + w[2]
    fix = [k for k, v in enumerate(dest) if v == 0xFE]
    assert live == sorted(live) and fix == [0] * (1 - zone.lead) + [323, 324] and 4 * len(live) == len(sched)
    return dict(zone=zone, pack=code + bytes(-len(code) % 32) + boot, index=[seqs.index(x) for _, _, x in sched], seqs=seqs, first=first,
                per_page=per_page, dest=dest, margin=margin, labels=labels, gate_on=blabels['gate_on'],
                drive=len(code), boot=len(boot), sender=size, pages=pages)


sync_waits = functools.lru_cache(None)(tune_sync)


def encode_ops(ops):
    """Befehlsfolge fuer den Generator: 0 NOP, 1 ALR, 2 LSR, 3 STA, 4 STX (beide beenden die Folge),
    5/6 LDA/LDX, 7/8 ebenso mit 1 Takt mehr; danach ein Byte: erstes Paar, zweites Paar * 16 ($F = keins)."""
    out = []
    for op in ops:
        if op[0] in ('lda', 'ldx'):
            out += [5 + (op[0] == 'ldx') + 2 * bool(op[3]), op[1] | (15 if op[2] is None else op[2]) << 4]
        else:
            out.append(('nop', 'alr', 'lsr', 'sta', 'stx').index(op[0]))
    assert [x for x in ops if x[0] in ('sta', 'stx')] == [ops[-1]]
    return out


def c64_program(start_shift=0, link_shift=0.0, geos=True, ppm=0):
    data = [zone_data(z, start_shift, link_shift, geos, ppm) for z in ZONES]
    gaps, smin, smax = sync_waits()
    a = Asm(PROG)
    ptr, tp, cnt, sec, _, acc, bits, src, bp, chk, tmp = (
        0xFB, 0xFD, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x0A, 0x0C, 0x0D)
    grp, pos, blk, pp = 0x0E, 0x0F, 0x10, 0x11     # pp: $11/$12
    gi = 0x13                                  # $13/$14, waehrend der Ein-/Ausgabe unbenutzt

    def say(name):
        a.lda('#', name + '_lo'); a.ldy('#', name + '_hi'); a.jsr('abs', 'print')

    def commands(name, count):
        a.lda('#', count); a.sta('zp', blk)
        a.lda('#', name + '_lo'); a.ldy('#', name + '_hi'); a.jsr('abs', 'send')
    a.jmp('abs', 'main')

    # --- GCR output: nibble in A (0..15), appends 5 bits
    a.label('nib')
    a.tax(); a.lda('absx', 'gcrtab')
    a.ldx('#', 5)
    a.label('nb'); a.asl(); a.rolm('zp', acc); a.dec('zp', bits); a.bne('nn')
    a.pha(); a.lda('zp', acc); a.sty('zp', tmp); a.ldy('#', 0); a.sta('indy', ptr); a.ldy('zp', tmp)
    a.inc('zp', ptr); a.bne('np'); a.inc('zp', ptr + 1); a.label('np')
    a.lda('#', 8); a.sta('zp', bits); a.pla()
    a.label('nn'); a.dex(); a.bne('nb'); a.rts()
    a.label('byte')
    a.pha(); a.lsr(); a.lsr(); a.lsr(); a.lsr(); a.jsr('abs', 'nib')
    a.pla(); a.and_('#', 15); a.jmp('abs', 'nib')
    a.label('gcrtab'); a.data(g << 3 for g in GCR)
    a.label('pairs'); a.data(IDLE | (CLK & 0x10 if p & 1 else 0) | (DAT & 0x20 if p & 2 else 0) for p in range(4))

    # --- helpers for the dialogue
    a.label('print')
    a.sta('zp', ptr); a.sty('zp', ptr + 1); a.ldy('#', 0)
    a.label('pr1'); a.sei(); a.lda('#', 0x35); a.sta('zp', 1); a.lda('indy', ptr); a.ldx('#', 0x37); a.stx('zp', 1); a.cli()
    a.cmp('#', 0); a.beq('pr2'); a.jsr('abs', 'out'); a.ldy('#', 0)
    a.inc('zp', ptr); a.bne('pr1'); a.inc('zp', ptr + 1); a.bne('pr1')
    a.label('pr2'); a.rts()

    a.label('key')                             # A = STAGE. Wartet auf RETURN, im Menue auch auf F1-F7, bei der Spurwahl auf Cursor und Leertaste; Carry = STOP
    a.ldx('#', 0); a.stx('zp', 0xC6)
    a.label('keynext')                         # ebenso, aber schon getippte Tasten gelten noch
    a.sta('abs', STAGE); a.sta('zp', tmp)
    a.label('k1'); a.ldx('zp', tmp); a.cpx('#', S_MENU); a.bne('k6'); a.jsr('abs', 'kiblink')
    a.label('k6'); a.cpx('#', S_RANGE); a.bne('k0'); a.jsr('abs', 'blink')
    a.label('k0'); a.jsr('abs', 0xFFE1); a.beq('k2'); a.jsr('abs', 0xFFE4); a.beq('k1')
    a.cmp('#', 3); a.beq('k2')
    a.cmp('#', RETURN); a.beq('k3')
    a.ldx('zp', tmp); a.cpx('#', S_MENU); a.beq('k4'); a.cpx('#', S_RANGE); a.bne('k1')
    a.cmp('#', SPACE); a.beq('k3'); a.cmp('#', RIGHT); a.beq('k3'); a.cmp('#', LEFT); a.beq('k3'); a.bne('k1')
    a.label('k4'); a.cmp('#', F1); a.bcc('k1'); a.cmp('#', F7 + 1); a.bcs('k1')
    a.label('k3'); a.clc()
    a.label('k5'); a.tax(); a.lda('#', 0); a.sta('abs', STAGE); a.sta('zp', STATUS); a.txa(); a.rts()
    a.label('k2'); a.sec(); a.bcs('k5')

    a.label('open15')
    a.jsr('abs', 0xFFE7)
    a.lda('#', 0); a.jsr('abs', 0xFFBD)
    a.lda('#', 15); a.ldx('#', 8); a.ldy('#', 15); a.jsr('abs', 0xFFBA); a.jmp('abs', 0xFFC0)

    a.label('send')                            # blk length-prefixed commands from A/Y
    a.sta('zp', ptr); a.sty('zp', ptr + 1)
    a.label('uc'); a.ldx('#', 15); a.jsr('abs', 0xFFC9); a.bcs('se')
    a.ldy('#', 0); a.lda('indy', ptr); a.sta('zp', cnt)
    a.label('ub'); a.iny(); a.sty('zp', tmp); a.lda('indy', ptr); a.jsr('abs', 0xFFD2)
    a.ldy('zp', tmp)
    a.dec('zp', cnt); a.bne('ub')
    a.jsr('abs', 0xFFCC)
    a.ldy('zp', tmp); a.iny(); a.tya(); a.clc(); a.adc('zp', ptr); a.sta('zp', ptr)
    a.bcc('ud'); a.inc('zp', ptr + 1); a.label('ud')
    a.dec('zp', blk); a.bne('uc')
    a.clc()
    a.label('se'); a.rts()

    a.label('mwsend')                          # Y mal 32 Byte ab (ptr) ins Laufwerk an Adresse X/A; Carry = Fehler
    a.sta('abs', 'mwh', 3); a.stx('abs', 'mwh', 4); a.sty('zp', blk)
    a.label('mw0'); a.ldx('#', 15); a.jsr('abs', 0xFFC9); a.bcs('mw9')
    a.ldy('#', 0); a.label('mw1'); a.lda('absy', 'mwh'); a.jsr('abs', 0xFFD2); a.iny(); a.cpy('#', 6); a.bne('mw1')
    a.ldy('#', 0); a.label('mw2'); a.lda('indy', ptr); a.jsr('abs', 0xFFD2); a.iny(); a.cpy('#', 32); a.bne('mw2')
    a.jsr('abs', 0xFFCC); a.lda('zp', 0x90); a.asl(); a.bcs('mw9')
    a.clc(); a.lda('zp', ptr); a.adc('#', 32); a.sta('zp', ptr); a.bcc('mw3'); a.inc('zp', ptr + 1); a.label('mw3')
    a.clc(); a.lda('abs', 'mwh', 3); a.adc('#', 32); a.sta('abs', 'mwh', 3); a.bcc('mw4'); a.inc('abs', 'mwh', 4); a.label('mw4')
    a.dec('zp', blk); a.bne('mw0'); a.clc()
    a.label('mw9'); a.rts()
    a.label('mwh'); a.data(b'M-W\0\0\x20')

    a.label('drvst')                           # drive status; carry set unless 00
    a.ldx('#', 15); a.jsr('abs', 0xFFC6); a.bcs('ds9')
    a.lda('#', 0); a.sta('zp', chk); a.sta('zp', cnt)
    a.label('ds1'); a.jsr('abs', 0xFFCF); a.ldx('zp', cnt); a.cpx('#', 2); a.bcs('ds2')
    a.eor('#', 0x30); a.ora('zp', chk); a.sta('zp', chk)
    a.lda('zp', 0x90); a.bne('ds8')            # nothing readable: no drive
    a.inc('zp', cnt); a.bne('ds1')
    a.label('ds2'); a.lda('zp', 0x90); a.beq('ds1')
    a.jsr('abs', 0xFFCC)
    a.lda('zp', chk); a.cmp('#', 1); a.rts()
    a.label('ds8'); a.jsr('abs', 0xFFCC); a.sec()
    a.label('ds9'); a.rts()

    # Read track 21 with the normal DOS. grp = 0: store at RAW, else compare. Carry set = read
    # error; bits = number of different bytes (saturated)
    a.label('rddos')
    a.lda('abs', SPUR); a.ldx('#', 0x30)
    a.label('rt0'); a.cmp('#', 10); a.bcc('rt'); a.sbc('#', 10); a.inx(); a.bne('rt0')
    a.label('rt'); a.stx('abs', 'u1', U1TRACK); a.ora('#', 0x30); a.sta('abs', 'u1', U1TRACK + 1)
    a.lda('#', 0); a.sta('zp', src); a.sta('zp', sec); a.sta('zp', bits); a.sta('zp', 0x90)
    a.lda('#', RAW >> 8); a.sta('zp', src + 1); a.sta('abs', RDERR)      # nicht 0: Laufwerk oder Diskette fehlt
    a.jsr('abs', 'open15'); a.bcs('rde')
    commands('init', 2); a.bcs('rde')
    a.jsr('abs', 'drvst'); a.bcs('rde'); a.lda('#', 0); a.sta('abs', RDERR)
    a.lda('#', 1); a.ldx('#', 'hash_lo'); a.ldy('#', 'hash_hi'); a.jsr('abs', 0xFFBD)
    a.lda('#', 2); a.ldx('#', 8); a.ldy('#', 2); a.jsr('abs', 0xFFBA); a.jsr('abs', 0xFFC0); a.bcs('rde')
    a.label('ri1')
    a.lda('zp', sec); a.ldx('#', 0x30)
    a.label('ri0'); a.cmp('#', 10); a.bcc('ri2'); a.sbc('#', 10); a.inx(); a.bne('ri0')
    a.label('ri2'); a.stx('abs', 'u1', U1DIGIT); a.ora('#', 0x30); a.sta('abs', 'u1', U1DIGIT + 1)
    commands('u1', 1); a.bcs('rde')
    a.jsr('abs', 'drvst'); a.bcs('rde')
    commands('bp', 1)
    a.ldx('#', 2); a.jsr('abs', 0xFFC6); a.bcc('rdok')
    a.label('rde'); a.jsr('abs', 'shut'); a.sec(); a.rts()
    a.label('rdok')
    a.lda('#', 0); a.sta('zp', tmp)
    a.label('ri3'); a.jsr('abs', 0xFFCF); a.ldy('zp', tmp); a.ldx('zp', grp); a.bne('ri4')
    a.sta('indy', src); a.beq('ri5')           # Z still set from LDX
    a.label('ri4'); a.cmp('indy', src); a.beq('ri5')
    a.inc('zp', bits); a.bne('ri5'); a.dec('zp', bits)
    a.label('ri5'); a.inc('zp', tmp); a.bne('ri3')
    a.jsr('abs', 0xFFCC)
    a.jsr('abs', 'dot')
    a.inc('zp', src + 1); a.inc('zp', sec)
    a.lda('zp', sec); a.cmp('abs', 'zsect'); a.bne('ri1')
    a.label('fill21')
    a.label('ri6'); a.lda('zp', sec); a.cmp('#', 21); a.beq('ri7')     # auf 21 Stellen auffuellen
    a.lda('#', 0x20); a.jsr('abs', 'out'); a.inc('zp', sec); a.bne('ri6'); a.label('ri7')
    a.jsr('abs', 'shut'); a.clc(); a.rts()
    import schnelllader
    lader = schnelllader.add(a, commands)
    a.label('shut')
    a.jsr('abs', 0xFFCC); a.lda('#', 2); a.jsr('abs', 0xFFC3)
    a.lda('#', 15); a.jsr('abs', 0xFFC3); a.jmp('abs', 0xFFE7)

    # --- Werte der Zone fuer die Spur in SPUR bereitstellen
    a.label('setzone')
    a.ldx('#', 0); a.lda('abs', SPUR)
    for z in ZONES[1:]:
        a.cmp('#', z.first); a.bcc('sz1'); a.inx()
    a.label('sz1'); a.stx('abs', 'zidx'); a.lda('absx', 'zoff'); a.tay(); a.ldx('#', 0)
    a.label('sz2'); a.lda('absy', 'ztab'); a.sta('absx', 'zparm'); a.iny(); a.inx(); a.cpx('#', ZROW); a.bne('sz2')
    a.lda('#', PACKPAGES); a.sta('zp', cnt); a.lda('abs', 'zcmd'); a.sta('zp', src); a.ldx('abs', 'zcmd', 1)
    a.lda('#', ZPACK & 255); a.sta('zp', ptr); a.lda('#', ZPACK >> 8); a.bne('pg0')
    a.label('pages')                           # Seiten von X nach A kopieren, liest das RAM unter dem KERNAL
    a.ldy('#', 0); a.sty('zp', ptr); a.sty('zp', src)
    a.label('pg0'); a.sta('zp', ptr + 1); a.stx('zp', src + 1); a.sei(); a.lda('#', 0x34); a.sta('zp', 1)
    a.ldy('#', 0); a.ldx('zp', cnt)            # cnt = Zahl der Seiten
    a.label('pg1'); a.lda('indy', src); a.sta('indy', ptr); a.iny(); a.bne('pg1')
    a.inc('zp', src + 1); a.inc('zp', ptr + 1); a.dex(); a.bne('pg1')
    a.lda('#', 0x37); a.sta('zp', 1); a.cli(); a.rts()

    # --- den Sender der Zone erzeugen. Unterwegs: ptr = Ziel, tp = Folge je Bitpaar, src = Tabelle der
    # Folgen, gi = Befehle, bp = naechster Tabellenplatz, chk = naechste Seite fuer lange Zugriffe
    # (deren Platz am Seitenanfang ist sonst frei), pp = PLO: Tabellenplatz je Bitpaar
    a.label('emit')
    a.ldy('#', 0); a.sta('indy', ptr); a.inc('zp', ptr); a.bne('em1'); a.inc('zp', ptr + 1)
    a.label('em1'); a.rts()
    a.label('getop')
    a.ldy('#', 0); a.lda('indy', gi); a.inc('zp', gi); a.bne('ge1'); a.inc('zp', gi + 1)
    a.label('ge1'); a.rts()
    a.label('gen')
    a.lda('#', 0x36); a.sta('zp', 1)           # RAM unter dem BASIC lesbar machen, bis alles gewandelt ist
    a.lda('#', SENDER & 255); a.sta('zp', ptr); a.lda('#', SENDER >> 8); a.sta('zp', ptr + 1)
    a.lda('#', PLO & 255); a.sta('zp', pp); a.lda('#', PLO >> 8); a.sta('zp', pp + 1)
    for reg, name in ((tp, 'zseq'), (src, 'zfol')):
        a.lda('abs', name); a.sta('zp', reg); a.lda('abs', name, 1); a.sta('zp', reg + 1)
    a.lda('abs', 'zsect'); a.sta('zp', bp); a.lda('#', TABLES >> 8); a.sta('zp', bp + 1); a.sta('zp', chk)
    a.lda('abs', 'zper'); a.sta('zp', cnt)
    a.label('gp')
    a.ldy('#', 0); a.lda('indy', tp); a.asl(); a.tay()
    a.lda('indy', src); a.sta('zp', gi); a.iny(); a.lda('indy', src); a.sta('zp', gi + 1)
    a.inc('zp', tp); a.bne('go1'); a.inc('zp', tp + 1)
    a.label('go1')
    a.jsr('abs', 'getop'); a.cmp('#', 5); a.bcs('gl')
    a.tax(); a.lda('absx', 'opc'); a.jsr('abs', 'emit')
    a.cpx('#', 3); a.bcs('gst')
    a.cpx('#', 1); a.bne('go1'); a.lda('#', 0xC0); a.jsr('abs', 'emit'); a.jmp('abs', 'go1')
    a.label('gst'); a.lda('#', 0x00); a.jsr('abs', 'emit'); a.lda('#', 0xDD); a.jsr('abs', 'emit')
    a.clc(); a.lda('zp', pp); a.adc('#', 2); a.sta('zp', pp); a.bcc('gs1'); a.inc('zp', pp + 1)
    a.label('gs1'); a.lda('zp', tp); a.cmp('abs', 'zseqe'); a.bne('gp')
    a.lda('zp', tp + 1); a.cmp('abs', 'zseqe', 1); a.bne('gp')
    a.ldx('#', 0)
    a.label('gt'); a.lda('absx', 'gtail'); a.jsr('abs', 'emit'); a.inx(); a.cpx('#', 11); a.bne('gt')
    a.rts()
    a.label('gl')
    a.tax(); a.lda('absx', 'opc'); a.jsr('abs', 'emit')
    a.cpx('#', 7); a.bcs('gslow')
    a.lda('zp', bp); a.sta('zp', acc); a.lda('zp', bp + 1); a.sta('zp', bits)
    a.dec('zp', cnt); a.beq('gpage')
    a.clc(); a.lda('zp', bp); a.adc('abs', 'zsect'); a.sta('zp', bp); a.jmp('abs', 'gplace')
    a.label('gpage'); a.lda('abs', 'zper'); a.sta('zp', cnt); a.lda('abs', 'zsect'); a.sta('zp', bp)
    a.inc('zp', bp + 1); a.jmp('abs', 'gplace')
    a.label('gslow'); a.lda('#', 0); a.sta('zp', acc); a.lda('zp', chk); a.sta('zp', bits); a.inc('zp', chk)
    a.label('gplace')                          # Operand = Platz - 1, denn Y = Sektor + 1
    a.sec(); a.lda('zp', acc); a.sbc('#', 1); a.sta('zp', blk); a.lda('zp', bits); a.sbc('#', 0); a.sta('zp', grp)
    a.lda('zp', blk); a.jsr('abs', 'emit'); a.lda('zp', grp); a.jsr('abs', 'emit')
    a.sec(); a.lda('zp', bits); a.sbc('#', TABLES >> 8); a.sta('zp', bits)
    a.jsr('abs', 'getop'); a.sta('zp', pos); a.and_('#', 15); a.asl(); a.tay()
    a.lda('zp', acc); a.sta('indy', pp); a.iny(); a.lda('zp', bits); a.sta('indy', pp)
    a.lda('zp', pos); a.lsr(); a.lsr(); a.lsr(); a.lsr(); a.cmp('#', 15); a.beq('gq'); a.asl(); a.tay()
    a.lda('zp', acc); a.sta('indy', pp); a.iny(); a.lda('zp', bits); a.ora('#', 0x80); a.sta('indy', pp)
    a.label('gq'); a.jmp('abs', 'go1')
    a.label('opc'); a.data([0xEA, 0x4B, 0x4A, 0x8D, 0x8E, 0xB9, 0xBE, 0xB9, 0xBE])
    a.label('gtail'); a.data([0xEA] * 3 + [0xA9, IDLE, 0x8D, 0x00, 0xDD, 0x4C]); a._ref('abs', 'back')

    # --- Menue, einzelne Spur, Batch-Lauf
    import bedienung
    bedienung.add(a, say)
    a.label('moved'); a.data([0])
    # --- nenc Sektoren ab Seite A wandeln
    a.label('encode')
    a.sta('zp', src + 1); a.lda('#', 0x36); a.sta('zp', 1)         # RAM unter dem BASIC lesbar
    a.lda('#', 0); a.sta('zp', sec); a.sta('zp', src)
    a.lda('#', PREBUF & 255); a.sta('zp', bp)
    a.lda('#', PREBUF >> 8); a.sta('zp', bp + 1)
    a.label('enc')
    a.lda('#', GCRBUF & 255); a.sta('zp', ptr); a.lda('#', GCRBUF >> 8); a.sta('zp', ptr + 1)
    a.lda('#', 8); a.sta('zp', bits)
    a.lda('#', 7); a.jsr('abs', 'byte')
    a.ldy('#', 0); a.sty('zp', chk)
    a.label('ed'); a.lda('indy', src); a.eor('zp', chk); a.sta('zp', chk)
    a.lda('indy', src); a.jsr('abs', 'byte'); a.iny(); a.bne('ed')
    a.lda('zp', chk); a.jsr('abs', 'byte')
    a.lda('#', 0); a.jsr('abs', 'byte'); a.lda('#', 0); a.jsr('abs', 'byte')
    # verteilen nach Tabelle dest: 0-63 = Platz im Puffer, $FF = live, $FE = fest
    a.lda('#', PLO & 255); a.sta('zp', tp); a.lda('#', PLO >> 8); a.sta('zp', tp + 1)
    a.lda('#', GCRBUF & 255); a.sta('zp', ptr); a.lda('#', GCRBUF >> 8); a.sta('zp', ptr + 1)
    a.lda('abs', 'zdest'); a.sta('zp', gi); a.lda('abs', 'zdest', 1); a.sta('zp', gi + 1)
    a.lda('#', 325 - 256); a.sta('zp', cnt); a.lda('#', 2); a.sta('zp', grp)
    a.label('dg'); a.ldy('#', 0); a.lda('indy', ptr); a.sta('zp', acc)
    a.lda('indy', gi); a.cmp('#', 0xFE); a.bne('d0'); a.jmp('abs', 'dn'); a.label('d0'); a.bcs('dl')
    a.tay(); a.lda('zp', acc); a.sta('indy', bp); a.jmp('abs', 'dn')
    a.label('dl')
    for n, (hi, lo) in enumerate(((7, 5), (6, 4), (3, 1), (2, 0))):
        a.ldx('#', IDLE)
        a.lda('zp', acc); a.and_('#', 1 << hi); a.beq(f'x{n}'); a.ldx('#', CLK); a.label(f'x{n}')
        a.lda('zp', acc); a.and_('#', 1 << lo); a.beq(f'y{n}')
        a.txa(); a.ora('#', DAT); a.tax(); a.label(f'y{n}')
        a.ldy('#', 0); a.lda('indy', tp); a.sta('zp', pp); a.iny(); a.lda('indy', tp)
        a.ldy('zp', sec); a.asl(); a.bcs(f'v{n}')      # Bit 15: zweites Paar, kommt nach Bit 7/6
        a.lsr(); a.adc('#', TABLES >> 8); a.sta('zp', pp + 1)
        a.txa(); a.sta('indy', pp); a.jmp('abs', f'w{n}')
        a.label(f'v{n}'); a.lsr(); a.clc(); a.adc('#', TABLES >> 8); a.sta('zp', pp + 1)
        a.txa(); a.and_('#', 0x30); a.asl(); a.asl(); a.ora('indy', pp); a.sta('indy', pp)
        a.label(f'w{n}')
        a.clc(); a.lda('zp', tp); a.adc('#', 2); a.sta('zp', tp); a.bcc(f'z{n}'); a.inc('zp', tp + 1); a.label(f'z{n}')
    a.label('dn')
    a.inc('zp', ptr); a.bne('d1'); a.inc('zp', ptr + 1); a.label('d1')
    a.inc('zp', gi); a.bne('d2'); a.inc('zp', gi + 1); a.label('d2')
    a.dec('zp', cnt); a.beq('dq'); a.jmp('abs', 'dg')
    a.label('dq'); a.dec('zp', grp); a.beq('dr'); a.jmp('abs', 'dg'); a.label('dr')
    a.clc(); a.lda('zp', bp); a.adc('#', CHUNK); a.sta('zp', bp)
    a.bcc('ds'); a.inc('zp', bp + 1); a.label('ds')
    a.inc('zp', src + 1); a.inc('zp', sec); a.lda('zp', sec); a.cmp('abs', 'nenc'); a.beq('encx')
    a.jmp('abs', 'enc')
    a.label('encx'); a.lda('#', 0x37); a.sta('zp', 1); a.rts()

    # --- schreiben und pruefen; A = OK oder Fehler
    a.label('dowrite')
    a.lda('#', 2); a.jsr('abs', 'step'); say('t_one')

    # --- upload drive code with M-W, start with M-E
    a.jsr('abs', 'open15'); a.bcc('wr2')
    a.label('wrx'); a.jsr('abs', 'shut'); a.lda('#', E_DISK); a.rts()
    a.label('wr2')
    mw = lambda ad, b: b'M-W' + ad.to_bytes(2, 'little') + bytes([len(b)]) + b
    a.lda('abs', SPUR); a.sta('abs', 'trk', 7); a.sta('abs', 'chkcmds', len(MODE1541) + 1 + 3 + 7)
    trk = [mw(DTRK, b'\0'), b'M-E' + BOOT.to_bytes(2, 'little')]
    def checker(sectors):
        c, start = drive_check(sectors)
        return ([MODE1541, b'I0', mw(DTRK, b'\0')] + [mw(CHECK + o, c[o:o + 32]) for o in range(0, len(c), 32)]
                + [b'M-E' + start.to_bytes(2, 'little'), b'M-R' + CHECKRES.to_bytes(2, 'little') + b'\3'])
    chkcmds = checker(21)
    x, y = (b''.join(bytes([len(c)]) + c for c in checker(n)) for n in (21, 17))
    chkpos = [k for k in range(len(x)) if x[k] != y[k]]
    assert len(chkpos) == 1 and x[chkpos[0]] == 21
    a.lda('abs', 'zsect'); a.sta('abs', 'chkcmds', chkpos[0])
    commands('init', 2); a.bcs('wrx2')
    a.lda('#', ZPACK & 255); a.sta('zp', ptr); a.lda('#', ZPACK >> 8); a.sta('zp', ptr + 1)
    a.lda('#', IMAGE & 255); a.ldx('#', IMAGE >> 8); a.ldy('abs', 'zcmdn'); a.jsr('abs', 'mwsend'); a.bcs('wrx2')
    a.lda('#', BOOT & 255); a.ldx('#', BOOT >> 8); a.ldy('#', BOOTBLOCKS); a.jsr('abs', 'mwsend'); a.bcs('wrx2')
    commands('trk', 2); a.bcc('wr3')
    a.label('wrx2'); a.jmp('abs', 'wrx'); a.label('wr3')

    # --- quiet machine: no IRQ, screen or sprites
    a.sei()
    a.lda('#', 0); a.sta('abs', 0xD015)
    a.lda('abs', 0xD011); a.and_('#', 0x6F); a.sta('abs', 0xD011)
    a.lda('#', IDLE); a.sta('abs', 0xDD00)
    a.ldy('#', 40)                              # > 1 frame, lets the DOS release the bus
    a.label('dly'); a.ldx('#', 0); a.label('dl2'); a.dex(); a.bne('dl2'); a.dey(); a.bne('dly')
    a.label('rdy'); a.bit('abs', 0xDD00); a.bvc('wpr'); a.bmi('rdy')
    a.lda('#', CLK); a.sta('abs', 0xDD00)
    a.label('rd2'); a.bit('abs', 0xDD00); a.bpl('rd2')
    a.lda('#', IDLE); a.sta('abs', 0xDD00)
    a.jmp('abs', 'pre')
    a.label('wpr'); a.lda('#', DAT); a.sta('abs', 0xDD00)
    a.label('wp2'); a.bit('abs', 0xDD00); a.bvc('wp2')
    a.lda('#', E_DISK); a.jmp('abs', 'exit')

    # --- 1344 Pufferbyte: Startimpuls auf CLK, 8 Datenbit im Abstand von 18 Takten, keine Quittung
    a.label('pre')
    a.lda('#', 0x36); a.sta('zp', 1)           # BASIC-ROM aus: dort liegen Tabellen
    a.lda('#', PREBUF & 255); a.sta('zp', bp); a.lda('#', PREBUF >> 8); a.sta('zp', bp + 1)
    a.lda('abs', 'zbuf', 1); a.sta('zp', grp); a.lda('abs', 'zbuf'); a.sta('zp', cnt)
    a.ldy('#', 40); a.label('pw'); a.dey(); a.bne('pw')
    a.label('pb'); a.ldy('#', 0); a.lda('indy', bp); a.sta('zp', acc)
    a.lda('#', CLK); a.sta('abs', 0xDD00)
    for _ in range(8):                         # 6 + 2 + 2 + 2 + 2 + 4 = 18 Takte
        a.lsrm('abs', acc); a.lda('#', 0x38); a.ror(); a.lsr(); a.lsr(); a.sta('abs', 0xDD00)
    a.pad(14); a.lda('#', IDLE); a.sta('abs', 0xDD00)
    a.ldy('#', 8); a.label('pg'); a.dey(); a.bne('pg')      # Zeit zum Ablegen
    a.inc('zp', bp); a.bne('pc'); a.inc('zp', bp + 1); a.label('pc')
    a.lda('zp', cnt); a.bne('pd'); a.dec('zp', grp); a.label('pd')
    a.dec('zp', cnt); a.lda('zp', cnt); a.ora('zp', grp); a.beq('pe'); a.jmp('abs', 'pb'); a.label('pe')

    # --- write phase: one pass of the unrolled sender per sector
    a.lda('#', 0); a.sta('zp', sec)
    a.lda('#', 0x38); a.sta('abs', 0xDD02)     # nur ATN, CLK, DATA als Ausgang: ALR loescht Bit 0-2
    a.label('ws')
    a.ldy('#', 0); a.ldx('#', 0)                # coarse wait with timeout (~0.8 s)
    a.label('wc'); a.bit('abs', 0xDD00); a.bvc('wg'); a.dex(); a.bne('wc'); a.dey(); a.bne('wc')
    a.lda('#', E_TIMEOUT); a.jmp('ind', 'vtime')
    a.label('wg')
    a.ldy('zp', sec); a.bne('fine')
    a.lda('#', 0xFF)                            # CIA 2 timers count the write phase
    for r in range(4, 8):
        a.sta('abs', 0xDD00 + r)
    a.lda('#', 0x59); a.sta('abs', 0xDD0F); a.lda('#', 0x11); a.sta('abs', 0xDD0E)
    a.label('fine')
    for _ in range(max(0, 256 - (a.pc & 255)) if (a.pc & 255) > 190 else 0):
        a.nop()                                 # keep the timed branches below within one page
    a.label('f0'); a.bit('abs', 0xDD00); a.bmi('f0')
    for i, d in enumerate(DIFF):
        a.pad(gaps[i]); a.bit('abs', 0xDD00)
        (a.bpl if i % 2 else a.bmi)(f's{i}'); a.pad(d + 1); a.label(f's{i}')
    assert a.labels['f0'] >> 8 == a.pc >> 8
    a.iny()                                    # Y = Sektor + 1
    a.label('goslide'); a.jmp('abs', 0)        # Einsprung je nach Zone und Abgleich, siehe zslide
    for _ in range(max(0, 256 - (a.pc & 255)) if (a.pc & 255) + SLIDE > 255 else 0):
        a.nop()
    a.label('slide'); a.data([0xC9] * (SLIDE - 2) + [0xC5, 0xEA])  # r Byte vor dem Ende: r + 1 Takte
    a.label('slend'); a.jmp('abs', SENDER)     # vom C64 selbst erzeugt, siehe 'gen'
    assert a.labels['slide'] >> 8 == a.labels['slend'] - 1 >> 8
    a.label('vback'); a._ref('abs', 'back1')
    a.label('vtime'); a._ref('abs', 'exit')
    a.label('back'); a.jmp('ind', 'vback')
    a.label('back1')
    a.sty('zp', sec); a.cpy('abs', 'zsect'); a.beq('fin'); a.jmp('abs', 'ws')
    a.label('fin')
    a.lda('#', 0); a.sta('abs', 0xDD0E)
    a.lda('#', OK)
    a.label('exit')
    a.pha(); a.lda('#', 0x37); a.sta('zp', 1)
    a.lda('abs', 0xD011); a.and_('#', 0x7F); a.ora('#', 0x10); a.sta('abs', 0xD011)
    a.lda('#', IDLE); a.sta('abs', 0xDD00)
    a.lda('#', 0x3F); a.sta('abs', 0xDD02)
    a.pla(); a.cli()
    a.cmp('#', OK); a.beq('verify'); a.rts()

    a.label('pause')                            # 3 s: the drive resets itself
    a.lda('zp', 0xA2); a.sta('abs', 'pstart')         # die Uhr nicht stellen, der Batch-Lauf misst damit
    a.label('pa1'); a.bit('abs', 0xDD00)        # (bus access keeps the drive in step in VICE)
    a.lda('zp', 0xA2); a.sec(); a.sbc('abs', 'pstart'); a.cmp('#', 180); a.bcc('pa1'); a.rts()
    a.label('pstart'); a.data([0])

    # --- check the new track: GEOS gaps, then the data
    a.label('verify')
    a.lda('#', S_CHECK); a.sta('abs', STAGE)
    a.jsr('abs', 'pause')
    a.jsr('abs', 'done'); a.lda('#', 3); a.jsr('abs', 'step')
    a.lda('#', 0); a.sta('zp', 0x90); a.sta('zp', pos); a.sta('zp', acc)
    a.jsr('abs', 'open15'); a.bcs('vf')
    commands('chkcmds', len(chkcmds)); a.bcs('vf')
    a.ldx('#', 15); a.jsr('abs', 0xFFC6); a.bcs('vf')
    a.jsr('abs', 0xFFCF); a.sta('zp', cnt)
    a.jsr('abs', 0xFFCF); a.sta('zp', pos)      # gaps passed
    a.jsr('abs', 0xFFCF); a.sta('zp', acc)
    a.jsr('abs', 0xFFCC)
    a.ldx('zp', pos); a.jsr('abs', 'num')
    say('t_of1'); a.ldx('abs', 'zchk'); a.jsr('abs', 'num'); say('t_of2')
    a.lda('zp', cnt); a.cmp('#', 1); a.bne('vf')
    a.lda('zp', pos); a.cmp('abs', 'zchk'); a.beq('vd')
    a.label('vf'); a.jsr('abs', 'shut'); a.lda('#', E_GEOS); a.rts()
    a.label('vd')
    a.jsr('abs', 'shut')
    a.jsr('abs', 'done'); a.lda('#', 4); a.jsr('abs', 'step')
    a.lda('#', 1); a.sta('zp', grp); a.jsr('abs', 'rdtrk'); a.bcs('ve')
    a.lda('zp', bits); a.beq('good')
    a.label('ve'); a.lda('#', E_DATA); a.rts()
    a.label('good')
    a.jsr('abs', 'done'); a.lda('#', OK); a.rts()

    def table(name, cmdlist):
        a.label(name)
        for c in cmdlist:
            a.data([len(c)]); a.data(c)
    table('trk', trk)
    table('chkcmds', chkcmds)
    table('init', [MODE1541, b'I0'])
    table('u1', [b'U1 2 0 %d 00' % TRACK])
    table('bp', [b'B-P 2 0'])
    a.label('hash'); a.data(b'#')
    # --- je Zone: Laufwerkscode als M-W-Befehle, Folge je Bitpaar, Befehle der Folgen, Verteilung
    packs = b''                                # Code auf volle 32 Byte ergaenzt, dahinter der Boot-Code
    for k, z in enumerate(data):
        a.labels[f'zc{k}'] = PACKS + len(packs)
        assert len(z['pack']) <= RAW - ZPACK and -(-z['boot'] // 32) == BOOTBLOCKS
        packs += z['pack']
        a.label(f'zi{k}'); a.data(z['index']); a.label(f'ze{k}')
        for n, ops in enumerate(z['seqs']):
            a.label(f'zs{k}_{n}'); a.data(encode_ops(ops))
        assert len(z['seqs']) <= 128
        a.label(f'zf{k}')
        for n in range(len(z['seqs'])):
            a._ref('abs', f'zs{k}_{n}')
        same = next((j for j in range(k) if data[j]['dest'] == z['dest']), None)       # Zone 1, 2 und 4 verteilen gleich
        if same is None:
            a.label(f'zd{k}'); a.data(z['dest'])
        else:
            a.labels[f'zd{k}'] = a.labels[f'zd{same}']
    a.label('ztab')
    rows = []
    for k, z in enumerate(data):
        row, zone = a.pc, z['zone']
        a.data([zone.sectors, -(-z['drive'] // 32), 2 * zone.sectors - 1, (a.labels['slend'] - z['first'] + 4) & 255,
                0, z['per_page']])
        a.data((zone.sectors * CHUNK).to_bytes(2, 'little'))
        for name in (f'zc{k}', f'zi{k}', f'ze{k}', f'zf{k}', f'zd{k}'):
            a._ref('abs', name)
        rows.append(row); assert a.pc - row == ZROW
    a.label('zoff'); a.data(r - rows[0] for r in rows)
    a.label('zidx'); a.data([0])
    a.label('nenc'); a.data([0])
    a.label('zparm')
    for name, n in (('zsect', 1), ('zcmdn', 1), ('zchk', 1), ('zslide', 1), ('zfree', 1), ('zper', 1), ('zbuf', 2),
                    ('zcmd', 2), ('zseq', 2), ('zseqe', 2), ('zfol', 2), ('zdest', 2)):
        a.label(name); a.data([0] * n)
    assert a.pc - a.labels['zparm'] == ZROW
    text = b''
    for name, t in TEXTE.items():
        assert name not in a.labels
        if name in IM_PROGRAMM:
            a.label(name); a.data(petscii(name, t)); continue
        a.labels[name] = TEXTS + len(text); text += petscii(name, t)
    a.label('rti'); a.data([0x40])
    assert TEXTS + len(text) <= 0xFFFA, len(text)
    text += bytes(0xFFFA - TEXTS - len(text)) + a.labels['rti'].to_bytes(2, 'little') * 3     # NMI waehrend das KERNAL aus ist
    for name in ['chkcmds', 'trk', 'init', 'u1', 'bp', 'hash', *TEXTE]:
        a.labels[name + '_lo'], a.labels[name + '_hi'] = a.labels[name] & 255, a.labels[name] >> 8
    assert a.pc <= ZPACK, (hex(a.pc), hex(ZPACK))
    free = ZPACK - a.pc
    end = a.pc
    import abgleich
    module, a.labels['testraw'], cal = abgleich.module(a.labels)
    a.data(bytes(RAW - a.pc)); a.data(module); a.data(bytes(GCRBUF - a.pc)); a.data(text)
    assert a.pc == GCRBUF + (MODCOPY + 0x2000 - TEXTS)
    a.labels['packsrc'] = a.pc >> 8
    assert len(packs) <= 0x1000, len(packs)
    a.data(packs + bytes(0x1000 - len(packs)))
    info = dict(lader=lader, c64_end=end, frei=free, texte=len(text.rstrip(b'\0')), module=cal, c64_labels=a.labels, f0=a.labels['f0'], sync=(gaps, smin, smax), zones=data)
    stub = bytes((0x0B, 0x08, 10, 0, 0x9E)) + b'%d' % PROG + b'\0\0\0'      # 10 SYS 2061
    assert 0x0801 + len(stub) == PROG
    LABELS.update(a.labels)
    return stub + a.link(), info


if __name__ == '__main__':
    prg, info = c64_program()
    dist = Path(__file__).resolve().parents[1] / 'dist'
    dist.mkdir(exist_ok=True)
    out = dist / 'geos-gap-repair.prg'
    out.write_bytes(b'\x01\x08' + prg)
    if '--d64' in sys.argv:                        # Disketten-ID = Versionsnummer
        disk = dist / f'geos-gap-repair-{VERSION.lower()}.d64'
        subprocess.run(['c1541', '-format', f'geos gap repair,{VERSION[-2:]}', 'd64', str(disk), '-attach', str(disk),
                        '-write', str(out), 'geos gap repair'], check=True, capture_output=True)
    if '--asm' in sys.argv:
        import listing
        listing.write()
    print(f"C64 bis ${info['c64_end']:04X}, frei {info['frei']}, Schnelllader {info['lader']} Byte in der Floppy, Abgleich {info['module']}", file=sys.stderr)
    for z in info['zones']:
        print({k: z[k] for k in ('margin', 'first', 'drive', 'boot', 'sender', 'pages')}, 'Folgen', len(z['seqs']), file=sys.stderr)
