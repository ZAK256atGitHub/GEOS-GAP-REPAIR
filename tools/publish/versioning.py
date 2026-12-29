"""Version and version tag rules shared by publish and release (Spec 038, research R7, R12, R13).

``src/texte.py`` is the one source of the version; the tag is ``v`` plus the
version. The workflow filters tags with a glob (``VERSION_TAG_GLOB``), the
pre-push guard and the release command with the regular expression; a test
keeps both in step.
"""

from __future__ import annotations

import re

VERSION_PATTERN = re.compile(r"^(\d+)\.(\d\d)$")
VERSION_TAG_PATTERN = re.compile(r"^v(\d+)\.(\d\d)$")
# GitHub Actions filter pattern for the same tags (release.yml, on.push.tags).
VERSION_TAG_GLOB = "v[0-9]+.[0-9][0-9]"
TAG_PREFIX = "refs/tags/"


def is_valid_version(text: str) -> bool:
    """True for MAJOR.MINOR with two digits behind the dot (they become the disk ID)."""
    return VERSION_PATTERN.match(text) is not None


def is_version_tag(name: str) -> bool:
    """True for a tag name like ``v0.95`` (without ``refs/tags/``)."""
    return VERSION_TAG_PATTERN.match(name) is not None


def tag_for(version: str) -> str:
    return f"v{version}"


def version_from_texts(text: str) -> str:
    """``VERSION = 'V0.95'`` of src/texte.py given as text, without the V."""
    match = re.search(r"^VERSION = 'V([^']*)'$", text, re.MULTILINE)
    if match is None:
        raise ValueError("In src/texte.py fehlt VERSION = 'V…'.")
    return match.group(1)
