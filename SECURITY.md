# Security

## Reporting a problem

Please report a security problem privately, not in a public issue: open the repository's
**Security** tab and choose **Report a vulnerability** (GitHub private vulnerability reporting).
Include the skill version (see `CHANGELOG.md`), which file is affected, what you saw and how to
reproduce it.

## What the files can touch

- `assets/template.html` and the examples are pages published as Claude artifacts. They keep a
  round's progress in the browser's localStorage. They only reach outside the page through the
  artifact capabilities they declare: `comments` (Send to Claude posts the results as a comment)
  and `assets` (the pasted watch-log output is uploaded as a text file to the same artifact).
  Both act only when you press Send. The only outside request is the Google Fonts stylesheet.
- `assets/watch-log.ps1` opens `loader.log` read-only (shared, so the game can keep writing it) and
  prints it to the console. It writes no files, changes no settings and uses no network.
- `SKILL.md` is instructions for Claude. It runs nothing by itself.

Never paste anything secret into the watch-log box: what you paste is uploaded with the results.

## Supported versions

Only the latest version gets fixes.
