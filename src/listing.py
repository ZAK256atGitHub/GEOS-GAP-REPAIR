"""Schreibt das fertige Programm als Assembler-Quelltext fuer 64tass nach asm/ (Aufruf: build.py --asm).

Quelle bleibt der Python-Code. asm6502.Asm merkt sich beim Bauen jeden Befehl und seine Zeile im Python-Code, daraus entstehen
hier Marken, Operanden und die Kommentare. tests/asm_test.py prueft, dass 64tass daraus genau dasselbe PRG macht."""
# Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
import io, tokenize
from functools import lru_cache
from pathlib import Path
import abgleich, asm6502, build, schnelllader
from asm6502 import Ref
from texte import IM_PROGRAMM, TEXTE, VERSION, petscii

FOLDER = Path(__file__).resolve().parents[1] / 'asm'
MAIN = 'geos-gap-repair.asm'
NAMES = dict(aslm='asl', rolm='rol', lsrm='lsr', rorm='ror')
MNEMONICS = set('''adc and asl bcc bcs beq bit bmi bne bpl brk bvc bvs clc cld cli clv cmp cpx cpy dec dex dey eor inc inx iny jmp jsr lda
    ldx ldy lsr nop ora pha php pla plp rol ror rti rts sbc sec sed sei sta stx sty tax tay tsx txa txs tya alr anc arr asr ane dcp
    isb isc jam las lax lds rla rra sax sbx sha shs shx shy slo sre a x y'''.split())
STORES, RMW = {'sta', 'stx', 'sty'}, {'inc', 'dec', 'aslm', 'rolm', 'lsrm', 'rorm'}
IMPLIED = dict(php=3, pha=3, plp=4, pla=4, rts=6)
FIXED = dict(testraw='Seite der Testsektoren im Abgleichmodul', packsrc='Seite des Laufwerkscodes im PRG')
# Namen fuer den Kommentar hinter dem Befehl
CELLS = {getattr(build, n): n for n in ('STAGE', 'SPUR', 'LAGE', 'GUTE', 'CURS', 'VERS', 'TRY', 'CALZ', 'RDERR', 'DIRTY', 'STOPREQ', 'T0',
                                      'DUR', 'LFAIL', 'LSP', 'LSUMS', 'RESULT', 'GOODT', 'WHY', 'KHZ', 'SEL')}
KNOWN = {
    0xFFBA: 'SETLFS', 0xFFBD: 'SETNAM', 0xFFC0: 'OPEN', 0xFFC3: 'CLOSE', 0xFFC6: 'CHKIN', 0xFFC9: 'CHKOUT', 0xFFCC: 'CLRCHN',
    0xFFCF: 'CHRIN', 0xFFD2: 'CHROUT', 0xFFE1: 'STOP', 0xFFE4: 'GETIN', 0xFFE7: 'CLALL', 0xFFF0: 'PLOT', 0xBDCD: 'BASIC: Zahl ausgeben',
    0xD011: 'VIC: Bildschirm', 0xD015: 'VIC: Sprites', 0xD021: 'VIC: Hintergrundfarbe', 0xDD00: 'CIA 2: serielle Leitungen', 0xDD02: 'CIA 2: Richtung Port A',
    0xDD04: 'CIA 2: Timer A', 0xDD05: 'CIA 2: Timer A', 0xDD06: 'CIA 2: Timer B', 0xDD07: 'CIA 2: Timer B',
    0xDD0E: 'CIA 2: Steuerung A', 0xDD0F: 'CIA 2: Steuerung B', 0x1800: 'VIA 1: serielle Leitungen', 0x1C00: 'VIA 2: Laufwerk',
    0x1C01: 'VIA 2: Schreib-/Lesekopf', 0x1C03: 'VIA 2: Richtung Port A', 0x1C0C: 'VIA 2: Lesen/Schreiben'}


@lru_cache(None)
def comments(path):
    """Kommentare einer Python-Datei: Zeile -> (Text, steht allein in der Zeile, Zeile beginnt mit for)"""
    text = Path(path).read_text(encoding='utf-8')
    return {t.start[0]: (t.string.lstrip('#').strip(), t.line.lstrip().startswith('#'), t.line.lstrip().startswith('for '))
            for t in tokenize.generate_tokens(io.StringIO(text).readline) if t.type == tokenize.COMMENT}


def safe(name):
    return name + '_' if name.lower() in MNEMONICS else name


def number(v):
    return f'${v:02x}' if v < 256 else f'${v:04x}'


def line(label='', code='', note=''):
    text = f'{label:<11} {code}' if code or label else ''
    return (f'{text:<43} ; {note}' if note else text).rstrip()


def cycles(name, mode, crosses):
    if mode == 'imp':
        return IMPLIED.get(name, 2)
    if mode == 'rel':
        return '2/4' if crosses else '2/3'
    if name in ('jmp', 'jsr'):
        return {'jmpabs': 3, 'jmpind': 5, 'jsrabs': 6}[name + mode]
    if name in RMW:
        return {'zp': 5, 'abs': 6}[mode]
    if mode in ('absx', 'absy'):
        return 5 if name in STORES else '4/5'
    if mode == 'indy':
        return 6 if name in STORES else '5/6'
    return {'#': 2, 'zp': 3, 'zpx': 4, 'abs': 4}[mode]


def bytelines(raw, label='', note=''):
    out, i = [], 0
    while i < len(raw):
        run = next((k for k in range(i, len(raw)) if raw[k] != raw[i]), len(raw)) - i
        if run > 16:
            out.append(line(label, f'.fill {run}, {number(raw[i])}', note)); i += run
        else:
            out.append(line(label, '.byte ' + ', '.join(number(b) for b in raw[i:i + 16]), note)); i += 16
        label = note = ''
    return out or ([line(label)] if label else [])


def textlines(raw, label, text):
    """Bildschirmtext: Klartext zeilenweise als Kommentar davor"""
    return ['', *(f'; |{t}' for t in text.removesuffix('\n').split('\n')), *bytelines(raw, label)]


class Part:
    """Ein Asm mit eigenem Namensraum."""
    def __init__(self, asm, name, texts=None):
        self.asm, self.name, self.texts = asm, name, texts or {}
        self.known = {n for _, kind, n, _, _ in asm.log if kind == 'label'}
        self.fix = {pos: (kind, val, add) for pos, kind, val, add in asm.fix}


class Writer:
    def __init__(self):
        self.parts = {}

    def part(self, asm, name, texts=None):
        self.parts[id(asm)] = p = Part(asm, name, texts)
        return p

    def symbol(self, p, val, add, inside):
        """Operand als Text; inside: Bereich, dessen Marken im selben Namensraum liegen"""
        a, part = p.asm, ''
        if isinstance(val, str):
            if val not in p.known and val[-3:] in ('_lo', '_hi'):
                base, part = val[:-3], '<' if val.endswith('_lo') else '>'
                if base not in p.known:
                    at = a.labels[base + '_lo'] | a.labels[base + '_hi'] << 8
                    base = next((n for n in p.known if a.labels[n] == at), base)
                val = base
            owner, name = p, val
        elif isinstance(val, Ref) and id(val.owner) in self.parts:
            owner, name, part, add = self.parts[id(val.owner)], val.name, val.part, val.add + add
        else:
            return number(val + add)
        text = safe(name)
        at = owner.asm.labels.get(name)
        if owner is not p or (name in owner.known and not inside[0] <= at - owner.asm.org < inside[1]):
            text = f'{owner.name}.{text}'
        text += f'+{add}' if add > 0 else str(add) if add else ''
        return f'{part}({text})' if part and add else part + text

    def render(self, p, lo=0, hi=None, embed=None, inside=None):
        """Quelltext der Byte lo bis hi. embed: Position -> (Laenge, fertige Zeilen) fuer eingebettete Teile"""
        a, embed = p.asm, embed or {}
        hi = len(a.out) if hi is None else hi
        inside = inside or (lo, hi + 1)
        out, label, hint, seen, last = [], '', '', set(), {}

        def flush():
            nonlocal label, hint
            if label or hint:
                out.append(line(label, '', hint)); label = hint = ''

        def words(end):
            """Adressen ohne Befehl (_ref) von covered bis end"""
            for pos in range(covered, end, 2):
                flush(); _, val, add = p.fix[pos]
                out.append(line('', '.word ' + self.symbol(p, val, add, inside)))

        def remarks(source):
            """Kommentare vor der Zeile ausgeben, den dahinter zurueckgeben"""
            code, no = source
            path, first = code.co_filename, last.get(code, code.co_firstlineno)
            if code not in last and code.co_name == 'c64_program':
                first = no - 1
            last[code] = max(no, first)
            notes = comments(path)
            for n in range(first + 1, no):
                if n in notes and (path, n) not in seen and (notes[n][1] or notes[n][2]):
                    seen.add((path, n)); flush()
                    if notes[n][0].startswith('---') and out and out[-1]:
                        out.append('')
                    out.append('; ' + notes[n][0])
            if no in notes and (path, no) not in seen:
                seen.add((path, no)); return notes[no][0]
            return ''

        def data(start, end, text=''):
            """Daten, darin Adressen (_ref) als .word und eingebettete Teile"""
            nonlocal label
            pos = start
            while pos < end:
                if pos in embed:
                    flush(); size, lines = embed[pos]; out.extend(lines); pos += size; continue
                stop = min([end] + [k for k in embed if pos < k < end])
                out.extend(bytelines(a.out[pos:stop], label, text)); label = text = ''; pos = stop
        covered = lo
        for pos, kind, name, mode, source in a.log:
            if kind == 'label':
                if not lo <= pos <= hi or (pos == hi and hi < len(a.out)):
                    continue
                words(pos); covered = max(covered, pos)
                note = remarks(source)
                flush(); label, hint = safe(name), note
                continue
            size = name if kind == 'data' else {'imp': 1}.get(mode, 3 if mode in ('abs', 'absx', 'absy', 'ind') else 2)
            if pos + size <= lo:                       # steht schon im ersten Teil
                keep = len(out); remarks(source); del out[keep:]
            if pos + size <= lo or pos >= hi or not size:
                continue
            words(pos); covered = pos + size
            note = remarks(source) or hint
            hint = ''
            if kind == 'data':
                if label in p.texts:
                    out.extend(textlines(a.out[pos:pos + size], label, p.texts[label])); label = ''; continue
                data(max(pos, lo), min(pos + size, hi), note); continue
            code, at = NAMES.get(name, name), a.org + pos
            if mode == 'imp':
                crosses = False
            else:
                _, val, add = p.fix[pos + 1]
                arg, crosses = self.symbol(p, val, add, inside), False
                v = a.out[pos + 1] | (a.out[pos + 2] << 8 if size == 3 else 0)
                if mode == 'rel':
                    crosses = at + 2 >> 8 != at + 2 + (v ^ 128) - 128 >> 8
                elif mode not in ('#', 'zp', 'zpx', 'indy') and v < 256 and name not in ('jmp', 'jsr'):
                    arg = '@w ' + arg
                code += ' ' + {'#': '#{}', 'zpx': '{},x', 'absx': '{},x', 'absy': '{},y', 'indy': '({}),y', 'ind': '({})'}.get(mode, '{}').format(arg)
                if not note and size == 3 and arg.startswith('$'):
                    note = KNOWN.get(v) or (CELLS.get(v, '') if a.org >= build.PROG else '')
            if pos < lo or pos + size > hi:            # die Grenze liegt mitten im Befehl
                data(max(pos, lo), min(pos + size, hi), f'Teil von: {code}'); continue
            out.append(line(label, code, f'{at:04x}  {cycles(name, mode, crosses)!s:<3}  {note}'.rstrip())); label = ''
        words(hi)
        flush()
        return out


def head(title, *text):
    return [f'; {title}', ';', f'; GEOS GAP REPAIR {VERSION}', '; AUTOMATISCH ERZEUGT mit "python3 src/build.py --asm", nicht von Hand aendern. Quelle ist src/.',
            '; GENERATED FILE, do not edit. The source is in src/.', '; Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI',
            '; Hinter jedem Befehl: Adresse, Takte, Kommentar.',
            *([';'] if text else []), *(('; ' + t).rstrip() for t in text), '']


def doc(f):
    return [t.strip() for t in f.__doc__.strip().splitlines()]


def scope(name, org, lines):
    return [f'{name} .block', line('', f'.logical {number(org)}'), *lines, line('', '.here'), line('', '.bend')]


def include(name):
    return line('', f'.include "{name}"')


def files():
    """Alle Dateien als Name -> Text, dazu das PRG"""
    asm6502.LINKED.clear()
    prg, info = build.c64_program()
    linked, main = list(asm6502.LINKED), asm6502.LINKED[-1]
    asm6502.LINKED.clear()

    def made(name, module):                    # die Teile in der Reihenfolge, in der sie gebaut wurden
        return [x for x in linked if x.log[0][4][0].co_name == name and Path(x.log[0][4][0].co_filename).stem == module]
    w, out = Writer(), {}
    writes, boots = made('drive_code', 'build'), made('drive_boot', 'build')
    tests, checks = made('_drive_test', 'abgleich'), made('drive_check', 'build')
    (clock,), (loader,), (module,) = made('drive_clock', 'abgleich'), made('drive_code', 'schnelllader'), made('module', 'abgleich')
    assert len(writes) == len(boots) == len(tests) == len(build.ZONES) and main.org == build.PROG
    plain = {n: t for n, t in TEXTE.items() if n in IM_PROGRAMM}
    m, cal = w.part(main, 'prog', plain), w.part(module, 'abgleich')
    ws = [w.part(x, f'schreiben_z{k}') for k, x in enumerate(writes, 1)]
    bs = [w.part(x, f'boot_z{k}') for k, x in enumerate(boots, 1)]
    ts = [w.part(x, f'test_z{k}') for k, x in enumerate(tests, 1)]
    c, l, chk = w.part(clock, 'takt'), w.part(loader, 'lader'), w.part(checks[0], 'pruefung')

    def fill(n):
        return [line('', f'.fill {n}, 0', 'auf volle 32 Byte')] if n else []

    # --- Teile im Laufwerk
    packs = []
    for k, z in enumerate(build.ZONES):
        name, spuren = f'floppy-schreiben-zone{k + 1}.asm', f'Spuren {z.first}-{z.last}, {z.sectors} Sektoren, {z.slot} Takte je Byte'
        size = len(writes[k].out)
        out[name] = head(f'Laufwerk, Zone {k + 1}: Spur schreiben', spuren) + [
            *('; ' + t for t in ['Schreibcode ab $0000:', *doc(build.drive_code)]), '',
            *scope(ws[k].name, 0, w.render(ws[k])), *fill(-size % 32), '',
            *('; ' + t for t in ['Boot-Code:', *doc(build.drive_boot)]), '', *scope(bs[k].name, build.BOOT, w.render(bs[k]))]
        packs += [line(f'zc{k}'), include(name)]
        name, H = f'floppy-abgleich-zone{k + 1}.asm', abgleich.HEAD
        whole = (0, len(tests[k].out) + 1)
        out[name] = head(f'Laufwerk, Zone {k + 1}: Abgleich', spuren, *doc(abgleich.drive_test),
                         f'Die ersten {H} Byte sind in allen Zonen gleich und stehen nur einmal im Programm (floppy-abgleich-kopf.asm),',
                         'hier dienen sie nur den Marken (.virtual).') + [
            f'{ts[k].name} .block', line('', f'.virtual {number(abgleich.CODE)}'), *w.render(ts[k], 0, H, inside=whole), line('', '.endv'),
            line('', f'.logical {number(abgleich.CODE + H)}'), *w.render(ts[k], H, inside=whole), line('', '.here'), line('', '.bend')]
    out['floppy-abgleich-kopf.asm'] = head('Laufwerk: Anfang des Abgleichs, in allen Zonen gleich', *doc(abgleich.drive_test)) + scope(
        'test_kopf', abgleich.CODE, w.render(ts[0], 0, abgleich.HEAD))
    out['floppy-takt.asm'] = head('Laufwerk: Taktmessung', *doc(abgleich.drive_clock)[:1]) + scope(c.name, clock.org, w.render(c))
    out['floppy-schnelllader.asm'] = head('Laufwerk: Schnelllader', *doc(schnelllader)) + scope(l.name, loader.org, w.render(l))
    out['floppy-pruefung.asm'] = head(
        'Laufwerk: Pruefung der Luecken', *doc(build.drive_check), '',
        'Im Programm steckt dieser Code in M-W-Befehlen zu je 32 Byte (Marke chkcmds). Diese Datei wird deshalb nicht eingebunden,',
        'sie dient zum Lesen. Die Zahl der Sektoren (hier 21) setzt der C64 passend zur Zone ein.') + [
        line('', '.cpu "6502i"'), line('', f'* = {number(build.CHECK)}'), '', *w.render(chk)]

    # --- Abgleichmodul
    def at(x, name):
        return x.labels[name] - x.org

    def pad32(name, x, skip=0):
        n = len(x.out) - skip
        return n + -n % 32, [include(name), *fill(-n % 32)]
    embed = {at(module, 'clock'): pad32('floppy-takt.asm', clock), at(module, 'head'): (abgleich.HEAD, [include('floppy-abgleich-kopf.asm')])}
    for k, x in enumerate(tests):
        pos = module.out[at(module, 'tlo') + k] + (module.out[at(module, 'thi') + k] << 8) - module.org
        embed[pos] = pad32(f'floppy-abgleich-zone{k + 1}.asm', x, abgleich.HEAD)
    out['abgleich.asm'] = head('C64: Abgleichmodul', *doc(abgleich), '', *doc(abgleich.module)) + scope(cal.name, module.org, w.render(cal, embed=embed))

    # --- Hauptprogramm
    texts, pos = [line('', f'.logical {number(build.TEXTS)}', 'dorthin kopiert das Programm die Texte')], 0
    for name, t in TEXTE.items():
        if name not in IM_PROGRAMM:
            raw = petscii(name, t); texts += textlines(raw, name, t); pos += len(raw)
    room = 0xFFFA - build.TEXTS
    texts += [line('', f'.fill {room - pos}, 0'), line('', '.word rti_, rti_, rti_', 'NMI, Reset, IRQ, waehrend das KERNAL aus ist'), line('', '.here')]
    raw = b''.join(z['pack'] for z in info['zones'])
    packs = [line('', f'.logical {number(build.PACKS)}', 'Laufwerkscode aller Zonen, liegt spaeter im RAM unter dem I/O-Bereich'),
             *packs, line('', f'.fill {0x1000 - len(raw)}, 0'), line('', '.here')]
    embed = {at(main, 'lcode'): pad32('floppy-schnelllader.asm', loader), build.RAW - main.org: (len(module.out), [include('abgleich.asm')]),
             build.GCRBUF - main.org: (room + 6, texts), build.GCRBUF - main.org + room + 6: (0x1000, packs)}
    placed = m.known | set(TEXTE) | {f'zc{k}' for k in range(len(build.ZONES))}
    fixed = []
    for n, v in main.labels.items():
        if n not in placed and not (n[-3:] in ('_lo', '_hi') and n[:-3] in placed):
            same = isinstance(v, Ref) and v.owner is main
            fixed.append(line('', f'{n} = {safe(v.name) if same else number(v)}', FIXED.get(n, '')))
    stub = prg[:build.PROG - 0x801]
    out[MAIN] = head('C64: Hauptprogramm', 'Uebersetzen mit 64tass: 64tass -C -o geos-gap-repair.prg geos-gap-repair.asm', '',
                     'Die Zeropage-Adressen werden je nach Abschnitt verschieden benutzt, siehe docs/TECHNIK.md.') + [
        line('', '.cpu "6502i"', 'mit dem illegalen Befehl ALR'), line('', '* = $0801'), *bytelines(stub, '', f'10 SYS {build.PROG}'), '',
        'prog .block', *fixed, *w.render(m, embed=embed), line('', '.bend')]
    return {n: '\n'.join(t.rstrip() for t in lines) + '\n' for n, lines in out.items()}, b'\x01\x08' + prg


def write():
    FOLDER.mkdir(exist_ok=True)
    texts, _ = files()
    for old in FOLDER.glob('*.asm'):
        if old.name not in texts:
            old.unlink()
    for name, text in texts.items():
        (FOLDER / name).write_text(text, encoding='utf-8', newline='\n')
