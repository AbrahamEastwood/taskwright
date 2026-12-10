#Requires -Version 7.0
<#
.SYNOPSIS
  Sets the GitHub issue type (Task, Bug, Feature) on issues that do not have a type yet.

.DESCRIPTION
  For every issue without a type, the script decides the type from the content, in this order:
    1. $TypeOverrides below (exact issue title key, for example 'US-043' = 'Task')
    2. Labels and title prefix: label "bug" or title "[Bug] ..." -> Bug;
       label "enhancement" or title "[Feature] ..." -> Feature
    3. The persona in the user story ("As a ... I can ..."):
         user, visitor, owner, admin, member, viewer, invitee -> Feature (adds value for an end user)
         maintainer, developer, contributor, self-hoster       -> Task    (work that does not add user value)
  Issues that match none of these are listed and left untouched. Issues that already have a type are never changed.
  Safe to re-run.

.PARAMETER Repo
  Target repository as owner/name, for example AbrahamEastwood/taskwright.

.PARAMETER DryRun
  Shows what would be set without changing anything.

.EXAMPLE
  ./Set-TaskwrightIssueTypes.ps1 -Repo AbrahamEastwood/taskwright -DryRun

.EXAMPLE
  ./Set-TaskwrightIssueTypes.ps1 -Repo AbrahamEastwood/taskwright

.NOTES
  Prerequisites: PowerShell 7+, GitHub CLI logged in (gh auth login).
  The types Task, Bug and Feature must be enabled for the repository owner. The script checks this first.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Repo,
    [int]$DelayMs = 500,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 3.0
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

# Exceptions to the persona rule. Key = story key as in the issue title, value = Task | Bug | Feature.
$TypeOverrides = @{
    # 'US-043' = 'Task'
}

$FeaturePersonas = @('user', 'visitor', 'owner', 'admin', 'member', 'viewer', 'invitee', 'customer')
$TaskPersonas = @('maintainer', 'developer', 'contributor', 'self-hoster', 'selfhoster')

function Write-Step([string]$Message) { Write-Host "`n==> $Message" -ForegroundColor Cyan }

function Invoke-Gh([string[]]$GhArgs) {
    $out = & gh @GhArgs
    if ($LASTEXITCODE -ne 0) { throw "gh $($GhArgs -join ' ') failed (exit code $LASTEXITCODE)" }
    return $out
}

function Get-Issues {
    $lines = @(Invoke-Gh @('api', "repos/$Repo/issues?state=all&per_page=100", '--paginate', '--jq',
            '.[] | select(.pull_request == null) | {number: .number, title: .title, body: (.body // ""), labels: [.labels[].name], type: (.type.name // null)} | @json'))
    foreach ($line in $lines) {
        $text = ([string]$line).Trim()
        if ($text) { $text | ConvertFrom-Json }
    }
}

function Get-IssueType($Issue) {
    $key = $null
    if ($Issue.title -match 'US-(\d{3})') { $key = 'US-' + $Matches[1] }

    if ($key -and $TypeOverrides.ContainsKey($key)) { return [pscustomobject]@{ Type = $TypeOverrides[$key]; Why = 'override' } }

    $labels = @($Issue.labels | ForEach-Object { $_.ToLowerInvariant() })
    if ($labels -contains 'bug' -or $Issue.title -match '^\s*\[?bug\]?\b') { return [pscustomobject]@{ Type = 'Bug'; Why = 'bug label or title' } }
    if ($labels -contains 'enhancement' -or $Issue.title -match '^\s*\[?feature\]?\b') { return [pscustomobject]@{ Type = 'Feature'; Why = 'feature label or title' } }

    if ($Issue.body -match '(?im)^\s*As an?\s+([A-Za-z-]+)') {
        $persona = $Matches[1].ToLowerInvariant()
        if ($FeaturePersonas -contains $persona) { return [pscustomobject]@{ Type = 'Feature'; Why = "persona '$persona'" } }
        if ($TaskPersonas -contains $persona) { return [pscustomobject]@{ Type = 'Task'; Why = "persona '$persona'" } }
    }
    return $null
}

# ---------- 1. check that the types exist ----------

Write-Step "Checking the issue types available in $Repo"
$typeNames = @()
try { $typeNames = @(Invoke-Gh @('api', "repos/$Repo/issue-types", '--jq', '.[].name')) } catch { }
Write-Host ("Available types: " + ($(if ($typeNames.Count) { $typeNames -join ', ' } else { '(none found)' })))
$needed = @('Task', 'Bug', 'Feature')
$absent = @($needed | Where-Object { $typeNames -notcontains $_ })
if ($absent.Count -gt 0) {
    throw ("Issue type(s) not available: " + ($absent -join ', ') +
        ". Enable or create them for the repository owner first (for a personal account under your account settings, or via the 'POST /user/issue-types' API), then run the script again.")
}

# ---------- 2. decide the type per issue ----------

Write-Step 'Reading issues'
$issues = @(Get-Issues)
Write-Host "$($issues.Count) issues read."

$plan = [System.Collections.Generic.List[object]]::new()
$unclassified = [System.Collections.Generic.List[string]]::new()
$already = 0
foreach ($i in $issues) {
    if ($i.type) { $already++; continue }
    $decision = Get-IssueType $i
    if ($decision) { $plan.Add([pscustomobject]@{ Number = $i.number; Title = $i.title; Type = $decision.Type; Why = $decision.Why }) }
    else { $unclassified.Add("#$($i.number) $($i.title)") }
}
Write-Host ("{0} already have a type, {1} to set, {2} could not be classified." -f $already, $plan.Count, $unclassified.Count)

# ---------- 3. apply ----------

Write-Step $(if ($DryRun) { 'Dry run: types that would be set' } else { 'Setting types' })
$set = 0
$failed = [System.Collections.Generic.List[string]]::new()
foreach ($p in ($plan | Sort-Object Number)) {
    $label = '#{0} {1} -> {2} ({3})' -f $p.Number, $p.Title, $p.Type, $p.Why
    if ($DryRun) { Write-Host "  + $label"; $set++; continue }

    $ok = $false
    for ($attempt = 1; $attempt -le 3 -and -not $ok; $attempt++) {
        try {
            Invoke-Gh @('api', '-X', 'PATCH', "repos/$Repo/issues/$($p.Number)", '-f', "type=$($p.Type)") | Out-Null
            $ok = $true
        }
        catch {
            if ($attempt -lt 3) { Write-Warning "Attempt $attempt failed for #$($p.Number), retrying in $(5 * $attempt)s..."; Start-Sleep -Seconds (5 * $attempt) }
        }
    }
    if ($ok) { $set++; Write-Host "  + $label" } else { $failed.Add($label); Write-Warning "Failed: $label" }
    Start-Sleep -Milliseconds $DelayMs
}

# ---------- 4. summary ----------

Write-Host ''
Write-Host ("Set {0}, failed {1}." -f $set, $failed.Count)
Write-Host ("Per type: " + (($plan | Group-Object Type | ForEach-Object { "$($_.Name) $($_.Count)" }) -join ', '))

if ($unclassified.Count -gt 0) {
    Write-Host "`nNot classified (set the type by hand, or add an entry to `$TypeOverrides):" -ForegroundColor Yellow
    $unclassified | ForEach-Object { Write-Host "  $_" }
}

if ($DryRun) { Write-Host "`nDry run finished. Run again without -DryRun to apply." -ForegroundColor Yellow; return }

Write-Step 'Verifying'
$left = @(Get-Issues | Where-Object { -not $_.type })
Write-Host ("{0} issues still without a type ({1} of them could not be classified)." -f $left.Count, $unclassified.Count)
if ($failed.Count -gt 0) { Write-Host 'Some updates failed. Run the script again; it only fills the gaps.' -ForegroundColor Red; exit 1 }
