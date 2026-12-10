# Portolan Conformance

Conformance means passing [rashid](https://github.com/portolan-sdi/rashid),
not claiming to conform, so it runs in CI:

```bash
python3 tests/test_conformance.py
```

That gate fails on any error-severity finding whose rule is not listed below.
The list starts empty and it must never grow without a row here. A known
deviation with an issue number is a debt someone can pay off. A silently
widened allow-list is a false claim about what this catalog conforms to.

## The rashid version floor

The gate needs rashid `>=0.5.2,<0.6.0`. It reads `rashid --version` and fails
outside that range. It also fails when rashid is absent, and prints the install
command. A skip would report a green run for a catalog that no validator read.

The floor is 0.5.2, the release that the rules of the gate were reviewed
against. It bundles the Portolan v0.3.0 profile schema, which the catalog
declares. The same range is in `pyproject.toml`, which installs rashid into the
pixi environment that CI uses.

The upper bound stops an unreviewed 0.6 rule set from changing what this gate
means. Read the new rules before you raise the bounds.

`tests/test_stac_valid.py` checks the STAC schemas and the declared extensions
with `stac-node-validator`. It also fails when its tool is absent. The pixi
task `install-validator` installs version 2.0.0 into the pixi environment. The
`gates` task runs it before the gates.

## Accepted deviations

None.

<!--
When you accept one, add a row and a section explaining it, like this:

| Rule | Where | Why accepted | Tracking |
|---|---|---|---|
| PTL-VIZ-001 | all thumbnails | WebP is not yet permitted; the size saving is 4x | portolan-spec#121 |

Then add the rule id to ACCEPTED in tests/test_conformance.py. Both, or
neither.
-->

## Known warnings

Warnings do not fail the gate. These are the ones that `rashid check --data`
reports on the preview tree, and why they stay.

- **PTL-DAT-005 on each collection's `pmtiles` asset.** Every collection of
  a version draws from one archive, `v7.0/rgi7.0.pmtiles`. Its bounds cover
  every layer, and the regions reach ±180° and the Antarctic. A collection's
  own extent is smaller, so the two bounding boxes differ. One archive per
  collection would remove the warning and repeat the shared layers in each.
