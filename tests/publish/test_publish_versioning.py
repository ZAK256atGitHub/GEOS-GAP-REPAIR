"""Version and version tag rules (tools/publish/versioning.py)."""

import pytest

from publish_helpers import REPO_ROOT
from tools.publish import versioning


@pytest.mark.parametrize("text", ["0.95", "1.00", "12.34"])
def test_valid_versions(text) -> None:
    assert versioning.is_valid_version(text)


@pytest.mark.parametrize("text", ["0.9", "0.95.1", "0.95-beta", "v0.95", "", "1.a0", " 0.95"])
def test_invalid_versions(text) -> None:
    assert not versioning.is_valid_version(text)


def test_tag_for_and_tag_check() -> None:
    assert versioning.tag_for("0.95") == "v0.95" and versioning.is_version_tag("v0.95")
    for name in ("0.95", "v1.2", "v0.95-rc1", "test-tag", "refs/tags/v0.95"):
        assert not versioning.is_version_tag(name), name


def test_version_from_texts() -> None:
    assert versioning.version_from_texts("x = 1\nVERSION = 'V0.95'\n") == "0.95"
    with pytest.raises(ValueError):
        versioning.version_from_texts("TEXTE = {}\n")


def test_version_of_this_project_is_valid() -> None:
    text = (REPO_ROOT / "src/texte.py").read_text(encoding="utf-8")
    assert versioning.is_valid_version(versioning.version_from_texts(text))
