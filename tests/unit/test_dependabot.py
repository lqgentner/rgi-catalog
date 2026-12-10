"""Tests that Dependabot skips exactly the build packages that pyproject.toml pins."""

from __future__ import annotations

import re
import tomllib
from typing import cast

import yaml

from rgi_catalog.paths import REPO


def _exact_pins() -> set[str]:
    project = tomllib.loads((REPO / "pyproject.toml").read_text())["project"]
    pins: set[str] = set()
    for requirement in cast("list[str]", project["dependencies"]):
        match = re.fullmatch(r"([A-Za-z0-9._-]+)==\S+", requirement)
        if match is not None:
            pins.add(match.group(1).lower())
    return pins


def _ignored() -> set[str]:
    config = yaml.safe_load((REPO / ".github" / "dependabot.yml").read_text())
    (uv,) = [u for u in config["updates"] if u["package-ecosystem"] == "uv"]
    return {entry["dependency-name"].lower() for entry in uv["ignore"]}


def test_dependabot_ignores_each_exact_pin() -> None:
    pins = _exact_pins()
    assert pins, "pyproject.toml pins no build package"
    assert _ignored() == pins
