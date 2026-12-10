# Parses every .ps1 in the repository with PowerShell's own parser and fails on any syntax error.
# Usage (from the repository root): pwsh -NoProfile -File scripts/check-ps.ps1
$failed = 0
foreach ($file in Get-ChildItem -Recurse -Filter *.ps1 -File) {
    $tokens = $null; $errors = $null
    [void][System.Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
    if ($errors.Count) {
        $failed++
        foreach ($e in $errors) { "::error file=$($file.FullName),line=$($e.Extent.StartLineNumber)::$($e.Message)" }
    } else { "ok $($file.FullName)" }
}
exit $failed
