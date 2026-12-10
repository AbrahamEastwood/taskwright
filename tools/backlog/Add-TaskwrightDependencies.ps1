#Requires -Version 7.0
<#
.SYNOPSIS
  Adds GitHub "blocked by" relationships between the Taskwright issues, based on "dependsOn" in stories.json.

.DESCRIPTION
  1. Reads stories.json and the issues in the repo (matched on their "[US-nnn]" title prefix).
  2. For every dependency "US-A depends on US-B" it makes issue A "blocked by" issue B,
     using the GitHub REST API (POST /repos/{repo}/issues/{n}/dependencies/blocked_by).
  3. Safe to re-run: relationships that already exist are skipped.
  4. Verifies at the end that every expected relationship exists.

  The result is visible on every issue page (Relationships: Blocked by / Blocking) and on the issue lists.

.PARAMETER Repo
  Target repository as owner/name, for example AbrahamEastwood/taskwright.

.PARAMETER DryRun
  Prints the relationships that would be added. Calls GitHub read-only.

.EXAMPLE
  ./Add-TaskwrightDependencies.ps1 -Repo AbrahamEastwood/taskwright -DryRun

.EXAMPLE
  ./Add-TaskwrightDependencies.ps1 -Repo AbrahamEastwood/taskwright

.NOTES
  Prerequisites: PowerShell 7+, GitHub CLI logged in (gh auth login). Run Import-TaskwrightBacklog.ps1 first.
  The API wants the numeric issue "id" of the blocking issue, not its "number". This script looks both up for you.
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Repo,
    [string]$DataFile = (Join-Path $PSScriptRoot 'stories.json'),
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

function Get-StoryKey($Id) { return ('US-{0:000}' -f [int]$Id) }

# ---------- 1. load the stories ----------

Write-Step "Loading $DataFile"
if (-not (Test-Path -LiteralPath $DataFile)) { throw "Data file not found: $DataFile" }
$data = Get-Content -LiteralPath $DataFile -Raw -Encoding utf8 | ConvertFrom-Json
$stories = @($data.stories | Sort-Object id)

$pairs = [System.Collections.Generic.List[object]]::new()
foreach ($s in $stories) {
    foreach ($d in @($s.dependsOn)) {
        $pairs.Add([pscustomobject]@{ Story = [int]$s.id; Blocker = [int]$d })
    }
}
Write-Host ("{0} stories, {1} dependencies." -f $stories.Count, $pairs.Count) -ForegroundColor Green

# ---------- 2. map US-nnn to issue number and id ----------

Write-Step 'Reading issues from GitHub'
$lines = @(Invoke-Gh @('api', "repos/$Repo/issues?state=all&per_page=100", '--paginate',
        '--jq', '.[] | select(.pull_request == null) | {number: .number, id: .id, title: .title} | @json'))
Write-Host "$($lines.Count) issues read from $Repo."

$byStory = @{}
$sample = [System.Collections.Generic.List[string]]::new()
foreach ($line in $lines) {
    $text = ([string]$line).Trim()
    if ([string]::IsNullOrWhiteSpace($text)) { continue }
    $issueObj = $text | ConvertFrom-Json
    if ($sample.Count -lt 3) { $sample.Add("#$($issueObj.number): $($issueObj.title)") }
    if ($issueObj.title -match 'US-(\d{3})') {
        $key = [int]$Matches[1]
        if (-not $byStory.ContainsKey($key)) {
            $byStory[$key] = [pscustomobject]@{ Number = [int]$issueObj.number; Id = [long]$issueObj.id }
        }
    }
}
if ($byStory.Count -eq 0) {
    Write-Host "No issue title contains 'US-nnn'. The first titles read from ${Repo}:" -ForegroundColor Red
    if ($sample.Count -eq 0) { Write-Host '  (none: check the repo name and run "gh auth status")' -ForegroundColor Red }
    $sample | ForEach-Object { Write-Host "  $_" -ForegroundColor Red }
    throw "No Taskwright issues found in $Repo."
}
$missing = @($stories | Where-Object { -not $byStory.ContainsKey([int]$_.id) } | ForEach-Object { Get-StoryKey $_.id })
if ($missing.Count -gt 0) {
    throw ("These stories have no issue yet: " + ($missing -join ', ') + '. Run Import-TaskwrightBacklog.ps1 first.')
}
Write-Host "$($byStory.Count) issues matched."

# ---------- 3. add the relationships ----------

Write-Step $(if ($DryRun) { 'Dry run: relationships that would be added' } else { 'Adding relationships' })
$added = 0; $skipped = 0
$failed = [System.Collections.Generic.List[string]]::new()
$existingCache = @{}

foreach ($group in ($pairs | Group-Object Story)) {
    $storyId = [int]$group.Name
    $issue = $byStory[$storyId]

    $existing = @(Invoke-Gh @('api', "repos/$Repo/issues/$($issue.Number)/dependencies/blocked_by", '--paginate', '--jq', '.[].id'))
    $existingIds = @($existing | ForEach-Object { [long]$_ })

    foreach ($p in $group.Group) {
        $blocker = $byStory[$p.Blocker]
        $label = '{0} is blocked by {1} (#{2} <- #{3})' -f (Get-StoryKey $storyId), (Get-StoryKey $p.Blocker), $issue.Number, $blocker.Number

        if ($existingIds -contains $blocker.Id) { $skipped++; Write-Host "  = $label (exists)"; continue }
        if ($DryRun) { $added++; Write-Host "  + $label"; continue }

        $ok = $false
        for ($attempt = 1; $attempt -le 3 -and -not $ok; $attempt++) {
            try {
                Invoke-Gh @('api', '-X', 'POST', "repos/$Repo/issues/$($issue.Number)/dependencies/blocked_by", '-F', "issue_id=$($blocker.Id)") | Out-Null
                $ok = $true
            }
            catch {
                if ($attempt -lt 3) {
                    Write-Warning "Attempt $attempt failed for $label, retrying in $(5 * $attempt)s (possible rate limit)..."
                    Start-Sleep -Seconds (5 * $attempt)
                }
            }
        }
        if ($ok) { $added++; Write-Host "  + $label" } else { $failed.Add($label); Write-Warning "Failed: $label" }
        Start-Sleep -Milliseconds $DelayMs
    }
}

# ---------- 4. verification ----------

Write-Host ''
Write-Host ("Added {0}, skipped {1}, failed {2}." -f $added, $skipped, $failed.Count)

if ($DryRun) {
    Write-Host 'Dry run finished. Run again without -DryRun to apply.' -ForegroundColor Yellow
    return
}

Write-Step 'Verifying'
$bad = 0
foreach ($group in ($pairs | Group-Object Story)) {
    $issue = $byStory[[int]$group.Name]
    $now = @(Invoke-Gh @('api', "repos/$Repo/issues/$($issue.Number)/dependencies/blocked_by", '--paginate', '--jq', '.[].id') | ForEach-Object { [long]$_ })
    foreach ($p in $group.Group) {
        if ($now -notcontains $byStory[$p.Blocker].Id) {
            $bad++
            Write-Host ("  missing: {0} blocked by {1}" -f (Get-StoryKey $group.Name), (Get-StoryKey $p.Blocker)) -ForegroundColor Red
        }
    }
}

if ($bad -eq 0 -and $failed.Count -eq 0) {
    Write-Host 'All dependencies are in place.' -ForegroundColor Green
}
else {
    Write-Host 'Some relationships are missing. Run the script again; it only fills the gaps.' -ForegroundColor Red
    exit 1
}
