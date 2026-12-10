<#
.SYNOPSIS
    Shows PBZModLoader's loader.log live, in colour. Follows the file when the game recreates it.

.DESCRIPTION
    Put this file in ProjectPBZ\PBZModLoader\ (next to loader.log) and run, from that folder:

        powershell -ExecutionPolicy Bypass -File .\watch-log.ps1 -Mod my-mod

    If Windows refuses to run it because it "is not digitally signed" (a file extracted from a downloaded
    zip carries an internet mark), run this once in the same folder:  Unblock-File .\watch-log.ps1
    The -ExecutionPolicy Bypass command above works either way.

    -Mod is your mod's folder name under ProjectPBZ\PBZModLoader\mods\. Leave the window open while
    you play. New lines appear within half a second. When the game starts again and recreates
    loader.log, a "new log" bar is printed and the new file is followed. The file is opened read-only
    and shared, so the loader can keep writing and recreating it. Press Ctrl+C to stop.

    Colours (loading checks have a background, mod lines a text colour):
      black on gray          loader and Mods Menu: ready, runtime ready, hot reload published, reload complete
      white on dark blue     your mod starting and stopping: started (v...), stopped after N tick(s)
      white on dark magenta  your mod's Mods Menu entry: settings: registered, entry removed
      white on dark red      a loading problem: failed=1 or more, reload blocked, using defaults, Mods Menu issue
      black on dark yellow   the "new log" bar after a game restart
      yellow                 [WARN]
      red                    [ERROR]
      (your $ModRules)       your mod's own line categories, see the table below
      dark grey              everything else, and other mods (hidden with -OnlyMod)

.PARAMETER Mod
    Your mod's folder name, as it appears in loader.log lines ("[PBZMOD] <name> ..."). Without it,
    no line counts as a mod line: you still get the loader colours, warnings and errors.
    Stray quotes, dots or spaces around the name are removed. If no folder of that name exists in
    mods\, a yellow warning lists the folders that do.

.PARAMETER Path
    The log to follow. Default: loader.log next to this script.

.PARAMETER OnlyMod
    Show only your mod's lines, plus every loading check (the lines with a background) and errors.

.PARAMETER Tail
    How many existing lines to show at the start. Default 40. Use 0 to show only new lines.

.PARAMETER Highlight
    Extra words to mark with a black-on-yellow background, for example -Highlight 'DamageScale=0.75','reload complete'.

.LINK
    https://github.com/iMean-iZac/pbz-test-round-page-skill
#>
param(
    [string]$Mod = '',
    [string]$Path = (Join-Path $PSScriptRoot 'loader.log'),
    [switch]$OnlyMod,
    [int]$Tail = 40,
    [string[]]$Highlight = @()
)

# Your mod's own line categories: a regex and a console colour each. The first match wins.
# Edit these to match what your mod logs. The rules below are a worked example from a
# moveset-swap mod: they colour its Weapon Art probe, damage scale, settings, swap, look and slot lines.
# Colour names: Black DarkBlue DarkGreen DarkCyan DarkRed DarkMagenta DarkYellow Gray
#               DarkGray Blue Green Cyan Red Magenta Yellow White
$ModRules = @(
    @{ Match = 'art\[|art diff';                                          Color = 'DarkCyan' }
    @{ Match = 'damage scale';                                              Color = 'Magenta' }
    @{ Match = 'settings changed';                                          Color = 'Blue' }
    @{ Match = 'swap (applied|re-applied)|restored original moveset';       Color = 'Cyan' }
    @{ Match = 'appearance (applied|re-applied)|appearance: |restored original look'; Color = 'Green' }
    @{ Match = 'in a slot';                                                 Color = 'Gray' }
)

function Test-ModLine([string]$line) {
    return $Mod -and ($line -match [regex]::Escape($Mod))
}

function Get-LineColor([string]$line) {
    # Returns the text colour and the background ($null keeps the console's own background).
    # The first rule that matches wins, so the order matters.
    $isMod = Test-ModLine $line

    # Loading checks: a background.
    if ($line -match 'reload blocked|failed=[1-9]|[1-9]\d* failed|using defaults|Mods Menu (issue|warning)|refused the entry') { return 'White', 'DarkRed' }
    if ($line -match '\[ERROR\]') { return 'Red', $null }
    if ($line -match '\[WARN\]') { return 'Yellow', $null }
    if ($line -match '\[PBZMOD\] (ready|reload complete|stopped)|\[PBZModsMenu\] runtime ready|hot reload published') { return 'Black', 'Gray' }
    if (-not $isMod) { return 'DarkGray', $null }
    if ($line -match '\] started \(v|stopped after') { return 'White', 'DarkBlue' }
    if ($line -match 'settings: (registered|entry removed)') { return 'White', 'DarkMagenta' }

    # Your mod's lines: one text colour per category.
    foreach ($rule in $ModRules) { if ($line -match $rule.Match) { return $rule.Color, $null } }
    return 'DarkGray', $null
}

function Write-LogLine([string]$line) {
    if ($line.Length -eq 0) { return }
    $color, $back = Get-LineColor $line
    $isMod = Test-ModLine $line
    # -OnlyMod keeps this mod's lines, every loading check (a background) and errors.
    if ($OnlyMod -and -not $isMod -and -not $back -and $color -ne 'Red') { return }
    $style = @{ ForegroundColor = $color }
    if ($back) { $style.BackgroundColor = $back }
    $shown = if ($Mod) { $line.Replace("[PBZMOD] $Mod ", '') } else { $line }
    $words = @($Highlight | Where-Object { $_ -and $shown.Contains($_) })
    if ($words.Count -eq 0) {
        Write-Host $shown @style
        return
    }
    # Mark each highlighted word inside the coloured line.
    $pattern = ($words | ForEach-Object { [regex]::Escape($_) }) -join '|'
    $rest = $shown
    while ($rest.Length -gt 0) {
        $m = [regex]::Match($rest, $pattern)
        if (-not $m.Success) { Write-Host $rest @style -NoNewline; break }
        if ($m.Index -gt 0) { Write-Host $rest.Substring(0, $m.Index) @style -NoNewline }
        Write-Host $m.Value -ForegroundColor Black -BackgroundColor Yellow -NoNewline
        $rest = $rest.Substring($m.Index + $m.Length)
    }
    Write-Host ''
}

function Open-Log {
    $share = [IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete
    $stream = New-Object IO.FileStream($Path, [IO.FileMode]::Open, [IO.FileAccess]::Read, $share)
    return New-Object IO.StreamReader($stream, [Text.Encoding]::UTF8, $true)
}

# A name copied from a sentence can carry quotes, a dot or spaces: keep the folder name only.
$Mod = $Mod.Trim().Trim([char[]]'.,;:''"`/\ ')
if ($Mod) {
    # Warn when no mod folder has that name: no line would get the mod colours.
    $modsDir = Join-Path (Split-Path -Parent $Path) 'mods'
    if ((Test-Path -LiteralPath $modsDir) -and -not (Test-Path -LiteralPath (Join-Path $modsDir $Mod))) {
        $names = @(Get-ChildItem -LiteralPath $modsDir -Directory -ErrorAction SilentlyContinue | ForEach-Object { $_.Name })
        Write-Host "No folder named '$Mod' in $modsDir, so no line will get your mod's colours." -ForegroundColor Black -BackgroundColor Yellow
        if ($names.Count) { Write-Host ("Mod folders there: " + ($names -join ', ')) -ForegroundColor Yellow }
    }
}

Write-Host "Following $Path (Ctrl+C to stop)" -ForegroundColor DarkCyan
$reader = $null
$created = $null
$pending = ''
$first = $true

while ($true) {
    try {
        if ($null -eq $reader) {
            if (-not (Test-Path -LiteralPath $Path)) { Start-Sleep -Milliseconds 500; continue }
            $reader = Open-Log
            $created = (Get-Item -LiteralPath $Path).CreationTimeUtc
            if (-not $first) {
                Write-Host ''
                Write-Host ('=' * 20 + ' new log (game started again) ' + '=' * 20) -ForegroundColor Black -BackgroundColor DarkYellow
            }
            if ($first -and $Tail -ge 0) {
                $old = $reader.ReadToEnd() -split "`r?`n"
                # The last piece may be a line the loader is still writing: keep it for the next read.
                $pending = $old[-1]
                if ($Tail -gt 0 -and $old.Count -gt 1) { $old[0..($old.Count - 2)] | Select-Object -Last $Tail | ForEach-Object { Write-LogLine $_ } }
                $first = $false
                continue
            }
            $first = $false
        }

        $text = $reader.ReadToEnd()
        if ($text.Length -gt 0) {
            $parts = ($pending + $text) -split "`r?`n"
            $pending = $parts[-1]
            if ($parts.Count -gt 1) { $parts[0..($parts.Count - 2)] | ForEach-Object { Write-LogLine $_ } }
        }

        # The loader recreates the file at each game start: reopen it when it was replaced or cut.
        $item = Get-Item -LiteralPath $Path -ErrorAction SilentlyContinue
        if ($null -eq $item -or $item.CreationTimeUtc -ne $created -or $item.Length -lt $reader.BaseStream.Position) {
            if ($pending) { Write-LogLine $pending; $pending = '' }
            $reader.Dispose()
            $reader = $null
            continue
        }
        Start-Sleep -Milliseconds 500
    } catch {
        if ($reader) { $reader.Dispose(); $reader = $null }
        Start-Sleep -Milliseconds 500
    }
}
