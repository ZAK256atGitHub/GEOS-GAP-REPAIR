"""The release workflow keeps its promises; adapted from the sister project CMD PartitionScout.

Checked as text, so no YAML package is needed. The publish script itself runs here
against a stand-in for ``gh`` that only writes down its calls.
"""

from __future__ import annotations

import os
import re
import subprocess
import textwrap
from pathlib import Path

import pytest

from publish_helpers import REPO_ROOT
from tools import release_text
from tools.publish import versioning

WORKFLOW = (REPO_ROOT / ".github/workflows/release.yml").read_text(encoding="utf-8")
CHECKS = (REPO_ROOT / ".github/workflows/check.yml").read_text(encoding="utf-8")
HEAD, BODY = WORKFLOW.split("\njobs:\n", 1)
BUILD, PUBLISH = BODY.split("\n  veroeffentlichen:\n", 1)
VERSION = versioning.version_from_texts((REPO_ROOT / "src/texte.py").read_text(encoding="utf-8"))
TAG = versioning.tag_for(VERSION)


def test_starts_only_for_version_tags_or_by_hand() -> None:
    on = HEAD.split("\non:\n", 1)[1].split("\npermissions:", 1)[0]
    assert re.findall(r"^  ([a-z_]+):", on, flags=re.MULTILINE) == ["push", "workflow_dispatch"]
    assert f'tags: ["{versioning.VERSION_TAG_GLOB}"]' in on and "branches" not in on


def test_only_the_publish_job_may_write_and_no_foreign_actions() -> None:
    assert "\npermissions:\n  contents: read\n" in HEAD
    assert "contents: write" in PUBLISH and WORKFLOW.count("contents: write") == 1
    assert "secrets." not in WORKFLOW
    assert all(action.startswith("actions/") for action in re.findall(r"uses:\s*(\S+)", WORKFLOW))


def test_runs_all_checks_before_publishing() -> None:
    for command in re.findall(r"- run: (.+)", CHECKS):
        assert command in BUILD, command
    assert "needs: bauen" in PUBLISH
    assert "if: github.event_name == 'push' || inputs.tag != ''" in PUBLISH


@pytest.mark.parametrize(("state", "expected"), [
    ("", ["view", "create", "edit"]), ("true", ["view", "delete", "create", "edit"]), ("false", ["view"])])
def test_publish_script(state: str, expected: list[str], tmp_path: Path) -> None:
    script = textwrap.dedent(PUBLISH.split("- name: Publish the release\n        run: |\n", 1)[1])
    gh = tmp_path / "gh"
    gh.write_text('#!/bin/sh\necho "$*" >> calls\n'
                  '[ "$2" = view ] && { [ -n "$STATE" ] && echo "$STATE" || exit 1; }\nexit 0\n')
    gh.chmod(0o755)
    env = {**os.environ, "PATH": f"{tmp_path}:{os.environ['PATH']}", "TAG": TAG, "STATE": state}
    subprocess.run(["bash", "-e", "-c", script], cwd=tmp_path, env=env, check=True, capture_output=True)
    calls = (tmp_path / "calls").read_text().splitlines()
    assert [call.split()[1] for call in calls] == expected
    for call in calls:
        if " create " in call:
            assert "--draft --prerelease --verify-tag" in call
            assert call.endswith(f"dist/geos-gap-repair.prg dist/geos-gap-repair-{TAG}.d64")
        if " edit " in call:
            assert call.endswith("--draft=false")


def test_release_text() -> None:
    text = release_text.release_text(TAG)
    assert f"`geos-gap-repair-{TAG}.d64`" in text and f"V{VERSION}" in text
    assert "{version}" not in text and release_text.MARK not in text
    assert "Never use an original disk" in text and "Nimm nie das Original" in text and "KI-Hilfe" in text


def test_release_text_refuses_another_tag() -> None:
    for tag in ("v9.99", VERSION, "", "master"):
        with pytest.raises(ValueError):
            release_text.release_text(tag)
