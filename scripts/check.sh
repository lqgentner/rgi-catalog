#!/usr/bin/env bash
# Run the checks of CI: lint, typecheck, unit tests and the catalog gates.
#
# Usage: scripts/check.sh
#
# uv runs each tool in the project environment and fails when uv.lock does
# not match pyproject.toml.
set -euo pipefail

cd "$(dirname "$0")/.."
export UV_LOCKED=1

uv run ruff check
uv run ruff format --check
# The gate scripts and publish tools come from portolan-catalog-template and
# keep its style, so the next sync stays a plain copy. They get the pyflakes
# rules alone, as in the CI of the template.
uv run ruff check --isolated --select F tools tests
uv run pyrefly check
uv run pytest

# The STAC gate runs stac-node-validator. npm installs it into .venv, and
# only when version 2.0.0 is absent. The pin covers the validator alone. npm
# resolves the ranges of its dependencies on each install.
if ! uv run stac-node-validator --version 2>/dev/null | grep -qxF 2.0.0; then
  uv run npm install --global --prefix "$PWD/.venv" stac-node-validator@2.0.0
fi

# The data lives in staging/, not beside catalog/, so the link gate exempts
# data hrefs. The preview tree checks them with the data present.
CI_LIGHT=1 uv run python tests/run_all.py
