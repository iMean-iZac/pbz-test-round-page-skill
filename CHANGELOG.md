# Changelog

All notable changes to this skill are listed here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/).

## [1.2.1] - 2026-12-10

### Fixed

- `watch-log.ps1`: `-Mod` ignores stray quotes, dots and spaces around the name (a name copied from a sentence like `-Mod my-mod.` matched no line, so no mod colours showed). When no folder of that name exists in `mods\`, a yellow warning lists the folders that do.

### Changed

- `watch-log.ps1`, README: how to run a script Windows calls "not digitally signed" (`Unblock-File .\watch-log.ps1`).
- SKILL.md: commands meant to be copied go in their own `{i:...}` with no full stop after them.

## [1.2.0] - 2026-12-10

### Added

- Releases now carry `pbz-dev-tools-<version>.zip` and its `SHA256SUMS`. The zip holds `ProjectPBZ/PBZModLoader/watch-log.ps1`, so it extracts straight into the game folder. Mod repositories can pin a release by tag and hash and add the tools to their dev builds.
- CI: syntax checks for the pages' scripts and for `watch-log.ps1` (PowerShell's own parser), a version check, and the dev tools zip as a run artifact.
- Dependabot updates for the GitHub Actions used by the workflows.

## [1.1.0] - 2026-12-10

### Added

- `template.html`: a **Notes for the whole round** box, included in the summary.
- `template.html`: a **watch-log output** box. Send to Claude uploads the pasted log as a text file (assets capability) named `feature-stage_<number>-<name>-loader.log` from the new `STAGE` round field, and names it in the comment. A **Copy log** button is the fallback.
- When the summary is over the 4 KiB comment limit, it is uploaded as `...-results.txt` and the comment points to it.

## [1.0.1] - 2026-12-10

### Added

- `watch-log.ps1`: example `$ModRules` entry that colours Weapon Art probe lines (`art[...]`, `art diff`) dark cyan.

## [1.0.0] - 2026-12-10

### Added

- `pbz-test-round-page` skill: SKILL.md with the round page rules, publish steps and results handling.
- `assets/template.html`: the interactive test page (collapsible cases with status icons, damage lines with "Same as reference", read-only damage sheet, Send to Claude, Copy results). The Damage sheet hides itself when a round has no damage lines.
- `assets/watch-log.ps1`: live colour viewer for `loader.log`, with `-Mod`, `-OnlyMod`, `-Tail`, `-Highlight` and an editable `$ModRules` table.
- `examples/`: a round with damage lines and a round without them.
- Claude Code plugin marketplace manifest.
