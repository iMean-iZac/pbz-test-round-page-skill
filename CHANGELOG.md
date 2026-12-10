# Changelog

All notable changes to this skill are listed here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow [Semantic Versioning](https://semver.org/).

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
