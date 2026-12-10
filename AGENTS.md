# rgi-catalog agent notes

## This repository

An unofficial, cloud-native mirror of the Randolph Glacier Inventory (RGI),
built as a git-backed Portolan catalog from `portolan-catalog-template`. It is
not endorsed by the RGI Consortium. `docs/DESIGN.md` records the measured
decisions behind the build.

### The publish boundary

`catalog/` is the published catalog. Everything in it is published, and
nothing outside it ever is. Do not move a file into `catalog/` to make it
publish, and do not add a path outside `publish_dir` to `tools/publish.py`.
The boundary is the only thing standing between a scratch file and a public
bucket, and it holds because it is structural rather than a list of
exclusions.

### Data never enters git

Never commit a GeoParquet, COG, PMTiles, Zarr, or COPC file. If a gate needs
bytes to check, generate them in CI. Git keeps every version of a binary
forever and deleting it later reclaims nothing.

### The conformance allow-list

`ACCEPTED` in `tests/test_conformance.py` starts empty. Never add an entry
without a matching row in `docs/conformance.md` giving the rule, where it
reports, why it is accepted, and the issue tracking its removal.

### Published agent guides

Every claim in a `catalog/**/AGENTS.md` is either quoted from a source or
measured from the data. An invented join key or column name produces a
confident wrong answer that nothing downstream catches.

### The links back to this repository

The root catalog, the version catalogs and the collections each have a `vcs`
link and an `issues` link. The
render builds both from `repository` in `metadata/catalog.yaml`. The Portolan
spec recommends these two links for a git-backed catalog. See
[git-backed catalogs](https://github.com/portolan-sdi/portolan-spec/blob/main/specs/best-practices/git-backed-catalogs.md),
which merged in August 2026.

Keep both hrefs absolute. The repository is outside the published catalog.
A relative href resolves against the public base URL.

## Working in this repository

### Commands

`uv run` runs each Python command in the project environment.
`scripts/check.sh` calls `uv run` itself.

```bash
uv sync                                              # create the environment
scripts/check.sh                                     # lint, typecheck, unit tests, catalog gates
scripts/prose_check.sh                               # the Vale prose check of CI, on committed files
uv run python -m rgi_catalog download --version 7.0
uv run python -m rgi_catalog convert --version 7.0
uv run python -m rgi_catalog tiles --version 7.0
uv run python -m rgi_catalog render --version 7.0
uv run python scripts/check_label_placement.py      # each label line whole and placed once, after tiles
uv run python -m rgi_catalog columns --version 7.0   # column text that differs from RGI's
uv run python -m rgi_catalog preview --version 7.0
```

### Before a pull request

Run `scripts/check.sh` and `scripts/prose_check.sh` before you open or update a pull
request. Both must pass.

After a change, ask a new agent for a read-only review. Give it the diff and
the intended behavior, not your conclusions. Ask for bugs, gaps in the tests
and ways to make the code simpler. Fix the findings, then ask a new agent to
review the fixes.

`scripts/prose_check.sh` runs the "prose / vale" job of CI on this machine. Vale
checks the Markdown files against the org rules in portolan-sdi/portolan-ops.
The job fails when the branch adds a Vale error that `origin/main` does not
have. The check reads committed files only. To check uncommitted changes,
run `scripts/prose_check.sh origin/main $(git stash create)`. To compare with another
base branch, run `scripts/prose_check.sh <base>`.

A pull request that changes `catalog/` adds an entry to the "Unreleased"
section of `CHANGELOG.md`. If the section does not exist, add it above the
newest revision, with the line "These changes are in `catalog/` on `main`
and are not yet published." The next mirror revision gives the section its
revision name and date.

Write each changelog entry for a data user who reads fast and knows little
about the build. In two to four sentences, say what changes for that user
and whether the GeoParquet files change. Leave out flags, counts and the
steps of the maintainers.

### Docs and comments

Code comments and `docs/DESIGN.md` describe the current state of the build.
Give the reason for each setting and the current measurements. Do not
describe what an earlier version of the build or of a tool did. Do not
compare with an earlier output, and do not record who decided or when. Git
keeps the history. Put before-and-after numbers in the pull request body.

Leave out measurements of the tiler's output, such as tile sizes and the
feature counts of a band. Each tylertoo upgrade changes them, and the build
checks the counts. Counts that come from RGI's data and the build's own rules
can stay.

State what the build does. Do not write a sentence that denies something a
reader would not assume, such as "An override uses no source outside RGI".

### The render rule

`render` generates `catalog/`. Do not edit a file in `catalog/` by hand. Edit
`metadata/`, then run `uv run python -m rgi_catalog render --version 7.0`.
A unit test fails when `catalog/` differs from a fresh render.

### The data policy

Restructuring is allowed, and fixing documented upstream errors is allowed.
Values never change otherwise. `docs/PROVENANCE.md` lists each fix. A
cleaned `display_name` is allowed because `rgi_id` stays authoritative. Never
alter or re-mint an `rgi_id`.

### Publishing

Publish with `tools/upload_data.py` (the data in `staging/`) and then
`tools/publish.py` (the catalog documents). Run both without `--confirm`
first. Never use `portolan push`.

### A mirror revision

A fix to the conversion or the catalog overwrites the files at the same paths.
Each fix is a mirror revision, named `7.0-r1`, then `7.0-r2`, then `7.0-r3`.

1. Bump the revision in `metadata/catalog.yaml`. `convert` writes it into
   the footer of each Parquet file, so bump it before the rebuild.
2. Rebuild: `download`, `convert`, `tiles`.
3. Run `render`, then `scripts/check.sh`.
4. Upload the data, then publish the catalog.
5. In `CHANGELOG.md`, replace the "Unreleased" heading with the revision
   name and date.
6. Tag the commit with the revision name.
