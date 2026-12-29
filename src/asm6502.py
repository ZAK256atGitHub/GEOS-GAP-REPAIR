"""Tiny 6502 assembler: a.lda('#', 5), a.sta('abs', 0x1800), a.bne('label').
For the readable output (listing.py) it also notes what was assembled and from which source line; this never changes the code."""
# Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
import sys

IMP = dict(nop=0xEA, clv=0xB8, sei=0x78, cli=0x58, clc=0x18, sec=0x38, dex=0xCA, dey=0x88, inx=0xE8,
           iny=0xC8, tax=0xAA, tay=0xA8, txa=0x8A, tya=0x98, txs=0x9A, tsx=0xBA, php=0x08, plp=0x28, pha=0x48, pla=0x68, rts=0x60,
           asl=0x0A, lsr=0x4A, rol=0x2A, ror=0x6A)
BRA = dict(bpl=0x10, bmi=0x30, bvc=0x50, bvs=0x70, bcc=0x90, bcs=0xB0, bne=0xD0, beq=0xF0)
OPS = {
    'lda': {'#': 0xA9, 'zp': 0xA5, 'abs': 0xAD, 'absx': 0xBD, 'absy': 0xB9, 'indy': 0xB1, 'zpx': 0xB5},
    'ldx': {'#': 0xA2, 'zp': 0xA6, 'abs': 0xAE, 'absy': 0xBE}, 'ldy': {'#': 0xA0, 'zp': 0xA4, 'abs': 0xAC, 'absx': 0xBC},
    'sta': {'zp': 0x85, 'abs': 0x8D, 'absx': 0x9D, 'absy': 0x99, 'indy': 0x91},
    'stx': {'zp': 0x86, 'abs': 0x8E}, 'sty': {'zp': 0x84, 'abs': 0x8C},
    'ora': {'#': 0x09, 'zp': 0x05, 'abs': 0x0D, 'indy': 0x11}, 'and': {'#': 0x29, 'zp': 0x25, 'abs': 0x2D},
    'alr': {'#': 0x4B},                        # illegal, stabil: AND #, dann LSR
    'eor': {'#': 0x49, 'zp': 0x45, 'abs': 0x4D, 'indy': 0x51}, 'adc': {'#': 0x69, 'zp': 0x65, 'abs': 0x6D, 'absx': 0x7D},
    'sbc': {'#': 0xE9, 'zp': 0xE5, 'abs': 0xED, 'absx': 0xFD},
    'cmp': {'indy': 0xD1, '#': 0xC9, 'zp': 0xC5, 'abs': 0xCD, 'absx': 0xDD}, 'cpx': {'#': 0xE0, 'zp': 0xE4, 'abs': 0xEC},
    'cpy': {'#': 0xC0, 'abs': 0xCC}, 'inc': {'zp': 0xE6, 'abs': 0xEE}, 'dec': {'zp': 0xC6, 'abs': 0xCE},
    'bit': {'zp': 0x24, 'abs': 0x2C}, 'aslm': {'zp': 0x06}, 'rolm': {'zp': 0x26}, 'lsrm': {'zp': 0x46, 'abs': 0x4E}, 'rorm': {'zp': 0x66},
    'jmp': {'abs': 0x4C, 'ind': 0x6C}, 'jsr': {'abs': 0x20},
}


class Ref(int):
    """Address of a label. Used as a number elsewhere it still knows its name, also after & 255, >> 8 and + n."""
    def __new__(cls, value, owner=None, name='', part='', add=0):
        ref = super().__new__(cls, value)
        ref.owner, ref.name, ref.part, ref.add = owner, name, part, add
        return ref

    def __reduce__(self):
        return int, (int(self),)

    def __and__(self, n):
        v = int(self) & n
        return Ref(v, self.owner, self.name, '<', self.add) if n == 255 and not self.part else v

    def __rshift__(self, n):
        v = int(self) >> n
        return Ref(v, self.owner, self.name, '>', self.add) if n == 8 and not self.part else v

    def __add__(self, n):
        v = int(self) + int(n)
        return v if self.part else Ref(v, self.owner, self.name, '', self.add + int(n))


LINKED = []                                    # every finished Asm in order, for listing.py


def caller():
    """Function and line that emit the current byte; helpers inside a function count as the line that calls them."""
    f = sys._getframe(2)
    while f.f_code.co_filename == __file__ or '<locals>' in f.f_code.co_qualname:
        f = f.f_back
    return f.f_code, f.f_lineno


class Asm:
    def __init__(self, org):
        self.org, self.out, self.labels, self.fix = org, bytearray(), {}, []
        self.log = []                          # (position, 'op'/'data'/'label', name, mode, source)

    @property
    def pc(self):
        return self.org + len(self.out)

    def label(self, name):
        assert name not in self.labels, name
        self.labels[name] = Ref(self.pc, self, name)
        self.log.append((len(self.out), 'label', name, None, caller()))

    def data(self, raw):
        raw = bytes(raw)
        self.log.append((len(self.out), 'data', len(raw), None, caller()))
        self.out += raw

    def _ref(self, kind, val, add=0):
        self.fix.append((len(self.out), kind, val, add))
        self.out += b'\0' * (2 if kind == 'abs' else 1)

    def __getattr__(self, name):
        name = name.rstrip('_')
        if name in IMP:
            def implied():
                self.log.append((len(self.out), 'op', name, 'imp', caller()))
                self.out.append(IMP[name])
            return implied
        if name in BRA:
            def branch(target):
                self.log.append((len(self.out), 'op', name, 'rel', caller()))
                self.out.append(BRA[name])
                self._ref('rel', target)
            return branch
        if name in OPS:
            def op(mode, val, add=0):
                self.log.append((len(self.out), 'op', name, mode, caller()))
                self.out.append(OPS[name][mode])
                self._ref('abs' if mode in ('abs', 'absx', 'absy', 'ind') else 'byte', val, add)
            return op
        raise AttributeError(name)

    def pad(self, cycles):
        """Burn cycles without touching registers (flags N/V/Z may change)."""
        assert cycles != 1 and cycles >= 0, cycles
        if cycles % 2:
            self.bit('zp', 0x24)
            cycles -= 3
        for _ in range(cycles // 2):
            self.nop()

    def link(self):
        for pos, kind, val, add in self.fix:
            v = (self.labels[val] if isinstance(val, str) else val) + add
            if kind == 'rel':
                d = v - (self.org + pos + 1)
                assert -128 <= d <= 127, (val, d)
                self.out[pos] = d & 255
            elif kind == 'byte':
                assert 0 <= v <= 255, (val, v)
                self.out[pos] = v
            else:
                self.out[pos:pos + 2] = v.to_bytes(2, 'little')
        LINKED.append(self)
        return bytes(self.out)
