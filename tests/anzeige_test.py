#!/usr/bin/env python3
"""Seltene Anzeigen im Batch-Lauf: knappe Verbindung bei Lage -1, Lesen ueber das DOS, langer Schlussbericht, heiler Rahmen.
Die Werte dafuer schreibt der Test waehrend des Laufs in den Speicher des C64."""
import sys, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'src'))
import os, random, signal, subprocess, tempfile, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import build, vice_test as vt
from texte import VERSION

RAHMEN = {8: '├', 9: '│', 10: '├', 11: '│', 12: '│', 13: '│', 14: '├'}      # Zeile: Zeichen in Spalte 0


def farben(m):
    """gelbe Spalten in den Zeilen 3, 4 (Nummern), 2 (Zonen), 8 (Zone) und 14 (Spur)"""
    c = m.mem_get(0xD800, 0xDBE7)
    return [[x for x in range(40) if c[r * 40 + x] & 15 == 7] for r in (3, 4, 2, 8, 14)]


def ablauf(taste, foto=None):
    """Eine Spur (21) ueber F1 oder F5. Bildschirme und gelbe Spalten: Frage, Lauf (vor dem Schreiben angehalten), Ende.
    foto = (0, 1 oder 2, Datei): dort aufhoeren und den Bildschirm speichern"""
    prg, _ = build.c64_program(); port = vt.free_port(); end = time.monotonic() + 100; out = []
    with tempfile.TemporaryDirectory() as tmp:
        d = Path(tmp) / 'a.d64'; vt.make_d64(d, random.Random(1), 'zz')
        p = subprocess.Popen(['xvfb-run', '-a', *vt.emulator(), '-warp', '-8', str(d), '-binarymonitor', '-binarymonitoraddress', f'ip4://127.0.0.1:{port}',
                              *(['-exitscreenshot', str(foto[1])] if foto else [])], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        try:
            m = vt.Monitor(port); m.sock.settimeout(20); m.resume(); time.sleep(1.5); vt.prepare(m)
            m.mem_set(0x801, prg); m.mem_set(0x2D, (0x801 + len(prg)).to_bytes(2, 'little') * 3); m.resume()

            def wait(cond):
                while not cond():
                    assert time.monotonic() < end, vt.screen(m)
                    m.resume(); time.sleep(.05)

            def go(k, stage):
                m.feed(k); m.resume(); wait(lambda: m.mem_get(build.STAGE, build.STAGE)[0] == stage); time.sleep(.2)

            def snap():
                out.append((vt.screen(m), farben(m))); m.resume()
                return foto and foto[0] == len(out) - 1
            go('RUN\r', build.S_MENU)
            if taste == 'F5':
                go('\x87', build.S_RANGE); m.mem_set(build.SEL, bytes(t == 21 for t in range(1, 36))); m.resume(); m.mem_set(build.STAGE, b'\0'); go('  \r', build.S_BATCH)
            else:
                go('\x85', build.S_BATCH)
            if not snap():
                h = vt.Hold(m, 'dowrite'); m.feed('\r'); m.resume(); wait(h.reached)
                if not snap():
                    h.release(); go('', build.S_END); snap()
            m.quit(); p.wait(20)
        finally:
            if p.poll() is None:
                os.killpg(p.pid, signal.SIGTERM)
    return out


def solo():
    """F1 und F5 mit derselben Spur muessen in jedem Schritt denselben Bildschirm zeigen, und zwar den des Batch-Laufs"""
    with ThreadPoolExecutor(2) as ex:
        a, b = ex.map(ablauf, ('F1', 'F5'))
    (frage, _), (lauf, gelb), (ende, gelb2) = a
    leer = '│Zone{} -  -  -  -  -  -  -  -  -    -  │'
    ok = {'gleich F5': a == b, 'Schnelllader': '\n│19 Sektoren,28 Takte/Byte,Schnelllader│\n' in lauf, 'Frage': 'Laufwerk 8 wird geprueft ...         ok\nKOPIE einlegen, nie das Original!\nSie wird neu beschrieben.\n' in frage and '\n1 Spur, etwa 1 min\n' in frage and '┌' not in frage,
          'Lauf': lauf.split('\n')[0] == f'GEOS GAP REPAIR {VERSION}   1 Spur' and '│   *   │' in lauf and lauf.endswith('STOP = anhalten     noch etwa 1 min'),
          'gelb': gelb == [[22], [22], list(range(19, 26)), list(range(1, 7)), list(range(1, 8))] and gelb2 == [[]] * 5,
          'Ende': '│   +   │' in ende and all(leer.format(n) in ende for n in (1, 3, 4)) and '│Zone2 x  x  x  ✓ [✓] ✓' in ende
                  and ende.endswith('┘\nFertig\n1 Spur repariert\n   RETURN = Menue')}
    if not all(ok.values()):
        print(*(x for r in (a, b) for x in r), sep='\n')
    return ok


def wahl(auswahl, cursor, foto=None):
    """Seite "Spuren selbst waehlen" (F5) mit dieser Auswahl; prueft Texte, Farben und Blinken"""
    prg, _ = build.c64_program(); port = vt.free_port(); end = time.monotonic() + 60
    with tempfile.TemporaryDirectory() as tmp:
        p = subprocess.Popen(['xvfb-run', '-a', *vt.emulator(), '-warp', '-binarymonitor', '-binarymonitoraddress', f'ip4://127.0.0.1:{port}',
                              *(['-exitscreenshot', str(foto)] if foto else [])], cwd=tmp, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        try:
            m = vt.Monitor(port); m.sock.settimeout(20); m.resume(); time.sleep(1.5); vt.prepare(m)
            m.mem_set(0x801, prg); m.mem_set(0x2D, (0x801 + len(prg)).to_bytes(2, 'little') * 3); m.resume()

            def go(k, stage):
                m.feed(k); m.resume()
                while m.mem_get(build.STAGE, build.STAGE)[0] != stage:
                    assert time.monotonic() < end, vt.screen(m)
                    m.resume(); time.sleep(.05)
                m.resume(); time.sleep(.2)
            go('RUN\r', build.S_MENU); go('\x87', build.S_RANGE)
            m.mem_set(build.SEL, bytes(t in auswahl for t in range(1, 36))); m.mem_set(build.CURS, bytes([cursor])); m.mem_set(build.STAGE, b'\0'); go('  ', build.S_RANGE)
            text, raw, col, phases = vt.screen(m), m.mem_get(0x400, 0x7E7), [c & 15 for c in m.mem_get(0xD800, 0xDBE7)], set()
            ende = time.monotonic() + 5
            while len(phases) < 2 and time.monotonic() < ende:
                m.resume(); time.sleep(.01); x = m.mem_get(0x4C8, 0x4EF); phases.add(x[cursor + sum(cursor >= z.first for z in build.ZONES[1:])] >> 7)
            m.quit(); p.wait(20)
        finally:
            if p.poll() is None:
                os.killpg(p.pid, signal.SIGTERM)
    spalte = lambda t: t + sum(t >= z.first for z in build.ZONES[1:])
    zone = sum(cursor >= z.first for z in build.ZONES); z = build.ZONES[zone - 1]; n = len(auswahl); spuren = '1 Spur' if n == 1 else f'{n} Spuren'
    soll = [f"GEOS GAP REPAIR {VERSION}   Spuren waehlen", '┌Spuren───────────┬───────┬──────┬─────┐', '│Zone1            │Zone2  │Zone3 │Zone4│', '│         11111111│1122222│222223│33333│', '│12345678901234567│8901234│567890│12345│',
            '│' + '│'.join(''.join('X' if t in auswahl else '-' for t in range(q.first, q.last + 1)) for q in build.ZONES) + '│',
            '├─────────────────┴───────┴──────┴─────┤', '│ - nicht gewaehlt    X wird bearbeitet│',
            '├' + f'Spur {cursor}'.ljust(12, '─') + '┬' + '─' * 25 + '┤']
    minuten = max(1, (1800 + 1500 * n) // 3600)
    werte = (('Auswahl', 'wird bearbeitet' if cursor in auswahl else 'nicht gewaehlt'), ('Zone', str(zone)), ('Sektoren', f'{z.sectors}, {z.slot} Takte/Byte'),
             ('Gewaehlt', spuren + (f', etwa {minuten} min' if n else '')), ('', ''), ('Cursor', '<-zu einer anderen Spur->'),
             ('Leertaste', f'Spur {cursor} ' + ('wieder abwaehlen' if cursor in auswahl else 'auswaehlen')),
             ('RETURN', f'weiter mit {spuren}' if n else 'erst eine Spur auswaehlen'), ('STOP', 'zurueck zum Menue'))
    for a, b in werte:
        soll.append(f'│ {a:<11}│{b:<25}│' if a else '├Tasten──────┼' + '─' * 25 + '┤')
    soll.append('└────────────┴' + '─' * 25 + '┘')
    ist = text.split('\n'); gelb = lambda r: [x for x in range(40) if col[r * 40 + x] == 7]
    ist[5] = ''.join({0x2D: '-', 0x58: 'X', 0x5D: '│'}.get(c & 127, '?') for c in raw[200:240])      # inverse Zeichen
    karte = [spalte(t) for t in range(1, 36)]
    ok = {'Text': ist[:len(soll)] == soll and not ''.join(ist[len(soll):]).strip(), 'hinterlegt': gelb(5) == karte and all(raw[200 + spalte(t)] & 128 for t in range(1, 36) if t != cursor),
          'Striche normal': all(raw[200 + x] < 128 and col[200 + x] == 14 for x in (0, 18, 26, 33, 39)), 'Nummer': gelb(3) == gelb(4) == [spalte(cursor)],
          'Zone': gelb(2) == [spalte(t) for t in range(z.first, z.last + 1)], 'blinkt': phases == {0, 1}, 'RETURN gelb': (col[16 * 40 + 14] == 7) == (n == 0)}
    if not all(ok.values()):
        print('\n'.join(soll), text, gelb(3), gelb(2), gelb(16), sep='\n')
    return ok


def menue(foto=None):
    """Menue: Hinweis auf die KI in Zeile 20 und 21, mittig; die Farbe wechselt zwischen gelb und Hintergrund, nach STOP bleibt er gelb"""
    prg, _ = build.c64_program(); port = vt.free_port(); end = time.monotonic() + 60
    with tempfile.TemporaryDirectory() as tmp:
        p = subprocess.Popen(['xvfb-run', '-a', *vt.emulator(), '-warp', '-binarymonitor', '-binarymonitoraddress', f'ip4://127.0.0.1:{port}',
                              *(['-exitscreenshot', str(foto)] if foto else [])], cwd=tmp, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        try:
            m = vt.Monitor(port); m.sock.settimeout(20); m.resume(); time.sleep(1.5); vt.prepare(m)
            m.mem_set(0x801, prg); m.mem_set(0x2D, (0x801 + len(prg)).to_bytes(2, 'little') * 3); m.resume(); m.feed('RUN\r'); m.resume()

            def farbe():
                return {c & 15 for c in m.mem_get(0xD800 + 20 * 40, 0xD800 + 22 * 40 - 1)}
            while m.mem_get(build.STAGE, build.STAGE)[0] != build.S_MENU:
                assert time.monotonic() < end, vt.screen(m)
                m.resume(); time.sleep(.05)
            m.resume(); time.sleep(.2); text, roh, phasen, ende = vt.screen(m), m.mem_get(0x400, 0x7E7), set(), time.monotonic() + 5
            while not {7, 6} <= phasen and time.monotonic() < ende:
                f = farbe(); phasen |= f if len(f) == 1 else set(); m.resume(); time.sleep(.01)
            while foto and farbe() != {7}:
                m.resume(); time.sleep(.003)
            if foto:
                m.quit(); p.wait(20); return {}
            m.feed('\x03'); m.resume(); aus = ''
            while 'Abgebrochen.\nready.' not in aus:
                assert time.monotonic() < end, aus
                time.sleep(.05); aus = vt.screen(m); roh2 = m.mem_get(0x400, 0x7E7); farben_ram = [c & 15 for c in m.mem_get(0xD800, 0xDBE7)]; m.resume()
            m.quit(); p.wait(20)
        finally:
            if p.poll() is None:
                os.killpg(p.pid, signal.SIGTERM)
    zeilen, ki = text.split('\n'), ['       Das Programm wurde mit KI-', '   Hilfe (Claude Opus 5.6) erstellt!']
    zeile = lambda b, r: b[r * 40:r * 40 + 40]
    rest = [r for r in range(25) if zeile(roh2, r) in (zeile(roh, 20), zeile(roh, 21))]
    ok = {'Titel': zeilen[0] == f'GEOS GAP REPAIR {VERSION} by ZAK256', 'KI': zeilen[-3:] == [' STOP = Ende', *ki],
          'KI Zeile 20 und 21': [[x for x in range(40) if zeile(roh, r)[x] != 32][::len(z.strip().replace(' ', '')) - 1] for r, z in zip((20, 21), ki)] == [[7, 32], [3, 35]],
          'blinkt': phasen == {6, 7}, 'nach STOP sichtbar': len(rest) == 2 and all(farben_ram[r * 40 + 10] == 7 for r in rest)}
    if not all(ok.values()):
        print(text, aus, phasen, sep='\n')
    return ok


def main():
    prg, info = build.c64_program(); lab = info['c64_labels']; port = vt.free_port(); end = time.monotonic() + 100
    with tempfile.TemporaryDirectory() as tmp:
        d = Path(tmp) / 'a.d64'; vt.make_d64(d, random.Random(1), 'zz')
        p = subprocess.Popen(['xvfb-run', '-a', *vt.emulator(), '-warp', '-8', str(d), '-binarymonitor', '-binarymonitoraddress', f'ip4://127.0.0.1:{port}'],
                             stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        try:
            m = vt.Monitor(port); m.sock.settimeout(20); m.resume(); time.sleep(1.5); vt.prepare(m)
            m.mem_set(0x801, prg); m.mem_set(0x2D, (0x801 + len(prg)).to_bytes(2, 'little') * 3); m.resume()

            def wait(cond):
                while not cond():
                    assert time.monotonic() < end, vt.screen(m)
                    m.resume(); time.sleep(.02)
            peek = lambda x: m.mem_get(x, x)[0]
            for k in ('RUN\r', '\x86', '\r'):
                m.feed(k); m.resume(); time.sleep(1.2)
            wait(lambda: peek(build.SPUR) == 1 and '41 von 41' in vt.screen(m))
            for x, v in ((build.LAGE, 3), (build.GUTE, 2), (build.LFAIL, 2)):
                m.mem_set(x, bytes([v]))
            m.mem_set(lab['reslage'], bytes([3])); m.mem_set(lab['resgute'], bytes([2]))
            wait(lambda: peek(build.SPUR) == 2 and 'DOS-Lader' in vt.screen(m) and '....' in vt.screen(m).split('Lesen')[1][:20])
            weak, col1 = vt.screen(m), farben(m); m.mem_set(build.RESULT + 2, bytes([2]) * 32)
            wait(lambda: peek(build.STAGE) == build.S_END)
            last, col2 = vt.screen(m), farben(m)
            c = m.mem_get(0xD800 + 10 * 40, 0xD800 + 11 * 40 - 1); tcol = [x & 15 for x in (c[16], c[19], c[7], c[35])]
            # zweiter Lauf nur mit Spur 35: die Werte des ersten duerfen nicht wieder auftauchen
            m.feed('\r'); m.resume(); wait(lambda: peek(build.STAGE) == build.S_MENU); m.feed('\x86'); m.resume()
            wait(lambda: peek(build.STAGE) == build.S_BATCH); m.mem_set(build.RESULT, bytes([5]) * 34); m.feed('\r'); m.resume()
            wait(lambda: peek(build.STAGE) == build.S_END); again = vt.screen(m); m.quit(); p.wait(20)
        finally:
            if p.poll() is None:
                os.killpg(p.pid, signal.SIGTERM)
    listed = [int(x) for x in last.split('veraendert:')[1].split('RETURN')[0].split()]
    ok = {'knapp': '│Verbindung knapp, -1  │ok│' in weak and '-2 [-1]  0' in weak, 'DOS': '\n│21 Sektoren,26 Takte/Byte,DOS-Lader   │\n' in weak,
          'Liste': listed == list(range(3, 35)), 'Bericht': 'Fertig\n3 Spuren repariert' in last and last.endswith('RETURN = Menue')}
    leer = '│Zone{} -  -  -  -  -  -  -  -  -    -  │'
    ok['Tabelle'] = all(x in last for x in ('├Abgleich───', '│Lage -4 -3 -2 -1  0 +1 +2 +3 +4       │', '│Zone1 x  x  x [✓] ✓  ✓  x  x  x  knapp│',
                                            leer.format(2), leer.format(3), '│Zone4 x  x  ✓  ✓ [✓] ✓  ✓  x  x   gut │'))
    ok['Farben der Tabelle'] = tcol == [1, 13, 14, 7]
    ok['zweiter Lauf'] = all(leer.format(n) in again for n in (1, 2, 3)) and '│Zone4 x  x  ✓' in again
    if not ok['zweiter Lauf'] or not ok['Farben der Tabelle']:
        print(tcol, again, sep='\n')
    ok['gelb'] = col1 == [[2], [2], list(range(1, 18)), list(range(1, 7)), list(range(1, 7))]
    RAHMEN_ENDE = {8: '├', 9: '│', 10: '│', 11: '│', 12: '│', 13: '│', 14: '└'}
    ok['am Ende nichts gelb'] = col2 == [[]] * 5
    if not ok['gelb'] or not ok['am Ende nichts gelb']:
        print(col1, col2)
    for name, text, rows in (('Rahmen', weak, RAHMEN), ('Rahmen am Ende', last, RAHMEN_ENDE)):
        z = text.split('\n'); i = next(i for i, x in enumerate(z) if x.startswith('┌')) - 1
        ok[name] = all(len(z[i + r]) == 40 and z[i + r][0] in c and z[i + r][39] in '│┤┘' for r, c in rows.items())
    ok |= {'F1 ' + k: v for k, v in solo().items()}
    ok |= {'Menue ' + k: v for k, v in menue().items()}
    faelle = ((), 21), ((14,), 21), ((9, 14, 21, 35), 9), (range(1, 36), 35), ((3,), 28)
    with ThreadPoolExecutor(3) as ex:
        for (auswahl, cursor), r in zip(faelle, ex.map(lambda f: wahl(*f), faelle)):
            ok |= {f'Wahl {len(auswahl)}/{cursor} {k}': v for k, v in r.items()}
    if not all(ok.values()):
        print(weak, last, sep='\n')
    print('OK' if all(ok.values()) else 'FEHLER', ok)
    return all(ok.values())


if __name__ == '__main__':
    raise SystemExit(not main())
