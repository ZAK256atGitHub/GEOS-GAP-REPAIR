"""Alle Bildschirmtexte von GEOS GAP REPAIR und die Versionsnummer. Zweiter Zeichensatz, Farben wie {gelb},
hoechstens 40 Zeichen je Zeile (wird beim Bauen geprueft). Nach einer Aenderung build.py ausfuehren."""
# Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI

VERSION = 'V0.96'

TEXTE = dict(
    t_clr='{clr}',
    # --- Menue: hinter t_menu steht die Zahl der Versuche
    t_menu='{home}{weiss}GEOS GAP REPAIR ' + VERSION + ' by ZAK256{normal}\n'
           '{rot}Nur mit einer Kopie arbeiten!{normal}\n\n'
           '- liest nur die Sektordaten\n'
           '- schreibt jede Spur in einem Durchgang\n'
           '  und fügt die GEOS-Lückendaten hinzu\n\n'
           '{weiss}Was möchtest du reparieren?{normal}\n\n'
           ' {gelb}F1{normal}  GEOS-Systemdiskette (nur Spur 21)\n\n'
           ' {gelb}F3{normal}  alle 35 Spuren\n\n'
           ' {gelb}F5{normal}  Spuren selbst auswählen\n\n'
           ' {gelb}F7{normal}  Versuche bei Fehlern: ',
    t_menu2='\n\n STOP = Ende\n\n\n'
            '{gelb}       Das Programm wurde mit KI-\n'          # Zeile 20 und 21 (ROW_KI), blinkt: kiblink
            '   Hilfe (Claude Opus 5.6) erstellt!{normal}',
    # --- Spuren selbst waehlen: t_frame, t_wtitel, t_karte, t_wahl; die Werte schreibt bedienung.py ab Spalte 14
    t_wtitel='Spuren wählen',
    t_wahl='│ - nicht gewählt    {gelb}X{normal} wird bearbeitet│\n'     # liegt im Programm selbst, siehe IM_PROGRAMM
           '├────────────┬─────────────────────────┤\n'      # Spur unter dem Cursor: t_spur
           '│ Auswahl    │                         │\n'
           '│ Zone       │                         │\n'
           '│ Sektoren   │                         │\n'
           '│ Gewählt   │                         │\n'
           '├{weiss}Tasten{normal}──────┼─────────────────────────┤\n'
           '│ {gelb}Cursor{normal}     │<-zu einer anderen Spur->│\n'
           '│ {gelb}Leertaste{normal}  │                         │\n'
           '│ {gelb}RETURN{normal}     │                         │\n'
           '│ {gelb}STOP{normal}       │zurück zum Menü        │\n'
           '└────────────┴─────────────────────────┘\n',
    t_wnein='nicht gewählt',
    t_wja='{weiss}wird bearbeitet{normal}',
    t_wsect=', ',
    t_wtakt=' Takte/Byte',
    t_wmin=' min',
    t_wspur='Spur ',
    t_wan=' auswählen',
    t_waus=' wieder abwählen',
    t_wleer='{gelb}erst eine Spur auswählen{normal}',
    t_wweiter='weiter mit ',
    t_head='{weiss}GEOS GAP REPAIR ' + VERSION + '{normal}\n',
    t_gut='{gruen} gut{normal}',
    t_x='   x',
    # --- Schritte: was hinter dem Namen steht; beim Lesen und Vergleichen ein Punkt je Sektor, danach t_done (ok in Spalte 37)
    t_gcr='Daten in GCR-Format',
    t_done='{gruen}ok{normal}\n',
    t_one='in einem Durchgang',
    t_of1=' von ',
    t_of2=' Lücken',
    t_tomenu='   RETURN = Menü',
    t_stop='\n\nAbgebrochen.\n',
    # --- Batch-Lauf: erst der Laufwerkstest (t_test), dann die Frage. t_ask, Zahl der Spuren, t_ask2, Minuten, t_ask3
    t_test='\nLaufwerk 8 wird geprüft ...',             # dahinter ok (done) oder t_eclk, t_enoans und t_dhalt
    t_dhalt='\nRETURN = nochmal, STOP = Menü\n',
    t_ask='\n{weiss}KOPIE einlegen{normal}, {gelb}nie das Original!{normal}\n'
          'Sie wird neu beschrieben.\n\n',
    t_ask2=', etwa ',
    t_ask3=' min\n\n'
           'RETURN = Start, STOP = Menü\n',
    # --- Batch-Lauf: fester Bildschirm, Aufbau vom Entwickler vorgegeben. Zeilen passen zu ROW_... in bedienung.py
    t_frame='{home}{weiss}GEOS GAP REPAIR ' + VERSION + '{normal}   ',
    t_spur1=' Spur',                                    # hinter einer Zahl, bei mehr als einer Spur folgt t_en
    t_en='en',
    t_karte='\n'                                          # Spurkarte, auch fuer die Spurwahl; liegt im Programm selbst, siehe IM_PROGRAMM
             '┌{weiss}Spuren{normal}───────────┬───────┬──────┬─────┐\n'
             '│Zone1            │Zone2  │Zone3 │Zone4│\n'
             '│         11111111│1122222│222223│33333│\n'
             '│12345678901234567│8901234│567890│12345│\n'
             '│                 │       │      │     │\n'      # hier zeichnet bedienung.py die Karte (Spalten: mcol)
             '├─────────────────┴───────┴──────┴─────┤\n',
    t_frame2='│.offen {weiss}*{normal}läuft {gruen}+{normal}gut {gelb}-{normal}unlesbar {rot}X{normal}Fehler │\n'
             '├────────────┬──────────────────────┬──┤\n'      # Nummer der Zone: calhead
             '│Abgleich    │                      │  │\n'
             '├────────────┴──────────────────────┴──┤\n'
             '│                                      │\n'      # Lagen, Ergebnis je Lage, Sektoren: thead
             '│                                      │\n'
             '│                                      │\n'
             '├────────────┬──────────────────────┬──┤\n'      # Spur und Versuch: spurline
             '│ Lesen      │                      │  │\n'
             '│ Umwandeln  │                      │  │\n'
             '│ Schreiben  │                      │  │\n'
             '│ GEOS-Test  │                      │  │\n'
             '│ Vergleichen│                      │  │\n'
             '└────────────┴──────────────────────┴──┘\n',
    t_close='└──────────────────────────────────────┘\n',   # am Ende statt der Zeile mit der Spur
    # am Ende: Abgleich aller Zonen, die Striche ueberschreibt caltab bei jeder gemessenen Zone
    t_tab='├{weiss}Abgleich{normal}──────────────────────────────┤\n'
          '│Lage -4 -3 -2 -1  0 +1 +2 +3 +4       │\n'
          '│Zone1 -  -  -  -  -  -  -  -  -    -  │\n'
          '│Zone2 -  -  -  -  -  -  -  -  -    -  │\n'
          '│Zone3 -  -  -  -  -  -  -  -  -    -  │\n'
          '│Zone4 -  -  -  -  -  -  -  -  -    -  │\n',
    t_vgut='{gruen}  gut {normal}',
    t_vknapp='{gelb} knapp{normal}',
    t_vfehler='{rot}Fehler{normal}',
    t_zone='{gelb}Zone ',
    t_calrun='läuft ...',
    t_calbad='{rot}Übertragung unsicher{normal}',
    t_good2='Verbindung gut bei',                       # dahinter die Lage
    t_weak2='Verbindung {gelb}knapp{normal},',
    t_lage2='Lage-4  -3  -2  -1   0  +1  +2  +3  +4',   # Spalten passen zu thead in bedienung.py
    t_spur='{gelb}Spur ',
    t_gap='{normal}──',
    t_line15='───────────────',                         # so lang wie "Versuch 2 von 3"
    t_try='Versuch ',
    t_sectors=' Sektoren,',                             # die Zeile fuellt mit t_fast oder t_dos genau die 38 Spalten im Rahmen
    t_cycles=' Takte/Byte,',
    t_fast='Schnelllader',                              # so wird gelesen
    t_dos='DOS-Lader   ',
    t_help='STOP = anhalten     noch etwa ',
    t_minutes=' min ',
    t_stopping='{gelb}Halt nach dieser Spur ...{normal}            ',
    t_halt='   RETURN = nochmal, STOP = Ende',
    # --- Batch-Lauf: Ende
    t_finished='{weiss}Fertig{normal}\n',
    t_halted='{gelb}Angehalten{normal}\n',
    t_cgood=' repariert\n',
    t_copen=' noch offen\n',
    t_cskip='Unlesbar, nicht verändert:',
    t_cbad='{rot}FEHLER, Spur beschädigt:{normal}',
    t_cbad2='{gelb}Bitte eine neue Kopie verwenden{normal}\n',
    # --- Fehler: zwei Zeilen, dahinter t_halt
    t_esource='   {rot}FEHLER: Spur nicht lesbar{normal}\n'
              '   Diskette und Laufwerk 8 prüfen\n',
    t_ecal='   {rot}FEHLER: Übertragung zu unsicher{normal}\n'
           '   Es wurde nichts geschrieben\n',
    t_eclk='   {rot}FEHLER: Laufwerkstakt nicht 1 MHz\n'      # t_eclk und t_enoans liegen im Programm selbst
           '   {normal}Anderes DOS einstellen\n',
    t_enoans='   {rot}FEHLER: Laufwerk antwortet nicht\n'
             '   {normal}Aus- und einschalten\n',
    t_edisk='   {rot}FEHLER: Nichts geschrieben{normal}\n'
            '   Schreibschutz oder Diskette prüfen\n',
    t_etimeout='   {rot}FEHLER: Spur ist unvollständig{normal}\n'
               '   Sie muss neu geschrieben werden\n',
    t_egeos='   {rot}FEHLER: Lücken falsch{normal}\n'
            '   Die Spur muss neu geschrieben werden\n',
    t_edata='   {rot}FEHLER: Daten stimmen nicht{normal}\n'
            '   Die Spur muss neu geschrieben werden\n',
)

IM_PROGRAMM = 't_eclk', 't_enoans', 't_karte', 't_frame2', 't_wahl', 't_tab'               # passt nicht mehr zu den anderen Texten unter das KERNAL
RAHMEN = dict(zip('─│┌┬┐├┼┤└┴┘✓', b'\xc0\xdd\xb0\xb2\xae\xab\xdb\xb3\xad\xb1\xbd\xba'))

CODES = {'clr': b'\x0e\x93', 'home': b'\x13', 'pfeil': b'\x5e', 'normal': b'\x9a', 'weiss': b'\x05', 'gelb': b'\x9e', 'gruen': b'\x99', 'rot': b'\x96'}


def petscii(name, text):
    """Text in PETSCII fuer den zweiten Zeichensatz (Gross- und Kleinschrift), mit Endekennung."""
    import re
    for a, b in zip('äöüÄÖÜß', ('ae', 'oe', 'ue', 'Ae', 'Oe', 'Ue', 'ss')):
        text = text.replace(a, b)
    for line in re.sub(r'\{\w+\}', '', text).replace('\r', '\n').split('\n'):
        if len(line) > 40:
            raise SystemExit(f'texte.py, {name}: Zeile ist {len(line)} Zeichen lang, erlaubt sind 40:\n{line}')
    # Eine Zeile mit 40 Zeichen bricht von selbst um, sie bekommt kein eigenes Zeilenende
    text = ''.join(z[:-1] if z.endswith('\n') and len(re.sub(r'\{\w+\}', '', z)) == 41 else z for z in re.findall(r'[^\n]*\n|[^\n]+', text))
    out = b''
    for part in re.split(r'(\{\w+\})', text):
        if part.startswith('{'):
            if part[1:-1] not in CODES:
                raise SystemExit(f'texte.py, {name}: {part} gibt es nicht, moeglich sind {", ".join(CODES)}')
            out += CODES[part[1:-1]]
            continue
        for c in part:
            if c == '\n':
                out += b'\r'
            elif c == '\r':                        # Zeile neu schreiben
                out += b'\r\x91'
            elif c in RAHMEN:
                out += bytes([RAHMEN[c]])
            elif 'a' <= c <= 'z':
                out += bytes([ord(c) - 0x20])
            elif 'A' <= c <= 'Z':
                out += bytes([ord(c) + 0x80])
            elif ' ' <= c <= '?' or c in '@[]':
                out += c.encode()
            else:
                raise SystemExit(f'texte.py, {name}: Das Zeichen "{c}" gibt es auf dem C64 nicht')
    return out + b'\0'
