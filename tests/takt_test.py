#!/usr/bin/env python3
"""Taktmessung vor dem Abgleich in VICE. Jeder Fall laeuft auf einer Spur, danach muss die Diskette unveraendert sein.
  good     Messung nahe 1 MHz, die Spur wird geschrieben
  fast     1571 im 2-MHz-Modus: das Programm schickt U0>M1 statt U0>M0 (braucht GAP_DOS71, sonst nimmt der Test das ROM von VICE)
  hang1    das Laufwerk bleibt schon bei der Messung haengen, hang2 beim Abgleich
  nodrive  kein Laufwerk 8. fast, hang1 und nodrive muessen schon im Laufwerkstest vor dem Einlegen auffallen
  empty    keine Diskette: der Laufwerkstest klappt trotzdem, erst das Lesen scheitert
  latefast, latehang   wie fast und hang1, aber erst nach dem Laufwerkstest: die Messung vor dem Abgleich muss es merken
  retry    erst 2 MHz im Laufwerkstest, dann 1 MHz und RETURN: es geht normal weiter
  ntsc     C64 mit NTSC
  link     Uebertragung um LINK Takte verschoben: Lagentabelle und Messwerte"""
import sys, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'src'))
import argparse, os, random, signal, subprocess, sys, tempfile, time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import build, abgleich, vice_test as vt

LINK = -6.0
DRIVES = Path.home() / '.local/share/vice/DRIVES'
ROM71 = str(DRIVES / 'dos1571-310654-05.bin')
HANG = b'\x78\x4C\x01\x03'                         # SEI, JMP $0301


def patched(case):
    prg, info = build.c64_program(link_shift=LINK if case == 'link' else 0.0)
    prg = bytearray(prg)

    def swap(old, new, count):
        assert prg.count(old) == count, (case, prg.count(old)); i = -1
        for _ in range(count):
            i = prg.index(old, i + 1); prg[i:i + len(new)] = new
    if case in ('fast', 'retry'):
        swap(b'U0>M0', b'U0>M1', prg.count(b'U0>M0'))
    if case == 'hang1':
        swap(abgleich.drive_clock()[0], HANG, 1)
    if case == 'hang2':
        swap(abgleich.drive_test(build.ZONES[0])[0][:abgleich.HEAD], HANG, 1)
    return bytes(prg), info


def run(case, track=21, shot=None):
    prg, info = patched(case); lab = info['c64_labels']; early = case in ('fast', 'hang1', 'nodrive'); port = vt.free_port(); end = time.monotonic() + 100
    if 'fast' in case or case == 'retry':
        for k in ('GAP_DOS', 'GAP_DOS2', 'GAP_DOS71CR'):
            os.environ.pop(k, None)
        os.environ.setdefault('GAP_DOS71', ROM71)
    with tempfile.TemporaryDirectory(prefix='takt-') as tmp:
        d = Path(tmp) / 'a.d64'; vt.make_d64(d, random.Random(1), 'zz'); before = d.read_bytes()
        p = subprocess.Popen(['xvfb-run', '-a', *vt.emulator(), *(['-ntsc'] if case == 'ntsc' else ['-pal']), '-warp', '-sounddev', 'dummy', '-drive8truedrive', '+virtualdev8',
                              *(['-drive8type', '0'] if case == 'nodrive' else [] if case == 'empty' else ['-8', str(d)]), '-binarymonitor', '-binarymonitoraddress', f'ip4://127.0.0.1:{port}',
                              *(['-exitscreenshot', shot] if shot else [])], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, start_new_session=True)
        try:
            m = vt.Monitor(port); m.sock.settimeout(30); m.resume(); time.sleep(1.5); vt.prepare(m)
            m.mem_set(0x801, prg); m.mem_set(0x2D, (0x801 + len(prg)).to_bytes(2, 'little') * 3); m.mem_set(build.STAGE, b'\0'); m.resume()

            def go(k, *stages):
                m.feed(k); m.resume()
                while (s := m.mem_get(build.STAGE, build.STAGE)[0]) not in stages:
                    assert time.monotonic() < end, (case, vt.screen(m))
                    m.resume(); time.sleep(.05)
                m.resume(); time.sleep(.2); return s
            go('RUN\r', build.S_MENU); stage = go('\x85', build.S_BATCH, build.S_HALT)

            def poke(old, new, first, last):
                raw = bytes(m.mem_get(first, last)); assert raw.count(old) == 1, case; m.mem_set(first + raw.index(old), new); m.resume()
            if case == 'retry':
                assert stage == build.S_HALT and 'Laufwerkstakt nicht 1 MHz' in vt.screen(m); m.resume()
                poke(b'U0>M1', b'U0>M0', lab['init'], lab['init'] + 8); poke(b'U0>M1', b'U0>M0', lab['chkcmds'], lab['chkcmds'] + 8); m.mem_set(build.STAGE, b'\0'); m.resume(); stage = go('\r', build.S_BATCH)
            assert early == (stage == build.S_HALT), vt.screen(m)
            if early:
                text = vt.screen(m); why, *k = m.mem_get(build.WHY, build.KHZ + 3); m.resume()
                if not shot:
                    m.mem_set(build.STAGE, b'\0'); go('\x03', build.S_MENU)
            if case == 'latefast':
                poke(b'U0>M0', b'U0>M1', lab['init'], lab['init'] + 8)
            if case == 'latehang':                         # Kopie des Abgleichs im RAM unter dem KERNAL
                at = build.MODCOPY + prg[build.MODULE - 0x801:].index(abgleich.drive_clock()[0]); m.mem_set(at, HANG); m.resume()
            m.mem_set(build.RESULT, bytes(0 if t == track else 5 for t in range(1, 36)))
            if not early:
                stage = go('\r', build.S_HALT, build.S_END)
                text = vt.screen(m); why, *k = m.mem_get(build.WHY, build.KHZ + 3)
            khz = k[0] | k[1] << 8, k[2] | k[3] << 8; m.resume()
            if stage == build.S_HALT and not shot and not early:
                go('\x03', build.S_END); text += '\n' + vt.screen(m); m.resume()
            m.quit(); p.wait(20)
        finally:
            if p.poll() is None:
                os.killpg(p.pid, signal.SIGTERM)
        same = d.read_bytes() == before
    near = lambda f: all(abs(x - f) <= 2 * f / 1000 for x in khz)
    shown = 'Takt {:.3f} MHz, Buszugriff {:.3f} MHz'.format(*(x / 1000 for x in khz)).replace('.', ',') in text
    ok = {'good': why == 0 and near(1000) and not shown and 'Takt 1' not in text and stage == build.S_END and '1 Spur repariert' in text,
          'fast': why == abgleich.W_CLOCK and near(2000) and shown and 'Laufwerkstakt nicht 1 MHz' in text and 'Lage-4' not in text,
          'hang1': why == abgleich.W_NOANS and khz == (0, 0) and 'MHz' not in text and 'antwortet nicht' in text and 'Lage-4' not in text,
          'hang2': why == abgleich.W_NOANS and near(1000) and shown and 'antwortet nicht' in text and 'Lage-4' not in text}
    ok |= {'empty': why == 0 and near(1000) and 'nicht lesbar' in text, 'latefast': ok['fast'], 'latehang': ok['hang1'], 'retry': ok['good'], 'nodrive': why == 0 and khz == (0, 0) and 'antwortet nicht' in text}
    ok['link'] = ok['ntsc'] = why == abgleich.W_FEW and near(1000) and shown and 'Lage-4' in text and 'zu unsicher' in text
    good = ok[case] and (same or case in ('good', 'retry'))       # eine D64 kennt keine Luecken, auch 'good' aendert sie nicht
    print('OK' if good else 'FEHLER', case, f'Spur {track}, Grund {why}, kHz {khz}, Diskette', 'unveraendert' if same else 'VERAENDERT', flush=True)
    if not good:
        print(text)
    return good


if __name__ == '__main__':
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('--case', default='good,hang1,hang2,link,ntsc,fast,nodrive,empty,latefast,latehang,retry'); ap.add_argument('--tracks', default='21'); ap.add_argument('--shot')
    o = ap.parse_args()
    jobs = [(c, int(t), o.shot) for t in o.tracks.split(',') for c in o.case.split(',')]
    with ProcessPoolExecutor(6) as ex:                     # eigene Prozesse: 'fast' stellt das Laufwerk um
        sys.exit(not all(ex.map(run, *zip(*jobs))))
