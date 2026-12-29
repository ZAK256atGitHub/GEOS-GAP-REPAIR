"""Release text for GitHub: ``python3 tools/release_text.py v0.97`` prints it for that tag.

Used by .github/workflows/release.yml. Stops with an error if the tag does not
match ``VERSION`` in src/texte.py, so a release never carries the wrong number.
Created with the help of AI (Claude Opus 5.6 by Anthropic).
"""

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from tools.publish import versioning  # noqa: E402

MARK = "<!-- RELEASE -->\n"


def release_text(tag: str) -> str:
    version = versioning.version_from_texts((ROOT / "src/texte.py").read_text(encoding="utf-8"))
    if not versioning.is_valid_version(version) or tag != versioning.tag_for(version):
        raise ValueError(f"Tag {tag} passt nicht zu VERSION in src/texte.py (V{version}).")
    _, mark, text = (ROOT / "docs/RELEASE.md").read_text(encoding="utf-8").partition(MARK)
    if not mark or not text.strip():
        raise ValueError("docs/RELEASE.md: Text unter der Markierung fehlt.")
    return text.replace("{version}", version)


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Aufruf: python3 tools/release_text.py v0.97")
    try:
        sys.stdout.write(release_text(sys.argv[1]))
    except ValueError as error:
        sys.exit(f"Fehler: {error}")
