#!/usr/bin/env python3
"""Write one track, then read it back in a fresh VICE with the stock DOS (U1)."""
import sys, pathlib; sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'src'))
import os, random, subprocess, sys, tempfile, time
from pathlib import Path
import build, vice_test as vt

BASIC = lambda track: ('10 open15,8,15,"i0":open2,8,2,"#":a=16384\n'
         '20 fors=0to%d:print#15,"u1";2;0;%d;s:input#15,e,m$,t,u:ife>19thenpoke2,99:end\n'
         '30 fori=0to255:get#2,a$:pokea,asc(a$+chr$(0)):a=a+1:next:next:poke2,1\n') % (vt.SPT[track - 1] - 1, track)

track = int(sys.argv[1]) if len(sys.argv) > 1 else 13
seed = 7
with tempfile.TemporaryDirectory(prefix='spur21dos-') as tmp:
    d64, prg = Path(tmp) / 'k.d64', Path(tmp) / 'r.prg'
    r = vt.run(build.c64_program()[0], random.Random(seed), keep=d64, track=track)
    data = Path(str(d64) + '.data').read_bytes()
    subprocess.run(['petcat', '-w2', '-o', str(prg)], input=BASIC(track).encode(), check=True, capture_output=True)
    raw = prg.read_bytes()[2:]
    port = vt.free_port()
    env = {k: v for k, v in os.environ.items() if k != 'WAYLAND_DISPLAY'}
    p = subprocess.Popen(['xvfb-run', '-a', '-s', '-screen 0 1024x768x24', *vt.emulator(), '-pal', '-warp',
                          '-sounddev', 'dummy', '-drive8truedrive', '+virtualdev8',
                          '-8', str(d64), '-binarymonitor', '-binarymonitoraddress', f'ip4://127.0.0.1:{port}'],
                         env=env, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    try:
        m = vt.Monitor(port, alive=lambda: p.poll() is None)
        m.resume(); time.sleep(1.5)
        vt.prepare(m)
        end = 0x801 + len(raw)
        m.mem_set(0x801, raw); m.mem_set(0x2D, end.to_bytes(2, 'little') * 3); m.mem_set(2, b'\0')
        m.resume(); m.feed('RUN\r'); m.resume()
        st, stop = 0, time.monotonic() + 45
        while st not in (1, 99) and time.monotonic() < stop:
            time.sleep(0.3); st = m.mem_get(2, 2)[0]
            got = m.mem_get(0x4000, 0x4000 + vt.size(track) - 1) if st == 1 else b''
            m.resume()
        m.quit(); p.wait(20)
    finally:
        if p.poll() is None:
            p.terminate()
    ok = r['status'] == 1 and st == 1 and got == data
    print('DOS read', track, 'OK' if ok else 'FEHLER', 'write', r['status'], 'read', st, 'equal', got == data)
    sys.exit(not ok)
