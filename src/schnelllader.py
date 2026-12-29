"""Schnelllader ab V0.10: liest oder vergleicht eine Spur, ohne genaue Takte.

Jedes Bit wird quittiert. Der Sender zieht DATA (1) oder CLK (0), der Empfaenger antwortet auf der anderen Leitung,
der Sender gibt frei, der Empfaenger gibt frei. Jede Seite darf beliebig langsam sein; nach dem Freigeben vergehen beim
Empfaenger mindestens 13 Takte, bis er wieder hinsieht, damit die Leitung sicher oben ist.

Ablauf: Der C64 schickt die Spur, dann je Sektor einen Auftrag (siehe lreq: Nummer, nur vergleichen oder Ende). Die Floppy liest ihn
mit dem Lesejob ihres DOS (prueft Header und Pruefsumme) und schickt das Ergebnis des Jobs und drei Summen ueber den
Inhalt (24 Bit). Beim Lesen folgen die 256 Byte, beim Vergleichen genuegen die Summen."""
# Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
import build
from asm6502 import Asm

CODE, BUF = 0x0400, 0x0300                     # Puffer 1 und 2, Puffer 0 der Floppy
RETRY = 6                                      # so oft wird ein Sektor angefordert
STEP = {21: 10, 19: 8, 18: 7, 17: 8}           # Abstand der Sektoren beim Lesen, teilerfremd zur Sektorzahl. Gemessen, mit
STEPV = {21: 8, 19: 8, 18: 7, 17: 7}           # etwas Luft: zu knapp kostet nur Zeit (je Sektor eine Umdrehung mehr). STEPV: vergleichen
SLOW = 0                                       # nur fuer Tests: zusaetzliche Wartezeit je Bit in der Floppy (NOPs)
STALL = STALL64 = 0                            # nur fuer Tests: Pause (mal 5 Takte), bevor die Floppy / der C64 auf das Loslassen achtet, wie ein Interrupt
SLOW64 = 0                                     # dasselbe im C64


def sums(a, name, load, s):
    """drei fortlaufende Summen ueber 256 Byte: erkennen auch vertauschte Bytes"""
    a.lda('#', 0)
    for k in s:
        a.sta('zp', k)
    a.ldy('#', 0)
    a.label(name); load()
    for k in s:
        a.clc(); a.adc('zp', k); a.sta('zp', k)
    a.iny(); a.bne(name)


def drive_code():
    a = Asm(CODE)
    SP, TRK, ACC, OUT, S1, S2, S3, IDX = range(0x08, 0x10)      # Header-Plaetze der Puffer 1-4, hier unbenutzt

    def wait(name, mask, low, end='dead'):
        """warten, bis die Leitung low (oder frei) ist; X und OUT sind die Zeitgrenze (etwa 0,8 s)"""
        a.lda('#', mask)
        a.label(name); a.bit('abs', 0x1800)
        (a.bne if low else a.beq)(name + 'x')
        a.inx(); a.bne(name); a.dec('zp', OUT); a.bne(name); a.beq(end)
        a.label(name + 'x')

    def out(v):
        a.lda('#', v); a.sta('abs', 0x1800)
    def stall(n):
        if STALL:
            a.txa(); a.pha(); a.ldx('#', STALL); a.label(n); a.dex(); a.bne(n); a.pla(); a.tax()
    a.jmp('abs', 'begin')
    a.label('dead1'); a.ldx('zp', SP); a.txs()     # der C64 antwortet nicht: Leitungen frei, zurueck ins DOS
    a.label('quit'); out(0); a.rts()
    a.label('begin'); a.tsx(); a.stx('zp', SP); a.ldx('#', 0); a.stx('zp', OUT)
    out(2); wait('r0', 4, True, 'dead1'); out(0); stall('q1'); wait('r1', 4, False, 'dead1')      # DATA low: bereit
    a.jsr('abs', 'rx'); a.lsr(); a.sta('zp', TRK)
    a.label('main'); a.jsr('abs', 'rx'); a.sta('abs', 'mode'); a.asl(); a.bmi('quit')
    a.lda('abs', 'mode'); a.and_('#', 0x3E); a.lsr(); a.sta('zp', 0x07); a.lda('zp', TRK); a.sta('zp', 0x06)
    a.lda('#', 0x80); a.sta('zp', 0x00)
    a.label('job'); a.lda('zp', 0x00); a.bmi('job')
    a.pha(); a.jsr('abs', 'tx'); a.pla(); a.cmp('#', 1); a.bne('main')
    sums(a, 'su', lambda: a.lda('absy', BUF), (S1, S2, S3))
    for k in (S1, S2, S3):
        a.lda('zp', k); a.jsr('abs', 'tx')
    a.lda('abs', 'mode'); a.bmi('main')
    a.lda('#', 0); a.sta('zp', IDX)
    a.label('d1'); a.ldx('zp', IDX); a.lda('absx', BUF); a.jsr('abs', 'tx'); a.inc('zp', IDX); a.bne('d1'); a.beq('main')

    a.label('tx')                              # Byte in A senden, Bit 0 zuerst
    a.sta('zp', ACC); a.ldx('#', 0); a.stx('zp', OUT); a.ldy('#', 8)
    a.label('t0')
    for _ in range(SLOW):
        a.nop()
    a.lsrm('zp', ACC); a.bcs('t1')
    out(8); wait('ta', 1, True); out(0); stall('q2'); wait('tb', 1, False)
    a.dey(); a.bne('t0'); a.rts()
    a.label('t1'); out(2); wait2 = lambda n, low: wait(n, 4, low)
    wait2('tc', True); out(0); stall('q3'); wait2('td', False)
    a.dey(); a.bne('t0'); a.rts()

    a.label('dead'); a.jmp('abs', 'dead1')
    a.label('rx')                              # Byte empfangen
    a.ldx('#', 0); a.stx('zp', OUT); a.ldy('#', 8)
    a.label('x0'); a.lda('abs', 0x1800); a.and_('#', 5); a.bne('x3')
    a.inx(); a.bne('x0'); a.dec('zp', OUT); a.bne('x0'); a.beq('dead')
    a.label('x3'); a.lsr(); a.bcs('x1')        # Bit 0 = DATA low = 1, Bit 2 = CLK low = 0
    out(2); a.lda('#', 4); a.label('xb'); a.bit('abs', 0x1800); a.beq('x2'); a.inx(); a.bne('xb'); a.dec('zp', OUT); a.bne('xb'); a.beq('dead')
    a.label('x2'); a.clc(); a.bcc('x4')
    a.label('x1'); out(8); a.lda('#', 1); a.label('xc'); a.bit('abs', 0x1800); a.beq('x5'); a.inx(); a.bne('xc'); a.dec('zp', OUT); a.bne('xc'); a.beq('dead')
    a.label('x5'); a.sec()
    a.label('x4'); out(0); a.rorm('zp', ACC); a.nop(); a.nop(); a.dey(); a.bne('x0')
    a.lda('zp', ACC); a.rts()
    a.label('mode'); a.data([0])
    code = a.link()
    assert a.pc <= 0x0600, hex(a.pc)
    return code


def add(a, commands):
    """C64-Teil. 'rdtrk' liest (grp = 0) oder vergleicht (grp = 1) wie 'rddos', bits = 0: gleich."""
    IDLE, CLK, DAT = build.IDLE, build.CLK, build.DAT
    cnt, sec, acc, bits, src, chk, grp, pos, blk = 0x03, 0x04, 0x06, 0x07, 0x08, 0x0C, 0x0E, 0x0F, 0x10
    S = (0x11, 0x12, 0x13)
    code = drive_code()
    blocks = -(-len(code) // 32)

    def release():
        a.lda('#', IDLE); a.sta('abs', 0xDD00)

    def wait(name, done):
        """bis die Bedingung (Sprungbefehl auf N = DATA, V = CLK) gilt; X und cnt sind die Zeitgrenze (etwa 0,7 s)"""
        a.label(name); a.bit('abs', 0xDD00); getattr(a, done)(name + 'x')
        a.inx(); a.bne(name); a.dec('zp', cnt); a.bne(name); a.jmp('abs', 'ldead'); a.label(name + 'x')

    def stall(n):
        if STALL64:
            a.txa(); a.pha(); a.ldx('#', STALL64); a.label(n); a.dex(); a.bne(n); a.pla(); a.tax()

    a.label('rdtrk')
    a.lda('abs', build.LFAIL); a.cmp('#', 2); a.bcc('rt1'); a.jmp('abs', 'rddos')
    a.label('rt1'); a.jsr('abs', 'lfast'); a.bcc('rt9')
    a.lda('abs', build.RDERR); a.bne('rt8')
    a.lda('zp', pos); a.beq('rt3')             # schon gezeigte Punkte zuruecknehmen
    a.label('rt2'); a.lda('#', 0x9D); a.jsr('abs', 'out'); a.dec('zp', pos); a.bne('rt2')
    a.label('rt3'); a.jsr('abs', 'rddos'); a.bcs('rt9')
    a.inc('abs', build.LFAIL); a.clc(); a.rts()    # das DOS kann es, der Schnelllader nicht
    a.label('rt8'); a.sec(); a.label('rt9'); a.rts()

    a.label('lfast')
    a.tsx(); a.stx('abs', build.LSP)
    a.lda('#', 0); a.sta('zp', pos); a.sta('zp', bits); a.sta('zp', sec); a.sta('zp', src); a.sta('zp', 0x90)
    a.lda('#', 1); a.sta('abs', build.RDERR)
    a.jsr('abs', 'open15'); a.bcs('lbad'); commands('init', 2); a.bcs('lbad'); a.jsr('abs', 'drvst'); a.bcs('lbad')
    a.lda('#', 0); a.sta('abs', build.RDERR)
    a.lda('#', 'lcode_lo'); a.sta('zp', 0xFB); a.lda('#', 'lcode_hi'); a.sta('zp', 0xFC)
    a.lda('#', CODE & 255); a.ldx('#', CODE >> 8); a.ldy('#', blocks); a.jsr('abs', 'mwsend'); a.bcs('lbad')
    commands('lme', 1); a.bcc('lgo')
    a.label('lbad'); a.jsr('abs', 'shut'); a.sec(); a.rts()
    a.label('lgo')
    a.ldx('#', 4); a.jsr('abs', 'ldelay')      # das DOS gibt nach dem Befehl den Bus frei
    a.ldx('#', 0); a.stx('zp', cnt)
    wait('lr0', 'bpl'); a.lda('#', CLK); a.sta('abs', 0xDD00); wait('lr1', 'bmi'); release()
    a.lda('abs', build.SPUR); a.sec(); a.rol(); a.jsr('abs', 'ltx')     # erstes Bit 1: die Floppy achtet vielleicht noch auf CLK
    a.label('ls0'); a.lda('#', RETRY); a.sta('zp', blk)
    a.label('ls1')
    a.lda('zp', sec); a.clc(); a.adc('#', build.RAW >> 8); a.sta('zp', src + 1)
    a.lda('zp', sec); a.ldx('zp', grp); a.beq('ls2'); a.ora('#', 0x40)
    a.label('ls2'); a.jsr('abs', 'lreq'); a.ldx('zp', grp); a.beq('ls3'); a.jsr('abs', 'lsum')     # waehrend die Floppy liest
    a.label('ls3'); a.jsr('abs', 'lstat'); a.cmp('#', 1); a.bne('ls8')
    a.jsr('abs', 'lrx'); a.sta('abs', build.LSUMS); a.jsr('abs', 'lrx'); a.sta('abs', build.LSUMS + 1); a.jsr('abs', 'lrx'); a.sta('abs', build.LSUMS + 2)
    a.lda('zp', grp); a.bne('ls5')
    a.sta('zp', chk)
    a.label('ls4'); a.jsr('abs', 'lrx'); a.ldy('zp', chk); a.sta('indy', src); a.inc('zp', chk); a.bne('ls4')
    a.jsr('abs', 'lsum')
    a.label('ls5')
    for k in range(3):
        a.lda('zp', S[k]); a.cmp('abs', build.LSUMS + k); a.bne('ls8')
    a.label('ls6'); a.jsr('abs', 'dot'); a.inc('zp', pos)
    a.ldx('abs', 'zidx'); a.lda('zp', grp); a.beq('lt0'); a.inx(); a.inx(); a.inx(); a.inx()
    a.label('lt0'); a.lda('zp', sec); a.clc(); a.adc('absx', 'lstep'); a.cmp('abs', 'zsect'); a.bcc('lt1'); a.sbc('abs', 'zsect')
    a.label('lt1'); a.sta('zp', sec); a.lda('zp', pos); a.cmp('abs', 'zsect'); a.beq('lt2'); a.jmp('abs', 'ls0')
    a.label('lt2'); a.lda('#', 0x20); a.jsr('abs', 'lreq'); a.jsr('abs', 'shut')
    a.lda('zp', pos); a.sta('zp', sec); a.jmp('abs', 'fill21')
    a.label('ls8'); a.dec('zp', blk); a.beq('ls9'); a.jmp('abs', 'ls1')     # diesen Sektor noch einmal
    a.label('ls9'); a.lda('zp', grp); a.beq('lsa')
    a.lda('#', 1); a.sta('zp', bits)           # beim Vergleichen: auch nach allen Versuchen anders
    a.label('lsa'); a.lda('#', 0x20); a.jsr('abs', 'lreq'); a.lda('zp', bits); a.beq('lsb')
    a.jsr('abs', 'shut'); a.clc(); a.rts()
    a.label('lsb'); a.jmp('abs', 'lbad')

    a.label('lsum')                            # Summen der Seite ab src nach S
    sums(a, 'lsu', lambda: a.lda('indy', src), S); a.rts()

    a.label('ldead')                           # die Floppy antwortet nicht: Leitungen frei, bis auch sie aufgegeben hat
    release(); a.cli(); a.ldx('abs', build.LSP); a.txs(); a.ldx('#', 120); a.jsr('abs', 'ldelay'); a.jmp('abs', 'lbad')
    a.label('ldelay')                          # X mal 1/60 s
    a.lda('zp', 0xA2); a.label('ly'); a.cmp('zp', 0xA2); a.beq('ly'); a.dex(); a.bne('ldelay'); a.rts()

    # Auftrag senden: Bit 1-5 Sektor, Bit 6 Ende, Bit 7 nur vergleichen. Bit 0 wiederholt das zuletzt empfangene Bit: Die Floppy
    # wartet vielleicht noch auf das Loslassen der Quittung (Interrupt), und auf dieser Leitung darf der C64 dann nicht ziehen.
    a.label('lreq'); a.aslm('zp', acc); a.rol()
    a.label('ltx')                             # Byte in A senden, Bit 0 zuerst
    a.sta('zp', acc); a.ldx('#', 0); a.stx('zp', cnt); a.ldy('#', 8)
    a.label('l0'); a.lsrm('zp', acc); a.bcs('l1')
    a.lda('#', CLK); a.sta('abs', 0xDD00); wait('lta', 'bpl'); release(); stall('q4'); wait('ltb', 'bmi'); a.jmp('abs', 'l2')
    a.label('l1'); a.lda('#', DAT); a.sta('abs', 0xDD00); wait('ltc', 'bvc'); release(); stall('q5'); wait('ltd', 'bvs')
    a.label('l2'); a.dey(); a.bne('l0'); a.rts()

    # Ergebnis des Lesejobs: darf dauern, die Floppy sucht den Sektor eine Weile
    a.label('lstat'); a.ldy('#', 4); a.ldx('#', 0); a.stx('zp', cnt)
    a.label('lw'); a.lda('abs', 0xDD00); a.and_('#', 0xC0); a.cmp('#', 0xC0); a.bne('lrx')
    a.inx(); a.bne('lw'); a.dec('zp', cnt); a.bne('lw'); a.dey(); a.bne('lw'); a.jmp('abs', 'ldead')
    a.label('lrx')                             # Byte empfangen, auch in acc
    a.ldx('#', 0); a.stx('zp', cnt); a.ldy('#', 8)
    a.label('m0'); a.bit('abs', 0xDD00); a.bpl('m1'); a.bvc('m2')
    a.inx(); a.bne('m0'); a.dec('zp', cnt); a.bne('m0'); a.jmp('abs', 'ldead')
    a.label('m2'); a.lda('#', DAT); a.sta('abs', 0xDD00); wait('mb', 'bvs'); a.clc(); a.bcc('m3')
    a.label('m1'); a.lda('#', CLK); a.sta('abs', 0xDD00); wait('mc', 'bmi'); a.sec()
    a.label('m3'); release(); a.rorm('zp', acc)
    for _ in range(SLOW64):
        a.nop()
    a.dey(); a.bne('m0')                       # mindestens 13 Takte bis zum naechsten Blick auf die Leitungen
    a.lda('zp', acc); a.rts()

    a.label('lstep'); a.data([STEP[z.sectors] for z in build.ZONES] + [STEPV[z.sectors] for z in build.ZONES])
    a.label('lme'); a.data(b'\x05M-E' + CODE.to_bytes(2, 'little'))
    a.label('lcode'); a.data(code + bytes(-len(code) % 32))
    a.labels.update(lcode_lo=a.labels['lcode'] & 255, lcode_hi=a.labels['lcode'] >> 8, lme_lo=a.labels['lme'] & 255, lme_hi=a.labels['lme'] >> 8)
    return len(code)
