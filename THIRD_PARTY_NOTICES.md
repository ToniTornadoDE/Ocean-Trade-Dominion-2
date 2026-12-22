# Third-Party Notices

Ocean Trade Dominion is released under the MIT license (`LICENSE`). It contains or
derives from the third-party material listed below. Each entry names its source and
license. Add an entry here for every new third-party file or dependency.

## Claude Code Game Studios

- **Source:** https://github.com/Donchitos/Claude-Code-Game-Studios
- **Used in:** `.claude/`, `docs/`, `studio-tests/`, `README.md`, `CHANGELOG.md`,
  `UPGRADING.md`, `CONTRIBUTING.md`, `SECURITY.md`, `.github/` (project template)
- **License:** MIT, Copyright (c) 2026 Donchitos. Full text in `LICENSE`.

## gdUnit4 6.2.3

- **Source:** https://github.com/MikeSchulze/gdUnit4
- **Used in:** `addons/gdUnit4/` (test framework, development only)
- **License:** MIT, Copyright (c) 2023 Mike Schulze. Full text in
  `addons/gdUnit4/LICENSE`.

## Godot Engine web shell 4.7.2

- **Source:** `godot.html` from the official Godot 4.7.2 web export templates,
  https://godotengine.org
- **Used in:** `web/shell.html` (modified; changes listed in the file header)
- **License:** MIT, Copyright (c) 2014-present Godot Engine contributors,
  Copyright (c) 2007-2014 Juan Linietsky, Ariel Manzur.
  https://godotengine.org/license

The Godot Engine itself is not part of this repository. Any exported build must
include the Godot license and its third-party notices
(https://docs.godotengine.org/en/stable/about/complying_with_licenses.html).

## Unicode Character Database 15.1.0

- **Source:** https://www.unicode.org/Public/15.1.0/ (read through Python's
  `unicodedata` module by `tools/unicode/tabellen_erzeugen.py`)
- **Used in:** `assets/data/text/unicode_namen.json`,
  `tests/unit/identitaet/unicode_namen_referenz.json` (derived tables)
- **License:** Unicode License v3, Copyright (c) 1991-2023 Unicode, Inc.
  https://www.unicode.org/license.txt

## Playwright

- **Source:** https://github.com/microsoft/playwright
- **Used in:** `tools/web/tipplauf/` (development only; the package is not part of this
  repository or of any build)
- **License:** Apache-2.0, Copyright (c) Microsoft Corporation.
  https://github.com/microsoft/playwright/blob/main/LICENSE
