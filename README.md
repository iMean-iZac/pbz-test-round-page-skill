# PBZ test round page skill

A [Claude skill](https://docs.claude.com/en/docs/agents-and-tools/agent-skills/overview) and HTML template for interactive in-game test checklists for Phantom Blade Zero mods. You get pass/fail for each case, damage measurements, and one-click results back to Claude.

I made it while testing my PBZModLoader mod, [Prologue Sanguine Replaces Wooden](https://github.com/iMean-iZac/prologue-sanguine-replaces-wooden). Each build got a test round, and every round turned into the same page. This skill teaches Claude to build that page for any mod.

![A test round page: header with progress, collapsed passed cases, and a case with damage lines](docs/screenshot.png)

## What the page does

- **One card per test case.** Each card has its steps and its "Pass if" checks side by side. Inputs show as blue key caps, log lines to find in green, and lines that must not appear in red, struck through.
- **Pass / To confirm / Not pass** buttons and a notes box on each case. Cards collapse and show a status icon. The header has a progress strip.
- **Damage lines** in the form `[X] Dmg Instances ([Y] Hits) = [Z] dmg`, inside the cases that measure damage. The first line at each scale is the reference. Every other line shows its % of the x1 reference and whether it matches its own reference. A "Same as reference" button copies the reference values. A read-only Damage sheet gathers all the lines at the bottom.
- **Send to Claude** posts the results summary as a comment on the published Claude artifact, and that wakes the conversation. **Copy results** works anywhere.
- Progress is saved in the browser (localStorage), under a key for each round.
- Light and dark mode. The page is one self-contained HTML file with no build step. It loads its fonts from Google Fonts and falls back to system fonts when offline.

## Contents

```
skills/pbz-test-round-page/
├── SKILL.md                 instructions Claude follows
├── assets/
│   ├── template.html        the page; edit only the parts marked EDIT
│   └── watch-log.ps1        live colour viewer for loader.log (optional)
└── examples/
    ├── damage-round.html    a round with damage lines
    └── no-damage-round.html a round without them
.claude-plugin/marketplace.json  lets Claude Code install it as a plugin
scripts/                         CI checks and the dev tools packaging
```

## Dev tools zip

Each [release](https://github.com/iMean-iZac/pbz-test-round-page-skill/releases) has `pbz-dev-tools-<version>.zip`, laid out as `ProjectPBZ/PBZModLoader/watch-log.ps1`. Extract it into the folder that holds `ProjectPBZ`, then run the script from `ProjectPBZ\PBZModLoader\`. `SHA256SUMS` next to it has the zip's hash, so a mod repository's CI can download a pinned release and check it before adding the tools to its dev builds (never to its release zip). No token is needed: release assets of a public repository download anonymously.

## Install

**Claude apps (claude.ai, desktop):** download the `skills/pbz-test-round-page` folder as a ZIP and upload it in the Skills section of Claude's settings.

**Claude Code, as a plugin:**

```
/plugin marketplace add iMean-iZac/pbz-test-round-page-skill
/plugin install pbz-test-round-page@pbz-test-round-page-skill
```

**Claude Code, by hand:** copy `skills/pbz-test-round-page/` into `~/.claude/skills/` (for all your projects) or into `.claude/skills/` in your mod's repository.

Then ask something like "make the test page for this build". Claude uses the skill whenever a mod build needs an in-game test round.

## Using the template without Claude

Open `assets/template.html` in a text editor and change the `EDIT` parts:

| Part | What to put |
| --- | --- |
| `<title>`, `<h1>`, `.sub` | Round name, build tag, what the round checks |
| Rules paragraph | Keep "Never save the game" and the reload recipe |
| `ROUND` | A new localStorage key for each round |
| `CASES` | `{id, t, steps, pass, dmg?}`. Markup: `{i:input}`, `{l:log line}`, `{n:must not appear}`, `{b:bold}` |
| `SHEET` | `[key, caseId, label, scale]` for each damage line, or `[]` for no damage |
| `TITLE` | First line of the results summary |

Without a Claude artifact, the Send to Claude button stays disabled. Use Copy results and paste the summary wherever you need it.

## Live log viewer

`assets/watch-log.ps1` shows `ProjectPBZ/PBZModLoader/loader.log` live, in colour. It follows the file when the game recreates it at each start. Put it next to `loader.log` and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\watch-log.ps1 -Mod my-mod
```

If Windows refuses to run `.\watch-log.ps1` because it "is not digitally signed", the file still carries the internet mark from the downloaded zip. Run `Unblock-File .\watch-log.ps1` once, or keep using the `-ExecutionPolicy Bypass` command above.

Options: `-OnlyMod` hides other mods, `-Tail 0` shows only new lines, and `-Highlight 'text','other text'` marks words. To colour your mod's own lines, edit the `$ModRules` table at the top of the script. The rules already there are a worked example from my mod.

## Requirements

- A PBZModLoader mod to test. The page and the script assume the loader's `ProjectPBZ/PBZModLoader/` layout and log format.
- For Send to Claude: a published Claude artifact with the comments capability. The skill covers this.
- For the log viewer: Windows PowerShell 5.1 or PowerShell 7.

## Credits and licence

[MIT](LICENSE). The skill, template and script were written with Claude.

Not affiliated with S-GAME, Phantom Blade Zero, Anthropic, or the PBZModLoader and Mods Menu authors. Phantom Blade Zero is a trademark of its owner.
