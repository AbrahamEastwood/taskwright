#Requires -Version 7.0
<#
.SYNOPSIS
  Removes the "[US-nnn]" prefix from issue titles and replaces US-nnn references inside issue bodies with real #issue links.

.DESCRIPTION
  1. Builds a map US-nnn -> issue number from the current issue titles and saves it to issue-map.json
     (next to this script) BEFORE changing anything. After the rename the titles no longer contain the key,
     so the map file is the permanent link between a story in stories.json and its GitHub issue.
  2. Title:  "US-023 Create a task with a title in a project"  ->  "Create a task with a title in a project"
             (a "[US-023]" prefix with brackets is handled too)
  3. Body:   every "US-019" becomes "#<number of that issue>", which GitHub renders as a link.
     The header segment "| Story: **US-023**" is removed, because an issue pointing to itself adds nothing.
  4. Safe to re-run: when the titles are already clean it uses issue-map.json, and issues that need no change are skipped.

.PARAMETER Repo
  Target repository as owner/name, for example AbrahamEastwood/taskwright.

.PARAMETER DryRun
  Shows what would change. Calls GitHub read-only and writes no files.

.EXAMPLE
  ./Rename-TaskwrightIssues.ps1 -Repo AbrahamEastwood/taskwright -DryRun

.EXAMPLE
  ./Rename-TaskwrightIssues.ps1 -Repo AbrahamEastwood/taskwright

.NOTES
  Prerequisites: PowerShell 7+, GitHub CLI logged in (gh auth login).
  Only issues are changed. Pull requests, comments and commit messages are not touched.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Repo,
    [string]$MapFile = (Join-Path $PSScriptRoot 'issue-map.json'),
    [int]$DelayMs = 1000,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 3.0
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

function Write-Step([string]$Message) { Write-Host "`n==> $Message" -ForegroundColor Cyan }

function Invoke-Gh([string[]]$GhArgs) {
    $out = & gh @GhArgs
    if ($LASTEXITCODE -ne 0) { throw "gh $($GhArgs -join ' ') failed (exit code $LASTEXITCODE)" }
    return $out
}

# ---------- 1. read the issues ----------

Write-Step "Reading issues from $Repo"
$lines = @(Invoke-Gh @('api', "repos/$Repo/issues?state=all&per_page=100", '--paginate', '--jq',
        '.[] | select(.pull_request == null) | {number: .number, id: .id, title: .title, body: (.body // "")} | @json'))
$issues = @(foreach ($line in $lines) {
        $text = ([string]$line).Trim()
        if ($text) { $text | ConvertFrom-Json }
    })
Write-Host "$($issues.Count) issues read."

# ---------- 2. build and save the US -> issue map ----------

Write-Step 'Building the story-to-issue map'
$map = @{}
if (Test-Path -LiteralPath $MapFile) {
    $saved = Get-Content -LiteralPath $MapFile -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable
    foreach ($k in $saved.Keys) { $map[$k] = $saved[$k] }
    Write-Host "$($map.Count) entries loaded from $MapFile."
}
$seen = @{}
foreach ($i in $issues) {
    # matches both "US-023 Title" and "[US-023] Title"
    if ($i.title -match '^\s*\[?(US-\d{3})\]?(\s|$)') {
        $key = $Matches[1]
        if (-not $seen.ContainsKey($key)) { $seen[$key] = [System.Collections.Generic.List[int]]::new() }
        $seen[$key].Add([int]$i.number)
        $map[$key] = @{ number = [int]$i.number; id = [long]$i.id }
    }
}
$duplicates = @($seen.Keys | Where-Object { $seen[$_].Count -gt 1 } | Sort-Object)
if ($duplicates.Count -gt 0) {
    Write-Host "These stories have more than one issue, so references cannot be linked safely:" -ForegroundColor Red
    foreach ($d in $duplicates) { Write-Host ("  {0}: {1}" -f $d, (($seen[$d] | Sort-Object | ForEach-Object { "#$_" }) -join ', ')) -ForegroundColor Red }
    throw 'Duplicate issues found. Close or delete the extra copies first, then run the script again.'
}
if ($map.Count -eq 0) { throw 'No US-nnn keys found in the issue titles and no map file exists. Nothing to do.' }
Write-Host "$($map.Count) stories mapped to issues."

if (-not $DryRun) {
    $sorted = [ordered]@{}
    foreach ($k in ($map.Keys | Sort-Object)) { $sorted[$k] = $map[$k] }
    $json = $sorted | ConvertTo-Json -Depth 3
    [System.IO.File]::WriteAllText($MapFile, $json, [System.Text.UTF8Encoding]::new($false))
    Write-Host "Map saved to $MapFile (commit this file)."
}

# ---------- 3. work out the changes ----------

function Convert-Body([string]$Body, [System.Collections.Generic.List[string]]$Unknown, [System.Collections.Generic.List[string]]$Replaced) {
    # the header of every imported issue points at itself: drop that segment
    $text = [regex]::Replace($Body, '\s*\|\s*Story:\s*\*\*US-\d{3}\*\*', '')
    $keys = @([regex]::Matches($text, '\bUS-\d{3}\b') | ForEach-Object { $_.Value } | Sort-Object -Unique)
    foreach ($k in $keys) {
        if ($map.ContainsKey($k)) {
            $text = [regex]::Replace($text, "\b$k\b", "#$($map[$k].number)")
            $Replaced.Add("$k->#$($map[$k].number)")
        }
        else { $Unknown.Add($k) }
    }
    return $text
}

Write-Step $(if ($DryRun) { 'Dry run: changes that would be made' } else { 'Applying changes' })
$unknownRefs = [System.Collections.Generic.List[string]]::new()
$failed = [System.Collections.Generic.List[string]]::new()
$changed = 0; $unchanged = 0

foreach ($i in ($issues | Sort-Object number)) {
    $newTitle = $i.title
    if ($i.title -match '^\s*\[?US-\d{3}\]?\s*(.*)$') { $newTitle = $Matches[1].Trim() }

    $unk = [System.Collections.Generic.List[string]]::new()
    $rep = [System.Collections.Generic.List[string]]::new()
    $newBody = Convert-Body ([string]$i.body) $unk $rep
    foreach ($u in $unk) { $unknownRefs.Add("#$($i.number): $u") }

    $payload = @{}
    if ($newTitle -ne $i.title) { $payload['title'] = $newTitle }
    if ($newBody -ne [string]$i.body) { $payload['body'] = $newBody }
    if ($payload.Count -eq 0) { $unchanged++; continue }

    $what = @()
    if ($payload.ContainsKey('title')) { $what += "title '$($i.title)' -> '$newTitle'" }
    if ($payload.ContainsKey('body')) { $what += "body: $($rep.Count) reference(s) ($(($rep | Select-Object -First 6) -join ', ')$(if ($rep.Count -gt 6) { ', ...' }))" }
    $label = "#$($i.number) " + ($what -join '; ')

    if ($DryRun) { $changed++; Write-Host "  + $label"; continue }

    $tmp = New-TemporaryFile
    $ok = $false
    try {
        [System.IO.File]::WriteAllText($tmp.FullName, ($payload | ConvertTo-Json -Compress), [System.Text.UTF8Encoding]::new($false))
        for ($attempt = 1; $attempt -le 3 -and -not $ok; $attempt++) {
            try {
                Invoke-Gh @('api', '-X', 'PATCH', "repos/$Repo/issues/$($i.number)", '-H', 'Content-Type: application/json', '--input', $tmp.FullName) | Out-Null
                $ok = $true
            }
            catch {
                if ($attempt -lt 3) { Write-Warning "Attempt $attempt failed for #$($i.number), retrying in $(5 * $attempt)s..."; Start-Sleep -Seconds (5 * $attempt) }
            }
        }
    }
    finally { Remove-Item -LiteralPath $tmp.FullName -Force -ErrorAction SilentlyContinue }

    if ($ok) { $changed++; Write-Host "  + $label" } else { $failed.Add("#$($i.number)"); Write-Warning "Failed: #$($i.number)" }
    Start-Sleep -Milliseconds $DelayMs
}

# ---------- 4. summary and verification ----------

Write-Host ''
Write-Host ("Changed {0}, unchanged {1}, failed {2}." -f $changed, $unchanged, $failed.Count)

if ($unknownRefs.Count -gt 0) {
    Write-Host "`nReferences to stories without a known issue (left as they were):" -ForegroundColor Yellow
    $unknownRefs | ForEach-Object { Write-Host "  $_" }
}

if ($DryRun) { Write-Host "`nDry run finished. Run again without -DryRun to apply." -ForegroundColor Yellow; return }

Write-Step 'Verifying'
$vlines = @(Invoke-Gh @('api', "repos/$Repo/issues?state=all&per_page=100", '--paginate', '--jq',
        '.[] | select(.pull_request == null) | select((.title + " " + (.body // "")) | test("US-[0-9]{3}")) | .number'))
Write-Host ("{0} issues still mention a US-nnn key{1}." -f $vlines.Count, $(if ($vlines.Count) { ' (' + (($vlines | ForEach-Object { "#$_" }) -join ', ') + ')' } else { '' }))
if ($failed.Count -gt 0) { Write-Host 'Some updates failed. Run the script again; it only fills the gaps.' -ForegroundColor Red; exit 1 }
