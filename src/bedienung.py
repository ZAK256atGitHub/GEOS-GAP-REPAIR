"""Bedienung: Menue, Spurwahl und der Lauf ueber eine oder mehrere Spuren mit Spurkarte, F1, F3 und F5 unterscheiden sich nur in der Aufgabenliste RESULT.

Die eigentliche Arbeit machen die Unterprogramme in build.py: calib (Sender bauen und Abgleich), rdtrk
(lesen und vergleichen), encode (GCR) und dowrite (schreiben und pruefen). Aufbau des Bildschirms im Lauf:
Rahmen aus t_frame2. Zeile 1-7 Spurkarte mit den Zonen, 8-13 Abgleich und Zone, 14 Spur, 15-19 die fuenf Schritte, 21 Hilfe und Restzeit, 22-24 Fehler und Frage."""
# Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
from build import (CURS, DIRTY, E_CAL, E_DATA, E_DISK, E_SOURCE, E_STOP, E_TIMEOUT, E_GEOS, F1, F3, F5, F7, CALZ, GOODT, GUTE,
                   LAGE, MODCOPY, MODPAGES, MODULE, OK, PACKS, RAW, RDERR, RESULT, RETURN, SHIFTS, SPUR, STAGE, STATUS, STOPREQ,
                   S_BATCH, S_END, S_HALT, S_MENU, S_RANGE, TRACK, TRY, VERS, SEL, SPACE, RIGHT, LEFT, ZONES, DUR, T0, LFAIL, WHY)

W_CLOCK = 2                                    # abgleich.W_CLOCK; 1 = keine Antwort, 3 = zu wenige gute Lagen

R_OPEN, R_GOOD, R_SKIP, R_BAD = range(4)       # Ergebnis je Spur
R_OFF = 5                                      # nicht gewaehlt (4 = laeuft, nur in der Karte)
ROW_KI = 20                                    # Menue: zwei Zeilen Hinweis auf die KI, siehe kiblink
ROW_W = 9                                      # Spurwahl: erste Zeile mit Werten (Auswahl), +6 Leertaste, +7 RETURN
CH = [0x2E, 0x2B, 0x2D, 0x58, 0x2A, 0x20]      # Karte: offen, gut, unlesbar, Fehler, laeuft, nicht gewaehlt
CH_W = [0xD8, 0, 0, 0, 0xD8, 0xAD]             # ebenso bei der Spurwahl: X oder -, invers
ROW_CAL, ROW_MAP, ROW_SPUR, ROW_STEP, ROW_HELP, ROW_ERR = 8, 5, 14, 15, 21, 22
FIRST = 25 * 60                                # erste Schaetzung je Spur in 1/60 s
LOST = 540                                     # so viele 1/60 s steht die Uhr je Spur (Interrupt aus), in VICE gemessen


def add(a, say):
    ptr, tp, cnt, tmp, pos = 0xFB, 0xFD, 0x03, 0x0D, 0x0F

    def lda0(name, v):
        a.lda('#', v); a.sta('abs', name)

    def at(row, col=0):
        a.ldx('#', row); a.ldy('#', col); a.jsr('abs', 'at')

    def num(name):
        a.ldx('abs', name); a.jsr('abs', 'num')

    a.label('at'); a.clc(); a.jmp('abs', 0xFFF0)
    a.label('out'); a.jmp('abs', 0xFFD2)
    a.label('num'); a.lda('#', 0); a.jmp('abs', 0xBDCD)           # Zahl in X
    a.label('blanks'); a.lda('#', 32); a.label('bk'); a.jsr('abs', 'out'); a.dey(); a.bne('bk'); a.rts()

    # Punkt je Sektor, dabei auch STOP abfragen
    a.label('dot'); a.lda('zp', 0xD3); a.cmp('#', 36); a.bcs('poll'); a.lda('#', 0x2E); a.jsr('abs', 'out')
    a.label('poll'); a.jsr('abs', 0xFFE4); a.cmp('#', 3); a.bne('po9')
    a.lda('abs', STOPREQ); a.bne('po9'); a.inc('abs', STOPREQ)
    a.sec(); a.jsr('abs', 0xFFF0); a.txa(); a.pha(); a.tya(); a.pha()
    at(ROW_HELP); say('t_stopping')
    a.pla(); a.tay(); a.pla(); a.tax(); a.jsr('abs', 'at'); a.label('po9'); a.rts()

    # --- ok in Spalte 37 der laufenden Zeile
    a.label('done'); a.sec(); a.jsr('abs', 0xFFF0); a.ldy('#', 37); a.jsr('abs', 'at'); say('t_done'); a.rts()

    # --- Zeilen loeschen, der Rahmen bleibt stehen: clrcal Abgleich und Lagen, clrstep Schritte und Fehler, clrw nur ab Schreiben
    def wipe(rows, col, n):
        loop = f'wi{a.pc}'
        a.ldx('#', n); a.label(loop)
        for r in rows:
            a.sta('absx', 0x0400 + r * 40 + col - 1)
        a.dex(); a.bne(loop)

    a.label('clrcal'); a.lda('#', 32)
    wipe([ROW_CAL + 1], 14, 22); wipe([ROW_CAL + 1], 37, 2); wipe([ROW_CAL + 3, ROW_CAL + 4, ROW_CAL + 5], 1, 38); a.rts()
    a.label('clrstep'); a.lda('#', 32)
    wipe([ROW_STEP, ROW_STEP + 1], 14, 22); wipe([ROW_STEP, ROW_STEP + 1], 37, 2)
    a.label('clrw'); a.lda('#', 32)
    wipe([ROW_STEP + 2, ROW_STEP + 3, ROW_STEP + 4], 14, 22); wipe([ROW_STEP + 2, ROW_STEP + 3, ROW_STEP + 4], 37, 2); wipe([ROW_ERR], 0, 120); a.rts()
    # Volle Zeilen gelten dem KERNAL als verbunden, das hier trennt sie wieder
    a.label('unlink'); a.ldx('#', 24); a.label('ul'); a.lda('absx', 0xD9); a.ora('#', 0x80); a.sta('absx', 0xD9); a.dex(); a.bpl('ul'); a.rts()

    # --- Schritt A (0-4) beginnt: Spur und Versuch zeigen, dann zur Zeile des Schritts
    a.label('step')
    a.sta('abs', 'stepno'); a.jsr('abs', 'spurline')
    a.clc(); a.lda('abs', 'stepno'); a.adc('#', ROW_STEP); a.tax(); a.ldy('#', 14); a.jsr('abs', 'at')
    a.jmp('abs', 'poll')
    a.label('stepno'); a.data([0])
    a.label('spurline')
    at(ROW_SPUR, 1); say('t_spur'); num(SPUR); say('t_gap'); at(ROW_SPUR, 14)
    a.lda('abs', TRY); a.cmp('#', 2); a.bcc('st2'); say('t_try'); num(TRY); say('t_of1'); num(VERS); a.rts()
    a.label('st2'); say('t_line15'); a.rts()

    # --- Kopf im Batch-Lauf: Abgleich der Zone, Lagen, Sektoren und Takte
    a.label('thead')
    a.jsr('abs', 'calhead')
    a.lda('abs', GUTE); a.cmp('#', 3); a.bcs('th2'); say('t_weak2'); a.jmp('abs', 'th3')
    a.label('th2'); say('t_good2')
    a.label('th3'); a.lda('abs', LAGE); a.cmp('#', SHIFTS); a.beq('th4'); a.lda('#', 32); a.jsr('abs', 'out')
    a.label('th4'); a.jsr('abs', 'lagnum'); a.jsr('abs', 'done'); a.jsr('abs', 'cells2')
    # [ ] um die gewaehlte Lage, sie liegt nie ganz aussen (mindestens zwei gute Lagen, die innere zaehlt)
    a.lda('abs', LAGE); a.asl(); a.asl(); a.adc('#', 4); a.tay(); a.ldx('#', ROW_CAL + 3); a.jsr('abs', 'at')
    a.lda('#', 0x05); a.jsr('abs', 'out'); a.lda('#', 0x5B); a.jsr('abs', 'out'); a.jsr('abs', 'lagnum')
    a.lda('#', 0x5D); a.jsr('abs', 'out'); a.lda('#', 0x9A); a.jsr('abs', 'out')
    at(ROW_CAL + 5, 1); num('zsect'); say('t_sectors')
    a.ldy('abs', 'zidx'); a.lda('absy', 'zslot'); a.tax(); a.jsr('abs', 'num'); say('t_cycles')
    a.lda('abs', LFAIL); a.cmp('#', 2); a.bcs('th1'); say('t_fast'); a.rts(); a.label('th1'); say('t_dos'); a.rts()
    a.label('zslot'); a.data(z.slot for z in ZONES)

    # gewaehlte Lage zweistellig: -1, " 0", +1
    a.label('lagnum'); a.ldx('abs', LAGE); a.lda('absx', 'lsign'); a.jsr('abs', 'out'); a.ldx('abs', LAGE); a.lda('absx', 'ldig'); a.jmp('abs', 'out')
    a.label('lsign'); a.data(b'-' * SHIFTS + b' ' + b'+' * SHIFTS)
    a.label('ldig'); a.data(48 + abs(i - SHIFTS) for i in range(2 * SHIFTS + 1))

    # Nummer der Zone, danach steht der Cursor beim Ergebnis des Abgleichs
    a.label('calhead')
    at(ROW_CAL, 1); say('t_zone'); a.ldx('abs', 'zidx'); a.inx(); a.jsr('abs', 'num'); a.lda('#', 0x9A); a.jsr('abs', 'out')
    a.ldx('#', ROW_CAL + 1); a.ldy('#', 14); a.jmp('abs', 'at')

    # Batch-Lauf: Zeile der Lagen und darunter gut oder x
    a.label('cells2'); at(ROW_CAL + 3, 1); say('t_lage2'); at(ROW_CAL + 4, 1); a.ldy('#', 2); a.jmp('abs', 'cells')

    # Y Leerzeichen, dann je Lage gut oder x
    a.label('cells')
    a.jsr('abs', 'blanks'); a.lda('#', 0); a.sta('zp', cnt)
    a.label('la1'); a.ldx('zp', cnt); a.lda('absx', GOODT); a.beq('la2'); say('t_gut'); a.jmp('abs', 'la3')
    a.label('la2'); say('t_x')
    a.label('la3'); a.inc('zp', cnt); a.lda('zp', cnt); a.cmp('#', 2 * SHIFTS + 1); a.bne('la1'); a.rts()

    # --- Ergebnis des Abgleichs je Zone merken: 9 Lagen, gewaehlte Lage, A = Zahl der guten (0 = gescheitert, $FF = nicht gemessen)
    a.label('calsave')
    a.pha(); a.ldy('abs', 'zidx'); a.ldx('absy', 'zres'); a.ldy('#', 0)
    a.label('cv1'); a.lda('absy', GOODT); a.sta('absx', 'calres'); a.inx(); a.iny(); a.cpy('#', 2 * SHIFTS + 1); a.bne('cv1')
    a.ldy('abs', 'zidx'); a.ldx('absy', 'zres'); a.lda('abs', LAGE); a.sta('absx', 'reslage'); a.pla(); a.sta('absx', 'resgute'); a.rts()
    a.label('zres'); a.data([0, 11, 22, 33])
    a.label('calres'); a.data([255] * 9); a.label('reslage'); a.data([255]); a.label('resgute'); a.data([255] * 34)

    # --- nach dem Lauf: Abgleich aller Zonen als Tabelle
    a.label('caltab')
    at(ROW_CAL); say('t_tab'); a.jsr('abs', 'unlink'); lda0('tzone', 0)
    a.label('tz1'); a.ldy('abs', 'tzone'); a.ldx('absy', 'zres'); a.stx('abs', 'tpos')
    a.lda('absx', 'resgute'); a.cmp('#', 0xFF); a.bne('tz2'); a.jmp('abs', 'tz9'); a.label('tz2')
    a.clc(); a.tya(); a.adc('#', ROW_CAL + 2); a.tax(); a.ldy('#', 6); a.jsr('abs', 'at'); lda0('tlage', 0)
    a.label('tl1'); a.clc(); a.lda('abs', 'tpos'); a.adc('abs', 'tlage'); a.tay(); a.lda('absy', 'calres'); a.sta('abs', 'tgood')
    a.ldx('abs', 'tpos'); a.lda('absx', 'reslage'); a.cmp('abs', 'tlage'); a.beq('tl2')
    a.lda('#', 32); a.jsr('abs', 'out'); a.lda('#', 0x9A); a.ldx('abs', 'tgood'); a.beq('tl3'); a.lda('#', 0x99); a.bne('tl3')
    a.label('tl2'); a.lda('#', 0x05); a.jsr('abs', 'out'); a.lda('#', 0x5B)
    a.label('tl3'); a.jsr('abs', 'out'); a.lda('#', 0x58); a.ldx('abs', 'tgood'); a.beq('tl4'); a.lda('#', 0xBA)
    a.label('tl4'); a.jsr('abs', 'out')
    a.ldx('abs', 'tpos'); a.lda('absx', 'reslage'); a.cmp('abs', 'tlage'); a.beq('tl5'); a.lda('#', 32); a.bne('tl6')
    a.label('tl5'); a.lda('#', 0x5D)
    a.label('tl6'); a.jsr('abs', 'out'); a.inc('abs', 'tlage'); a.lda('abs', 'tlage'); a.cmp('#', 2 * SHIFTS + 1); a.bne('tl1')
    a.ldx('abs', 'tpos'); a.lda('absx', 'resgute'); a.beq('tv0'); a.cmp('#', 3); a.bcs('tv3'); say('t_vknapp'); a.jmp('abs', 'tz9')
    a.label('tv3'); say('t_vgut'); a.jmp('abs', 'tz9')
    a.label('tv0'); say('t_vfehler')
    a.label('tz9'); a.inc('abs', 'tzone'); a.lda('abs', 'tzone'); a.cmp('#', 4); a.beq('tz0'); a.jmp('abs', 'tz1')
    a.label('tz0'); a.rts()
    for name in ('tzone', 'tpos', 'tlage', 'tgood'):
        a.label(name); a.data([0])

    a.label('getmod'); a.lda('#', MODPAGES); a.sta('zp', cnt); a.lda('#', MODULE >> 8); a.ldx('#', MODCOPY >> 8); a.jmp('abs', 'pages')

    # --- Sender bauen und abgleichen; A = 0 oder Fehler
    a.label('calib')
    lda0(CALZ, 0xFF)
    a.jsr('abs', 'getmod')
    a.jsr('abs', 'gen')
    a.lda('#', 2); a.sta('abs', 'nenc'); a.lda('#', 'testraw'); a.jsr('abs', 'encode')
    a.jsr('abs', MODULE); a.bne('ca9')
    a.ldx('abs', 'zidx'); a.stx('abs', CALZ); a.lda('#', 0)
    a.label('ca9'); a.rts()

    # --- Spur lesen, so oft wie eingestellt; Carry = Fehler, RDERR = 1: schon das Laufwerk antwortet nicht
    a.label('doread')
    lda0(TRY, 1)
    a.label('dr1'); a.lda('#', 0); a.jsr('abs', 'step')
    a.lda('#', 0); a.sta('zp', 0x0E); a.jsr('abs', 'rdtrk'); a.bcs('dr2')
    a.jsr('abs', 'done'); a.clc(); a.rts()
    a.label('dr2'); a.lda('#', 13); a.jsr('abs', 'out')
    a.lda('abs', RDERR); a.bne('dr3'); a.lda('abs', TRY); a.cmp('abs', VERS); a.bcs('dr3'); a.inc('abs', TRY)
    a.jsr('abs', 'clrstep'); a.jmp('abs', 'dr1')
    a.label('dr3'); a.sec(); a.rts()

    a.label('doenc')
    lda0(TRY, 1); a.lda('#', 1); a.jsr('abs', 'step'); say('t_gcr')
    a.lda('abs', 'zsect'); a.sta('abs', 'nenc'); a.lda('#', RAW >> 8); a.jsr('abs', 'encode')
    a.jmp('abs', 'done')

    # --- schreiben und pruefen, bis es klappt oder die Versuche verbraucht sind; A = Ergebnis
    a.label('wloop')
    lda0(TRY, 1)
    a.label('wl1'); a.jsr('abs', 'dowrite'); a.cmp('#', OK); a.beq('wl9')
    a.pha(); a.cmp('#', E_DISK); a.beq('wl2'); a.sta('abs', DIRTY)
    a.label('wl2'); a.jsr('abs', 'errmsg'); a.jsr('abs', 'pause')
    a.pla(); a.cmp('#', E_DISK); a.beq('wl9')
    a.ldx('abs', TRY); a.cpx('abs', VERS); a.bcs('wl9')
    a.inc('abs', TRY); a.jsr('abs', 'clrw'); a.jmp('abs', 'wl1')
    a.label('wl9'); a.rts()

    # --- Meldung zum Fehler in A
    a.label('errmsg')
    a.pha(); at(ROW_ERR); a.pla()
    msgs = ((E_TIMEOUT, 't_etimeout'), (E_DISK, 't_edisk'), (E_GEOS, 't_egeos'), (E_SOURCE, 't_esource'), (E_CAL, 't_ecal'), (E_DATA, 't_edata'))
    for code, name in msgs[:-1]:
        a.cmp('#', code); a.bne(f'er_{code}'); say(name); a.rts(); a.label(f'er_{code}')
    say('t_edata'); a.rts()

    # ================================================================ Menue
    a.label('main')
    a.lda('abs', 'moved'); a.bne('mv'); a.inc('abs', 'moved')      # Abgleich und Texte sichern, RAW wird ueberschrieben
    a.lda('#', 32); a.sta('zp', cnt); a.lda('#', MODCOPY >> 8); a.ldx('#', MODULE >> 8); a.jsr('abs', 'pages')
    a.lda('#', 16); a.sta('zp', cnt); a.lda('#', PACKS >> 8); a.ldx('#', 'packsrc'); a.jsr('abs', 'pages')
    a.label('mv')
    lda0(VERS, 3); lda0(CURS, 1)
    a.lda('#', 0); a.ldx('#', 34); a.label('mv1'); a.sta('absx', SEL); a.dex(); a.bpl('mv1')
    a.label('menu')
    a.lda('#', 0)
    for v in (STOPREQ, LFAIL):
        a.sta('abs', v)
    say('t_clr')
    a.label('me1'); say('t_menu'); num(VERS); say('t_menu2')
    a.lda('#', S_MENU); a.jsr('abs', 'key'); a.bcc('me2')
    a.jsr('abs', 'ki1'); say('t_stop'); a.lda('#', E_STOP); a.sta('zp', STATUS); a.rts()
    a.label('me2')
    a.cmp('#', F1); a.bne('me3'); a.lda('#', R_OFF); a.ldx('#', 34)
    a.label('me7'); a.sta('absx', RESULT); a.dex(); a.bpl('me7'); lda0(RESULT + TRACK - 1, R_OPEN); a.jmp('abs', 'batch')
    a.label('me3'); a.cmp('#', F3); a.bne('me4'); a.lda('#', R_OPEN); a.ldx('#', 34)
    a.label('me6'); a.sta('absx', RESULT); a.dex(); a.bpl('me6'); a.jmp('abs', 'batch')
    a.label('me4'); a.cmp('#', F5); a.beq('range')
    a.cmp('#', F7); a.bne('me1')
    a.ldx('abs', VERS); a.inx(); a.cpx('#', 10); a.bne('me5'); a.ldx('#', 1); a.label('me5'); a.stx('abs', VERS); a.jmp('abs', 'me1')

    # --- Spuren selbst waehlen: Karte wie im Lauf, Cursortasten wandern, die Leertaste schaltet um. Das Feld unter dem Cursor blinkt (blink)
    a.label('range'); say('t_clr'); say('t_frame'); say('t_wtitel'); say('t_karte'); say('t_wahl'); a.jsr('abs', 'unlink'); a.lda('#', 0); a.sta('zp', 0xC6)
    lda0('msel', len(CH)); lda0(DUR, FIRST & 255); lda0(DUR + 1, FIRST >> 8)
    a.label('ra1')
    a.ldx('#', 35)
    a.label('ra2'); a.ldy('#', R_OFF); a.lda('absx', SEL - 1); a.beq('ra3'); a.ldy('#', R_OPEN)
    a.label('ra3'); a.tya(); a.sta('absx', RESULT - 1); a.dex(); a.bne('ra2')             # die Auswahl wird gleich zur Aufgabenliste
    a.lda('abs', CURS); a.sta('abs', SPUR); a.jsr('abs', 'map')
    a.lda('#', 32); wipe([ROW_W, ROW_W + 3, ROW_W + 6, ROW_W + 7], 14, 25)
    at(ROW_W - 1, 1); say('t_spur'); num(SPUR); say('t_gap')
    a.ldx('abs', CURS); a.lda('absx', 'mzone'); a.sta('abs', 'wzone')
    at(ROW_W + 1, 14); num('wzone')
    at(ROW_W + 2, 14); a.ldy('abs', 'wzone'); a.lda('absy', 'wsect', -1); a.tax(); a.jsr('abs', 'num'); say('t_wsect')
    a.ldy('abs', 'wzone'); a.lda('absy', 'zslot', -1); a.tax(); a.jsr('abs', 'num'); say('t_wtakt')
    at(ROW_W + 6, 14); say('t_wspur'); num(SPUR); at(ROW_W, 14)
    a.ldx('abs', CURS); a.lda('absx', SEL - 1); a.bne('rw1')
    say('t_wnein'); a.jsr('abs', 'wtaste'); say('t_wan'); a.jmp('abs', 'rw2')
    a.label('rw1'); say('t_wja'); a.jsr('abs', 'wtaste'); say('t_waus')
    a.label('rw2'); at(ROW_W + 3, 14); a.lda('#', R_OPEN); a.jsr('abs', 'count'); a.jsr('abs', 'spuren')
    a.lda('abs', 'anzahl'); a.bne('rw3'); at(ROW_W + 7, 14); say('t_wleer'); a.jmp('abs', 'ra5')
    a.label('rw3'); say('t_ask2'); a.jsr('abs', 'minutes'); a.jsr('abs', 'num'); say('t_wmin')
    at(ROW_W + 7, 14); say('t_wweiter'); a.ldx('abs', 'anzahl'); a.jsr('abs', 'spuren')
    a.label('ra5'); a.lda('#', S_RANGE); a.jsr('abs', 'keynext'); a.bcc('ra6'); a.jmp('abs', 'menu')
    a.label('ra6'); a.ldx('abs', CURS); a.cmp('#', RETURN); a.beq('ra9')
    a.cmp('#', SPACE); a.bne('ra7'); a.lda('absx', SEL - 1); a.eor('#', 1); a.sta('absx', SEL - 1); a.jmp('abs', 'ra1')
    a.label('ra7'); a.cmp('#', LEFT); a.beq('ra8')
    a.inx(); a.cpx('#', 36); a.bne('rax'); a.ldx('#', 1); a.bne('rax')
    a.label('ra8'); a.dex(); a.bne('rax'); a.ldx('#', 35)
    a.label('rax'); a.stx('abs', CURS); a.jmp('abs', 'ra1')
    a.label('ra9'); a.lda('#', R_OPEN); a.jsr('abs', 'count'); a.beq('ra5')      # nichts gewaehlt: weiter warten
    a.jmp('abs', 'batch')
    # hinter "Spur 21" in der Zeile der Leertaste
    a.label('wtaste'); a.lda('abs', CURS); a.cmp('#', 10); a.ldy('#', 20); a.bcc('wt1'); a.iny(); a.label('wt1'); a.ldx('#', ROW_W + 6); a.jmp('abs', 'at')
    a.label('wzone'); a.data([0]); a.label('wsect'); a.data(z.sectors for z in ZONES)
    # aus der Warteschleife keynext: Feld unter dem Cursor umschalten, etwa zweimal pro Sekunde
    a.label('blink')
    a.ldx('abs', CURS); a.ldy('absx', 'mcol'); a.lda('zp', 0xA2); a.and_('#', 0x10); a.asl(); a.asl(); a.asl(); a.sta('abs', 'wzone')
    a.lda('absy', 0x0400 + ROW_MAP * 40); a.ora('#', 0x80); a.eor('abs', 'wzone'); a.sta('absy', 0x0400 + ROW_MAP * 40); a.rts()

    # ebenso im Menue: Hinweis auf die KI blinkt, etwa einmal pro Sekunde. Nur die Farbe wechselt; ki1 = sichtbar
    a.label('kiblink'); a.lda('zp', 0xA2); a.and_('#', 0x20); a.bne('ki1')
    a.lda('abs', 0xD021); a.jmp('abs', 'ki2')
    a.label('ki1'); a.lda('#', 7)
    a.label('ki2'); a.ldx('#', 39)
    a.label('ki3'); a.sta('absx', 0xD800 + ROW_KI * 40); a.sta('absx', 0xD828 + ROW_KI * 40); a.dex(); a.bpl('ki3'); a.rts()

    # Meldung zum Grund WHY; Carry = zu wenige gute Lagen. 0 = Laufwerk 8 fehlt ganz
    a.label('whymsg')
    a.lda('abs', WHY); a.cmp('#', W_CLOCK); a.beq('wy1'); a.bcs('wy2'); say('t_enoans'); a.clc(); a.rts()
    a.label('wy1'); say('t_eclk'); a.clc(); a.rts()
    a.label('wy2'); say('t_ecal'); a.sec(); a.rts()

    # ================================================================ Batch-Lauf auf einer Diskette
    a.label('batch')
    lda0('msel', 0); lda0(DIRTY, 0); lda0(CALZ, 0xFF); lda0(DUR, FIRST & 255); lda0(DUR + 1, FIRST >> 8); lda0(TRY, 1)
    a.lda('#', 0xFF); a.ldx('#', 43); a.label('ba3'); a.sta('absx', 'calres'); a.dex(); a.bpl('ba3')      # noch keine Zone gemessen
    a.lda('#', R_OPEN); a.jsr('abs', 'count'); a.stx('abs', 'chosen')
    # Laufwerkstest, noch ohne Diskette
    a.label('dt1'); say('t_clr'); say('t_head'); say('t_test'); a.jsr('abs', 'getmod'); a.jsr('abs', MODULE + 6); a.beq('dt2')
    at(4); a.jsr('abs', MODULE + 3); at(6); a.jsr('abs', 'whymsg'); say('t_dhalt')
    a.lda('#', S_HALT); a.jsr('abs', 'key'); a.bcc('dt1'); a.jmp('abs', 'menu')
    a.label('dt2'); a.jsr('abs', 'done'); say('t_ask'); a.ldx('abs', 'chosen'); a.jsr('abs', 'spuren'); say('t_ask2')
    a.jsr('abs', 'minutes'); a.jsr('abs', 'num'); say('t_ask3')
    a.lda('#', S_BATCH); a.jsr('abs', 'key'); a.bcc('ba2'); a.jmp('abs', 'menu')
    a.label('ba2')
    say('t_clr'); say('t_frame'); a.ldx('abs', 'chosen'); a.jsr('abs', 'spuren'); say('t_karte'); say('t_frame2'); a.jsr('abs', 'unlink')

    a.label('bl')
    a.lda('abs', STOPREQ); a.bne('bl0'); a.jsr('abs', 'pick'); a.bcc('bl1')
    a.label('bl0'); a.jmp('abs', 'bend')
    a.label('bl1')
    a.lda('zp', 0xA2); a.sta('abs', T0); a.lda('zp', 0xA1); a.sta('abs', T0 + 1)
    lda0(TRY, 1); a.lda('#', 0); a.sta('abs', DIRTY)
    a.jsr('abs', 'map'); at(ROW_HELP); say('t_help'); a.jsr('abs', 'minutes'); a.jsr('abs', 'num'); say('t_minutes')
    a.jsr('abs', 'clrstep'); a.jsr('abs', 'spurline'); a.jsr('abs', 'setzone')
    a.lda('abs', CALZ); a.cmp('abs', 'zidx'); a.bne('blm'); a.jmp('abs', 'bl3'); a.label('blm')
    a.jsr('abs', 'clrcal'); a.jsr('abs', 'calhead'); say('t_calrun'); a.jsr('abs', 'calib'); a.bne('bl6')
    a.label('calok'); a.lda('abs', GUTE); a.jsr('abs', 'calsave'); a.jmp('abs', 'bl3')
    a.label('bl6')
    a.pha(); a.cmp('#', E_CAL); a.beq('bl2')
    a.pla(); a.jsr('abs', 'errmsg'); a.lda('#', E_SOURCE)
    a.label('blh'); a.jsr('abs', 'halt'); a.bcs('bl0'); a.jmp('abs', 'bl')
    a.label('bl2'); a.pla(); a.jsr('abs', 'clrcal'); a.jsr('abs', 'calhead')
    at(ROW_CAL + 5, 1); a.jsr('abs', MODULE + 3); at(ROW_ERR)          # gemessener Takt des Laufwerks
    a.jsr('abs', 'whymsg'); a.bcc('bl9')
    a.lda('#', 0); a.jsr('abs', 'calsave')                    # nur hier sind die Lagen gemessen
    a.ldx('#', ROW_CAL + 1); a.ldy('#', 14); a.jsr('abs', 'at'); say('t_calbad'); a.jsr('abs', 'cells2')
    a.label('bl9')
    a.lda('#', E_CAL); a.bne('blh')
    a.label('bl3'); a.jsr('abs', 'thead')
    a.jsr('abs', 'doread'); a.bcc('bl5')
    a.lda('abs', RDERR); a.beq('bl4')                       # nur unlesbar: ueberspringen
    a.lda('#', E_SOURCE); a.jsr('abs', 'errmsg'); a.lda('#', E_SOURCE); a.bne('blh')
    a.label('bl4'); a.lda('#', R_SKIP); a.bne('bnext')
    a.label('bl5'); a.jsr('abs', 'doenc')
    a.label('bw'); a.jsr('abs', 'wloop'); a.cmp('#', OK); a.bne('bw1')
    a.lda('#', R_GOOD)
    a.label('bnext'); a.ldx('abs', SPUR); a.sta('absx', RESULT - 1)
    a.sec(); a.lda('zp', 0xA2); a.sbc('abs', T0); a.sta('abs', DUR); a.lda('zp', 0xA1); a.sbc('abs', T0 + 1); a.sta('abs', DUR + 1)
    a.clc(); a.lda('abs', DUR); a.adc('#', LOST & 255); a.sta('abs', DUR); a.lda('abs', DUR + 1); a.adc('#', LOST >> 8); a.sta('abs', DUR + 1)
    a.jmp('abs', 'bl')
    a.label('bw1')
    a.pha(); a.lda('abs', DIRTY); a.beq('bw2')
    a.ldx('abs', SPUR); a.lda('#', R_BAD); a.sta('absx', RESULT - 1); a.jsr('abs', 'map')
    a.label('bw2'); a.pla(); a.jsr('abs', 'halt'); a.bcs('bend')
    a.ldx('abs', SPUR); a.lda('#', R_OPEN); a.sta('absx', RESULT - 1); a.jsr('abs', 'map'); a.jsr('abs', 'clrw'); a.jmp('abs', 'bw')

    # --- anhalten: A = Fehler fuer STATUS; Carry = STOP
    a.label('halt')
    a.sta('zp', STATUS); at(ROW_ERR + 2); say('t_halt'); a.lda('#', S_HALT); a.jmp('abs', 'key')

    # --- Ende: Karte bleibt stehen, darunter die Zahlen
    a.label('bend')
    a.lda('#', 0); a.sta('abs', SPUR); a.jsr('abs', 'map')
    a.jsr('abs', 'caltab')
    at(ROW_SPUR); say('t_close'); a.jsr('abs', 'unlink'); a.lda('#', 32); wipe([ROW_STEP, ROW_STEP + 5], 0, 200); at(ROW_STEP)
    a.lda('#', R_OPEN); a.jsr('abs', 'count'); a.bne('be1'); say('t_finished'); a.jmp('abs', 'be2')
    a.label('be1'); say('t_halted')
    a.label('be2'); a.lda('#', R_GOOD); a.jsr('abs', 'count'); a.jsr('abs', 'spuren'); say('t_cgood')
    a.lda('#', OK); a.sta('abs', 'final')
    a.lda('#', R_OPEN); a.jsr('abs', 'count'); a.beq('be3'); a.jsr('abs', 'spuren'); say('t_copen'); lda0('final', E_STOP)
    a.label('be3'); a.lda('#', R_SKIP); a.jsr('abs', 'count'); a.beq('be4'); say('t_cskip')
    a.lda('#', R_SKIP); a.jsr('abs', 'list'); lda0('final', E_SOURCE)
    a.label('be4'); a.lda('#', R_BAD); a.jsr('abs', 'count'); a.beq('be5'); say('t_cbad')
    a.lda('#', R_BAD); a.jsr('abs', 'list'); say('t_cbad2'); lda0('final', E_DATA)
    a.label('be5'); a.lda('abs', 'final'); a.sta('zp', STATUS); a.jmp('abs', 'ende')
    a.label('ende'); say('t_tomenu')
    a.lda('#', S_END); a.jsr('abs', 'key'); a.jmp('abs', 'menu')
    a.label('final'); a.data([0]); a.label('chosen'); a.data([0])

    # --- X Spuren ausgeben: 1 Spur, sonst n Spuren
    a.label('spuren')
    a.stx('abs', 'anzahl'); a.jsr('abs', 'num'); say('t_spur1'); a.lda('abs', 'anzahl'); a.cmp('#', 1); a.beq('sp9'); say('t_en')
    a.label('sp9'); a.rts()
    a.label('anzahl'); a.data([0])

    # --- X und Z = Zahl der Spuren mit Ergebnis A
    a.label('count')
    a.sta('zp', tmp); a.lda('#', 0); a.sta('zp', pos); a.ldx('#', 35)
    a.label('co1'); a.lda('absx', RESULT - 1); a.cmp('zp', tmp); a.bne('co2'); a.inc('zp', pos)
    a.label('co2'); a.dex(); a.bne('co1')
    a.ldx('zp', pos); a.rts()
    a.label('list')
    a.sta('abs', 'lval'); a.lda('#', 1); a.sta('zp', pos)
    a.label('li1'); a.ldx('zp', pos); a.lda('absx', RESULT - 1); a.cmp('abs', 'lval'); a.bne('li2')
    a.lda('#', 32); a.jsr('abs', 'out'); a.ldx('zp', pos); a.jsr('abs', 'num')
    a.label('li2'); a.inc('zp', pos); a.lda('#', 35); a.cmp('zp', pos); a.bcs('li1')
    a.lda('#', 13); a.jmp('abs', 'out')
    a.label('lval'); a.data([0])                    # nicht im Zeropage-Bereich: die Zahlenausgabe des BASIC benutzt $0D

    # --- naechste offene Spur der Reihe nach; Carry = keine mehr
    a.label('pick')
    a.ldx('#', 1)
    a.label('pi1'); a.lda('absx', RESULT - 1); a.beq('pi3'); a.inx(); a.cpx('#', 36); a.bne('pi1')
    a.sec(); a.rts()
    a.label('pi3'); a.stx('abs', SPUR); a.clc(); a.rts()

    # --- Karte direkt in den Bildschirm: je Spur ein Zeichen, die Spalte steht in mcol (Trennstriche zwischen den Zonen)
    # Gelb: Nummer der laufenden Spur (zwei Zeilen darueber) und darueber die Beschriftung ihrer Zone; SPUR = 0: nichts
    a.label('map')
    a.ldx('abs', SPUR); a.lda('absx', 'mzone'); a.sta('abs', 'mcur')
    a.ldx('#', 35)
    a.label('ma1'); a.lda('absx', RESULT - 1); a.tay(); a.bne('ma3'); a.cpx('abs', SPUR); a.bne('ma3'); a.ldy('#', 4)
    a.label('ma3'); a.tya(); a.clc(); a.adc('abs', 'msel'); a.tay(); a.lda('absy', 'mch'); a.sta('zp', tmp); a.lda('absy', 'mco'); a.pha(); a.lda('absx', 'mcol'); a.tay(); a.pla()
    a.sta('absy', 0xD800 + ROW_MAP * 40); a.lda('zp', tmp); a.sta('absy', 0x0400 + ROW_MAP * 40)
    a.lda('#', 14); a.cpx('abs', SPUR); a.bne('ma4'); a.lda('#', 7)
    a.label('ma4'); a.sta('absy', 0xD800 + (ROW_MAP - 2) * 40); a.sta('absy', 0xD800 + (ROW_MAP - 1) * 40)
    a.lda('absx', 'mzone'); a.cmp('abs', 'mcur'); a.beq('ma5'); a.lda('#', 14); a.bne('ma6'); a.label('ma5'); a.lda('#', 7)
    a.label('ma6'); a.sta('absy', 0xD800 + (ROW_MAP - 3) * 40)
    a.dex(); a.beq('ma7'); a.jmp('abs', 'ma1'); a.label('ma7'); a.rts()
    a.label('mcur'); a.data([0])
    a.label('msel'); a.data([0])                    # 0 = Lauf, 6 = Spurwahl (zweite Haelfte von mch und mco)
    a.label('mzone'); a.data([255] + [sum(t >= z.first for z in ZONES) for t in range(1, 36)])
    a.label('mcol'); a.data([0] + [t + sum(t >= z.first for z in ZONES[1:]) for t in range(1, 36)])
    a.label('mch'); a.data(CH + CH_W)
    a.label('mco'); a.data([14, 5, 7, 10, 1, 14] + [7] * 6)

    # --- X = Minuten bis zum Ende: offene Spuren * Dauer der letzten Spur
    a.label('minutes')
    a.lda('#', R_OPEN); a.jsr('abs', 'count'); a.stx('zp', cnt)
    a.lda('#', 1800 & 255); a.sta('zp', ptr); a.lda('#', 1800 >> 8); a.sta('zp', ptr + 1); a.lda('#', 0); a.sta('zp', tp)
    a.label('mi1'); a.lda('zp', cnt); a.beq('mi2'); a.clc()
    a.lda('zp', ptr); a.adc('abs', DUR); a.sta('zp', ptr); a.lda('zp', ptr + 1); a.adc('abs', DUR + 1); a.sta('zp', ptr + 1)
    a.bcc('mi3'); a.inc('zp', tp); a.label('mi3'); a.dec('zp', cnt); a.jmp('abs', 'mi1')
    a.label('mi2'); a.ldx('#', 0xFF)
    a.label('mi4'); a.inx(); a.sec(); a.lda('zp', ptr); a.sbc('#', 3600 & 255); a.sta('zp', ptr)
    a.lda('zp', ptr + 1); a.sbc('#', 3600 >> 8); a.sta('zp', ptr + 1); a.lda('zp', tp); a.sbc('#', 0); a.sta('zp', tp); a.bcs('mi4')
    a.cpx('#', 0); a.bne('mi5'); a.inx(); a.label('mi5'); a.rts()
