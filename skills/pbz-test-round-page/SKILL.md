---
name: pbz-test-round-page
description: Build and publish the interactive in-game test page for a Phantom Blade Zero (PBZModLoader) mod test round, with cases, damage lines and Send to Claude. Use whenever a mod build needs an in-game test round.
license: MIT
---

# PBZ test round page

Each in-game test round is one interactive page: one card per test case, with steps, pass criteria, optional damage measurements, and a results summary the tester sends back. Don't make separate case cards or a colour guide.

## Template

Start from [assets/template.html](assets/template.html). It's a single self-contained HTML file with no build step. Copy it to the round's own file, e.g. `<version>-<feature>/<stage>-roundN-test-page.html`, in the project's working folder. Change only these parts. Each one is marked `EDIT` in the file:

- `<title>`, the `claude:search` meta, `<h1>` and `.sub` (build tag, PR number, what the round checks).
- The rules paragraph. Keep "Never save the game" and the reload recipe. Keep the damage part only when the round measures damage.
- `ROUND`: a new localStorage key for each round, e.g. `my-mod-stage2-r1`, so ticks from an old round never show up in a new one.
- `CASES`: `{id, t, steps:[...], pass:[...], dmg?:[keys]}`. Inline markup: `{i:...}` is an input (blue key-cap), `{l:...}` is a log line to find (green mono), `{n:...}` is a line that must not appear (red, struck through), `{b:...}` is bold. Paths always start at `ProjectPBZ/`. The log is at `ProjectPBZ/PBZModLoader/loader.log`. Steps that measure damage say "write x1" or "write x0.75".
- `SHEET`: `[key, caseId, label, scale]` for each damage measurement. The first line at each scale is that scale's reference (grey badge). A case lists its keys in `dmg`, and those lines show inside the case above Pass / To confirm / Not pass. For a round without damage, use `SHEET = []` and no `dmg` keys. The Damage sheet section then hides itself.
- `STAGE`: `{number, name}` of the feature stage under test. It names the watch-log file the page sends: `feature-stage_<number>-<name>-loader.log`, with every run of spaces or other separators in the name turned into one underscore (e.g. `{number: 3, name: 'Damage scale slider'}` gives `feature-stage_3-Damage_scale_slider-loader.log`).
- `TITLE`: the first line of the results summary (round name, PR, build tag).

Keep everything else as it is:

- 16 px spacing for the header, the description and the first card (the same as between cards).
- Collapsible cards: an arrow at the right of each header, with a status icon to its left (empty = untested, check = pass, ! = to confirm, x = not pass).
- Damage line format: `[X] Dmg Instances ([Y] Hits) = [Z] dmg`. A line that isn't a reference has a "Same as xN reference" button. Only Z is compared: as a % of the x1 reference, and as a match / differs mark against its own reference.
- The Damage sheet is read-only and only mirrors the lines from the cases, with the same case-id badge as the card headers.
- Two boxes at the end: **Notes for the whole round** (goes into the summary) and **watch-log output** (the tester pastes the watch-log window; it is sent as a file).
- Buttons: Send to Claude, Copy results, Copy log, Go to next case, Clear this round.

[examples/](examples/) has a round with damage lines and a round without them.

Check the page headless before you publish it, e.g. with Playwright. Fill a few damage lines, press Same as, mark and collapse a case, press Copy results, take a screenshot, and look at it. There should be no page errors.

## Publish (Claude.ai artifacts)

1. Publish the file as an artifact (`index.html`), with a title like "<Feature> stage N tests" and the icon `checklist`.
2. Declare the comments and assets capabilities, `{"comments": {}, "assets": {}}`, on the new artifact. Send to Claude needs comments; the watch-log file needs assets (without it the page still sends, and says the log was not attached). If an existing page is gaining the button, declare the capability first, then publish.
3. Post one message with the PR or CI link and the page link, and ask for the log lines the round needs.

Without artifacts, give the tester the HTML file. Copy results still works, and they paste the summary back.

## When results arrive

Send to Claude posts the summary as a comment on the page, which wakes the session that owns the page. Read the comment. A comment holds at most 4 KiB, so the pasted log never goes in it: the page uploads it as a text asset and the comment ends with `watch-log file: <name> (asset <id>)`. Read it with the artifact server's read_asset tool and keep it under that name. When the summary itself is too long for a comment, it goes up as `...-results.txt` the same way. Reply to the comment briefly, and carry on in the conversation. If the mod's repository keeps test records, record the round in a new file (e.g. `docs/testing/results/YYYY-MM-DD-<stage>-runN.md`). Never edit an old file.

## Live log (optional)

[assets/watch-log.ps1](assets/watch-log.ps1) shows `loader.log` live, in colour, and follows it when the game recreates it at each start. Tell the tester to put it in `ProjectPBZ\PBZModLoader\` and run `powershell -ExecutionPolicy Bypass -File .\watch-log.ps1 -Mod <mod-folder>`. In a case step, put a command that is meant to be copied in its own `{i:...}` at the end of the step with no full stop after it, so a copied command never carries a stray dot. When Windows says the script "is not digitally signed" (it came from a downloaded zip), `Unblock-File .\watch-log.ps1` once fixes it. Add `-Highlight '<text>'` to mark the lines a case looks for. The colours for the mod's own lines are set in the `$ModRules` table at the top of the script.
