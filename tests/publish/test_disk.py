"""The D64 writer of the build (src/disk.py): readable disk, and the same bytes as c1541 from VICE."""

from __future__ import annotations

import importlib.util
import random
import shutil
import subprocess
from pathlib import Path

import pytest

_SPEC = importlib.util.spec_from_file_location("disk", Path(__file__).resolve().parents[2] / "src" / "disk.py")
assert _SPEC is not None and _SPEC.loader is not None
disk = importlib.util.module_from_spec(_SPEC)
_SPEC.loader.exec_module(disk)

# Block limits, the size of the program, and files that go past the directory track up to a full disk.
SIZES = [1, 253, 254, 255, 508, 27905, 357 * 254, 357 * 254 + 1, 500 * 254 + 7, 664 * 254]


def _program(size: int) -> bytes:
    return random.Random(size).randbytes(size)


@pytest.mark.parametrize("size", SIZES)
def test_file_reads_back(size: int) -> None:
    image, data, seen = disk.d64("geos gap repair", "97", _program(size)), b"", set()
    entry = image[disk.offset(18, 1):][:32]
    track, sector = entry[3], entry[4]
    while track:
        assert (track, sector) not in seen and track != 18
        seen.add((track, sector))
        block = image[disk.offset(track, sector):][:256]
        track, sector = block[0], block[1]
        data += block[2:] if track else block[2:sector + 1]
    assert data == _program(size)
    assert int.from_bytes(entry[30:32], "little") == len(seen)
    bam = image[disk.offset(18, 0):][:256]
    assert sum(bam[4 * t] for t in range(1, 36) if t != 18) == 664 - len(seen)


@pytest.mark.skipif(shutil.which("c1541") is None, reason="c1541 aus VICE fehlt")
@pytest.mark.parametrize("size", SIZES)
def test_same_bytes_as_c1541(size: int, tmp_path: Path) -> None:
    prg, image = tmp_path / "a.prg", tmp_path / "a.d64"
    prg.write_bytes(_program(size))
    subprocess.run(["c1541", "-format", "geos gap repair,97", "d64", str(image), "-attach", str(image),
                    "-write", str(prg), "geos gap repair"], check=True, capture_output=True)
    assert disk.d64("geos gap repair", "97", _program(size)) == image.read_bytes()


def test_too_large() -> None:
    with pytest.raises(ValueError):
        disk.d64("geos gap repair", "97", bytes(664 * 254 + 1))
