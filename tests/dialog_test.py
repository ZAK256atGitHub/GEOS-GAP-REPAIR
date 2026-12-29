#!/usr/bin/env python3
"""Dialogue paths in VICE: unreadable source, RUN/STOP, new attempt after an error, second RUN."""
import sys, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'src'))
import os, random, signal, struct, subprocess, sys, tempfile, time
from pathlib import Path
import build, vice_test as vt

TR = 23                                            # wird unter F5 gewaehlt
F1, F3, F5, F7, RIGHT, LEFT = '\x85', '\x86', '\x87', '\x88', '\x1d', '\x9d'
case = sys.argv[1]                                 # source | nodisk | stop | retry
with tempfile.TemporaryDirectory(prefix='spur21dlg-') as tmp:
    good, bad = Path(tmp) / 'q.d64', Path(tmp) / 'k.g64'
    data = vt.make_d64(good, random.Random(3))[vt.pos(TR):vt.pos(TR) + vt.size(TR)]
    subprocess.run(['c1541', '-format', 'kaputt,kk', 'g64', str(bad)], check=True, capture_output=True)
    img = bytearray(bad.read_bytes())
    off = struct.unpack_from('<I', img, 12 + 4 * 2 * (TR - 1))[0]
    img[off + 2:off + 2 + 7692] = b'\x55' * 7692   # track without any sector
    bad.write_bytes(img)
    port, text = vt.free_port(), vt.free_port()
    disk = [] if case == 'nodisk' else ['-8', str(bad if case == 'source' else good)]
    env = {k: v for k, v in os.environ.items() if k != 'WAYLAND_DISPLAY'}
    p = subprocess.Popen(['xvfb-run', '-a', '-s', '-screen 0 1024x768x24', *vt.emulator(), '-pal', '-warp',
                          '-sounddev', 'dummy', '-drive8truedrive', '+virtualdev8', *disk,
                          '-remotemonitor', '-remotemonitoraddress', f'ip4://127.0.0.1:{text}',
                          '-binarymonitor', '-binarymonitoraddress', f'ip4://127.0.0.1:{port}'],
                         env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
    try:
        m = vt.Monitor(port); m.sock.settimeout(10)

        def key(k, status=None, stage=None):
            """Press a key, then wait for the result code or the stage; returns the screen."""
            m.mem_set(build.STATUS, b'\0'); m.mem_set(build.STAGE, b'\0')
            m.resume(); m.feed(k); m.resume()
            end = time.monotonic() + 60
            while time.monotonic() < end:
                time.sleep(0.2)
                st, sg = m.mem_get(build.STATUS, build.STATUS)[0], m.mem_get(build.STAGE, build.STAGE)[0]
                scr = vt.screen(m); m.resume()
                if (status is not None and st == status) and (stage is None or sg == stage) or \
                        (status is None and sg == stage):
                    time.sleep(0.1)
                    return scr
            raise SystemExit(f'FEHLER {case}: status {st} stage {sg}\n{scr}')

        def ignored(keys, stage):
            """These keys must do nothing: the program keeps waiting at the same place."""
            m.resume(); m.feed(keys); m.resume(); time.sleep(1)
            assert m.mem_get(build.STAGE, build.STAGE)[0] == stage, 'Taste nicht ignoriert'
            assert m.mem_get(0xC6, 0xC6)[0] == 0, 'Tasten nicht abgeholt'; m.resume()
        prg = build.c64_program()[0]
        m.resume(); time.sleep(1.5)
        vt.prepare(m)
        m.mem_set(0x0801, prg); m.mem_set(0x2D, (0x0801 + len(prg)).to_bytes(2, 'little') * 3); m.resume()
        def values(cursor, tries, *chosen):
            """Cursor, Zahl der Versuche und gewaehlte Spuren, im Speicher und (unter F5) auf dem Bildschirm"""
            sel = m.mem_get(build.SEL, build.SEL + 34)
            got = m.mem_get(build.CURS, build.CURS)[0], m.mem_get(build.VERS, build.VERS)[0], *(t for t in range(1, 36) if sel[t - 1]); m.resume()
            assert got == (cursor, tries, *chosen), (got, cursor, tries, chosen)

        def row(cursor, *chosen):
            """Die Karte mit - und X: alles invers, nur das Feld unter dem Cursor wechselt zwischen invers und normal"""
            seen, want, end = set(), [0x58 if t in chosen else 0x2D for t in range(1, 36)], time.monotonic() + 5
            while len(seen) < 2:
                line = m.mem_get(0x0400 + 5 * 40, 0x0427 + 5 * 40); m.resume()
                got = [line[t + sum(t >= z.first for z in build.ZONES[1:])] for t in range(1, 36)]
                assert [c & 127 for c in got] == want and all(c & 128 for t, c in enumerate(got, 1) if t != cursor), got
                seen.add(got[cursor - 1] >> 7); assert time.monotonic() < end, 'Cursor blinkt nicht'; time.sleep(.01)

        def walk(keys):
            for k in keys:
                key(k, stage=build.S_RANGE)

        def choose():
            """nur Spur TR waehlen"""
            key(F5, stage=build.S_RANGE); m.mem_set(build.CURS, bytes([TR - 2])); m.mem_set(build.SEL, bytes(35)); m.resume()
            walk((RIGHT, RIGHT, ' ')); row(TR, TR)
            scr = key('\r', stage=build.S_BATCH); assert '\n1 Spur, etwa 1 min' in scr, scr
        key('RUN\r', stage=build.S_MENU); values(1, 3)
        if case == 'stop':
            ignored(' +-x\r'[:4], build.S_MENU)
            for n in (4, 5, 6, 7, 8, 9, 1, 2, 3):
                key(F7, stage=build.S_MENU); values(1, n)
            key(F5, stage=build.S_RANGE); row(1); ignored('+-x' + F1 + F3 + F5 + F7 + '\r', build.S_RANGE)     # ohne Auswahl kein RETURN
            walk(LEFT); row(35); walk(' '); row(35, 35); walk(RIGHT); row(1, 35); walk((' ', RIGHT)); row(2, 1, 35)      # ueber den Rand
            walk((LEFT, ' ')); row(1, 35)
            m.feed(RIGHT * 9); m.resume(); time.sleep(.5); row(10, 35); m.feed(RIGHT * 7 + LEFT); m.resume(); time.sleep(.5); row(16, 35)      # schnell getippt
            walk(RIGHT * 2 + ' '); row(18, 18, 35); values(18, 3, 18, 35)
            scr = key('\r', stage=build.S_BATCH); assert '2 Spuren, etwa' in scr, scr
            key('\x03', stage=build.S_MENU); scr = key(F3, stage=build.S_BATCH); assert '35 Spuren, etwa' in scr, scr
            ignored(' +' + F1, build.S_BATCH); key('\x03', stage=build.S_MENU)
            scr = key(F1, stage=build.S_BATCH); assert '\n1 Spur, etwa 1 min' in scr, scr; assert [t for t in range(1, 36) if m.mem_get(build.RESULT + t - 1, build.RESULT + t - 1)[0] == 0] == [21]; m.resume(); key('\x03', stage=build.S_MENU)
            scr = key(F5, stage=build.S_RANGE); row(18, 18, 35); assert '├Spur 18' in scr and '│ Gewaehlt   │2 Spuren, etwa 1 min' in scr, scr     # die Auswahl bleibt erhalten
            key('\x03', stage=build.S_MENU)
        choose()
        ignored(' +-x' + F1 + F3, build.S_BATCH)
        done = 'Fertig\n1 Spur repariert\n   RETURN = Menue'

        def start(spoil):
            """RETURN druecken und das Programm vor dem Schreiben kurz anhalten; spoil: Daten im Speicher aendern"""
            m.mem_set(build.STATUS, b'\0'); m.mem_set(build.STAGE, b'\0'); h = vt.Hold(m, 'dowrite'); m.feed('\r'); m.resume(); end = time.monotonic() + 60
            while not h.reached():
                time.sleep(.1); assert time.monotonic() < end, vt.screen(m)
            assert m.mem_get(build.RAW, build.RAW + vt.size(TR) - 1) == data
            if spoil:
                m.mem_set(build.RAW, bytes([data[0] ^ 255]))
            h.release()
        if case in ('source', 'nodisk'):
            if case == 'source':                                # unlesbar: uebersprungen und gemeldet, danach mit einer guten Diskette
                scr = key('\r', build.E_SOURCE, build.S_END); assert f'0 Spuren repariert\nUnlesbar, nicht veraendert: {TR}\n' in scr, scr
                assert bad.read_bytes() == img, 'Diskette veraendert'
                key('\r', stage=build.S_MENU); choose()
            else:                                               # Laufwerk ohne Diskette: anhalten
                scr = key('\r', build.E_SOURCE, build.S_HALT); assert 'FEHLER: Spur nicht lesbar' in scr and 'RETURN = nochmal' in scr, scr
            con = vt.attach(text, good)
            scr = key('\r', build.OK, build.S_END); assert done in scr and 'FEHLER' not in scr.replace('XFehler', ''), scr
            assert m.mem_get(build.RAW, build.RAW + vt.size(TR) - 1) == data; m.resume()
        elif case == 'stop':
            before = good.read_bytes()
            key('\x03', stage=build.S_MENU); time.sleep(1); assert good.read_bytes() == before        # STOP vor dem Start
            choose(); start(False)
            scr = key('\x03', build.OK, build.S_END); assert done in scr, scr                       # STOP im Lauf: die Spur wird fertig, danach gibt es keine mehr
            key('\r', stage=build.S_MENU); scr = key('\x03', build.E_STOP); assert 'Abgebrochen' in scr, scr
        else:
            start(True); scr = key('', build.E_DATA, build.S_HALT); assert 'Versuch 3 von 3' in scr and 'FEHLER: Daten stimmen nicht' in scr, scr
            m.mem_set(build.RAW, data[:1]); m.resume()
            scr = key('\r', build.OK, build.S_END); assert done in scr, scr
            key('\r', stage=build.S_MENU); key('\x03', build.E_STOP); time.sleep(0.5)            # zweiter Start mit RUN
            key('RUN\r', stage=build.S_MENU); choose(); start(True); key('', build.E_DATA, build.S_HALT)
            scr = key('\x03', build.E_DATA, build.S_END); assert f'Spur beschaedigt: {TR}\n' in scr and 'neue Kopie' in scr, scr
            key('\r', stage=build.S_MENU); choose(); scr = key('\r', build.OK, build.S_END); assert done in scr, scr
        print('OK', case)
        m.quit(); p.wait(20)
    finally:
        if p.poll() is None:
            os.killpg(p.pid, signal.SIGTERM)
