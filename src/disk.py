"""Disketten-Image (D64) mit einem einzigen Programm schreiben, Byte fuer Byte wie c1541 aus VICE.

So braucht der Bau kein VICE und laeuft auch auf GitHub. tests/publish/test_disk.py vergleicht mit c1541."""
# Mit KI-Hilfe entstanden (Claude Opus 5.6 von Anthropic) / created with the help of AI
TRACKS, DIRTRACK, INTERLEAVE = 35, 18, 10


def sectors(track):
    return 21 if track < 18 else 19 if track < 25 else 18 if track < 31 else 17


def offset(track, sector):
    return 256 * (sum(map(sectors, range(1, track))) + sector)


def chain(count):
    """Sektoren in der Reihenfolge, in der die 1541 eine Datei ablegt: von Spur 17 nach aussen, dann ab 19 nach innen."""
    result, sector = [], 0
    for track in [*range(DIRTRACK - 1, 0, -1), *range(DIRTRACK + 1, TRACKS + 1)]:
        if track == DIRTRACK + 1:                  # neue Seite des Verzeichnisses: von vorn zaehlen
            sector = INTERLEAVE
        n = sectors(track)
        free = set(range(n))
        while free and len(result) < count:
            if sector >= n:
                sector -= n
                if sector:
                    sector -= 1
            while sector not in free:
                sector = (sector + 1) % n
            free.remove(sector)
            result.append((track, sector))
            sector += INTERLEAVE
    if len(result) < count:
        raise ValueError(f'Programm zu gross fuer eine Diskette: {count} Bloecke')
    return result


def d64(name, disk_id, prg):
    """Image mit dem Programm ``prg`` (samt Ladeadresse); Diskette und Datei heissen ``name``."""
    title = name.upper().encode('ascii')
    if not 0 < len(title) <= 16 or len(disk_id) != 2 or not prg:
        raise ValueError('Name 1 bis 16 Zeichen, ID 2 Zeichen, Programm nicht leer')
    image = bytearray(offset(TRACKS + 1, 0))
    blocks = [prg[i:i + 254] for i in range(0, len(prg), 254)]
    places = chain(len(blocks))
    rest = bytes(254)                          # hinter dem Dateiende bleibt wie bei der 1541 der vorige Block stehen
    for i, (block, place) in enumerate(zip(blocks, places)):
        link = bytes(places[i + 1]) if i + 1 < len(blocks) else bytes([0, len(block) + 1])
        o = offset(*place)
        rest = block + rest[len(block):]
        image[o:o + 256] = link + rest
    used = {*places, (DIRTRACK, 0), (DIRTRACK, 1)}
    bam = bytearray([DIRTRACK, 1, 0x41, 0])
    for track in range(1, TRACKS + 1):
        free = [s for s in range(sectors(track)) if (track, s) not in used]
        bam += bytes([len(free)]) + sum(1 << s for s in free).to_bytes(3, 'little')
    bam += title.ljust(18, b'\xa0') + disk_id.upper().encode('ascii') + b'\xa02A' + b'\xa0' * 4
    o = offset(DIRTRACK, 0)
    image[o:o + len(bam)] = bam
    entry = bytes([0, 0xFF, 0x82, *places[0]]) + title.ljust(16, b'\xa0') + bytes(9) + len(blocks).to_bytes(2, 'little')
    o = offset(DIRTRACK, 1)
    image[o:o + len(entry)] = entry
    return bytes(image)
