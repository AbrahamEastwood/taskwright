#Requires -Version 7.0
<#
.SYNOPSIS
  Permanently deletes the first, duplicate set of Taskwright issues (by default #1 to #118).

.DESCRIPTION
  The backlog was imported twice. This script deletes the issues in the range -DeleteFrom .. -DeleteTo,
  but ONLY when the same story (US-nnn in the title) also exists as an issue with a higher number than -DeleteTo.
  Every issue it deletes therefore has a surviving copy. Issues without such a copy are never deleted.

  The surviving copies are not changed in any way. Before deleting, the script warns about duplicates that are not
  closed as "not planned" (for example still open, or closed as completed), because real work may have happened there.

  Deleting an issue cannot be undone. The script shows what it will do, and asks you to type DELETE to continue
  (skip that with -Force). Use -DryRun first.

.PARAMETER Repo
  Target repository as owner/name, for example AbrahamEastwood/taskwright.

.PARAMETER DeleteFrom
  First issue number to delete. Default 1.

.PARAMETER DeleteTo
  Last issue number to delete. Default 118. The surviving copies must have a higher number than this.

.PARAMETER DryRun
  Shows what would happen. Changes nothing and asks nothing.

.EXAMPLE
  ./Remove-TaskwrightDuplicateIssues.ps1 -Repo AbrahamEastwood/taskwright -DryRun

.EXAMPLE
  ./Remove-TaskwrightDuplicateIssues.ps1 -Repo AbrahamEastwood/taskwright

.NOTES
  Prerequisites: PowerShell 7+, GitHub CLI logged in (gh auth login) as a user with admin rights on the repository.
  Issue numbers are never reused, so the deleted numbers stay as gaps.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Repo,
    [int]$DeleteFrom = 1,
    [int]$DeleteTo = 118,
    [int]$DelayMs = 1000,
    [switch]$Force,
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

function Get-Issues {
    $lines = @(Invoke-Gh @('api', "repos/$Repo/issues?state=all&per_page=100", '--paginate', '--jq',
            '.[] | select(.pull_request == null) | {number: .number, title: .title, state: .state, reason: (.state_reason // null), comments: .comments, assignees: [.assignees[].login]} | @json'))
    foreach ($line in $lines) {
        $text = ([string]$line).Trim()
        if ($text) { $text | ConvertFrom-Json }
    }
}

# ---------- 1. find the duplicates to delete ----------

Write-Step "Reading issues from $Repo"
$issues = @(Get-Issues)
Write-Host "$($issues.Count) issues read."

$byKey = @{}
foreach ($i in $issues) {
    if ($i.title -match '^\s*\[?(US-\d{3})\]?(\s|$)') {
        $key = $Matches[1]
        if (-not $byKey.ContainsKey($key)) { $byKey[$key] = [System.Collections.Generic.List[object]]::new() }
        $byKey[$key].Add($i)
    }
}

$candidates = [System.Collections.Generic.List[object]]::new()
$skipped = [System.Collections.Generic.List[string]]::new()
foreach ($i in ($issues | Where-Object { $_.number -ge $DeleteFrom -and $_.number -le $DeleteTo } | Sort-Object number)) {
    if ($i.title -notmatch '^\s*\[?(US-\d{3})\]?(\s|$)') { $skipped.Add("#$($i.number) has no US-nnn key in its title: '$($i.title)'"); continue }
    $key = $Matches[1]
    $keepers = @($byKey[$key] | Where-Object { $_.number -gt $DeleteTo })
    if ($keepers.Count -eq 0) { $skipped.Add("#$($i.number) ($key) has no surviving copy above #$DeleteTo"); continue }
    if ($keepers.Count -gt 1) { $skipped.Add("#$($i.number) ($key) has $($keepers.Count) copies above #${DeleteTo}: " + (($keepers | ForEach-Object { "#$($_.number)" }) -join ', ')); continue }
    $candidates.Add([pscustomobject]@{ Issue = $i; Key = $key; Keeper = $keepers[0] })
}

Write-Host ("{0} duplicates will be deleted; {1} in the range are skipped." -f $candidates.Count, $skipped.Count)
if ($skipped.Count -gt 0) {
    Write-Host "`nSkipped (not deleted):" -ForegroundColor Yellow
    $skipped | ForEach-Object { Write-Host "  $_" }
}
if ($candidates.Count -eq 0) { Write-Host 'Nothing to delete.'; return }

# ---------- 2. show what is special about them ----------

$notPlanned = @($candidates | Where-Object { $_.Issue.state -eq 'closed' -and $_.Issue.reason -eq 'not_planned' })
$unexpected = @($candidates | Where-Object { -not ($_.Issue.state -eq 'closed' -and $_.Issue.reason -eq 'not_planned') })
$withComments = @($candidates | Where-Object { $_.Issue.comments -gt 0 })
$withAssignees = @($candidates | Where-Object { @($_.Issue.assignees).Count -gt 0 })

Write-Step 'Overview'
Write-Host ("  Range deleted:            #{0} to #{1} (keepers: #{2} and higher)" -f $DeleteFrom, $DeleteTo, ($DeleteTo + 1))
Write-Host ("  Closed as not planned:    {0}" -f $notPlanned.Count)
Write-Host ("  Other state:              {0}" -f $unexpected.Count)
Write-Host ("  Duplicates with comments: {0}" -f $withComments.Count)
Write-Host ("  Duplicates with assignees: {0}" -f $withAssignees.Count)
foreach ($c in $unexpected) { Write-Host ("    #{0} ({1}) is {2}{3}, not closed as not planned" -f $c.Issue.number, $c.Key, $c.Issue.state, $(if ($c.Issue.reason) { " as $($c.Issue.reason)" } else { '' })) -ForegroundColor Yellow }
foreach ($c in $withComments) { Write-Host ("    comments on #{0} ({1}): {2} -> will be lost" -f $c.Issue.number, $c.Key, $c.Issue.comments) -ForegroundColor Yellow }
foreach ($c in $withAssignees) { Write-Host ("    assignees on #{0} ({1}): {2} -> not copied to #{3}" -f $c.Issue.number, $c.Key, (@($c.Issue.assignees) -join ', '), $c.Keeper.number) -ForegroundColor Yellow }

if ($DryRun) {
    Write-Step 'Dry run: what would happen'
    foreach ($c in $candidates) { Write-Host ("  delete #{0} ({1}), keep #{2}" -f $c.Issue.number, $c.Key, $c.Keeper.number) }
    Write-Host "`nDry run finished. Run again without -DryRun to apply." -ForegroundColor Yellow
    return
}

# ---------- 3. confirm and delete ----------

if (-not $Force) {
    Write-Host ''
    Write-Host "This permanently deletes $($candidates.Count) issues (#$DeleteFrom to #$DeleteTo) from $Repo. This cannot be undone." -ForegroundColor Red
    $answer = Read-Host 'Type DELETE to continue'
    if ($answer -cne 'DELETE') { Write-Host 'Cancelled. Nothing was deleted.'; return }
}

Write-Step 'Deleting'
$deleted = 0
$failed = [System.Collections.Generic.List[string]]::new()
foreach ($c in $candidates) {
    $n = $c.Issue.number
    $ok = $false
    for ($attempt = 1; $attempt -le 3 -and -not $ok; $attempt++) {
        try { Invoke-Gh @('issue', 'delete', "$n", '--repo', $Repo, '--yes') | Out-Null; $ok = $true }
        catch { if ($attempt -lt 3) { Write-Warning "Attempt $attempt failed for #$n, retrying in $(5 * $attempt)s..."; Start-Sleep -Seconds (5 * $attempt) } }
    }
    if ($ok) { $deleted++; Write-Host ("  - deleted #{0} ({1}), kept #{2}" -f $n, $c.Key, $c.Keeper.number) }
    else { $failed.Add("#$n"); Write-Warning "Failed to delete #$n (do you have admin rights on the repository?)" }
    Start-Sleep -Milliseconds $DelayMs
}

# ---------- 4. verification ----------

Write-Step 'Verifying'
$after = @(Get-Issues)
$leftInRange = @($after | Where-Object { $_.number -ge $DeleteFrom -and $_.number -le $DeleteTo })
Write-Host ("Deleted {0}, failed {1}. {2} issues remain in total, {3} of them in #{4}-#{5}." -f $deleted, $failed.Count, $after.Count, $leftInRange.Count, $DeleteFrom, $DeleteTo)
if ($failed.Count -gt 0 -or $leftInRange.Count -gt 0) {
    Write-Host 'Run the script again; it only handles what is left.' -ForegroundColor Red
    exit 1
}
Write-Host 'Done. Each story now has exactly one issue.' -ForegroundColor Green
