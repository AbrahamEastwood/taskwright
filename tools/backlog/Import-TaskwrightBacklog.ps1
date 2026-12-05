#Requires -Version 7.0
<#
.SYNOPSIS
  Imports the Taskwright backlog (119 user stories) into a GitHub repository.

.DESCRIPTION
  Reads stories.json and, through the GitHub CLI (gh):
    1. creates the labels and the milestones M0..M8
    2. creates one issue per story (title "[US-001] ...") with a full story body,
       always with a milestone and labels
    3. optionally adds every issue to a GitHub Project (v2) board
    4. verifies the result: every story exists, every issue has a milestone,
       and the per-milestone counts match the data file

  Safe to re-run: issues are matched on their "[US-nnn]" prefix, so existing issues
  are skipped (they are still added to the project when -ProjectNumber is given).

.PARAMETER Repo
  Target repository as owner/name, for example abraham/taskwright.

.PARAMETER ProjectNumber
  Number of an existing GitHub Project (v2). Find it in the project URL (.../projects/<number>).
  Omit to skip the project step.

.PARAMETER ProjectOwner
  User or organisation that owns the project. Defaults to the owner of the repo. Use @me for your own account.

.PARAMETER DryRun
  Validates stories.json and prints what would happen. Does not call GitHub and needs no repo.

.EXAMPLE
  ./Import-TaskwrightBacklog.ps1 -Repo owner/taskwright -DryRun

.EXAMPLE
  ./Import-TaskwrightBacklog.ps1 -Repo owner/taskwright -ProjectNumber 1

.NOTES
  Prerequisites: PowerShell 7+, GitHub CLI logged in (gh auth login).
  For the project step the token needs the project scope: gh auth refresh -s project
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Repo,
    [int]$ProjectNumber = 0,
    [string]$ProjectOwner,
    [string]$DataFile = (Join-Path $PSScriptRoot 'stories.json'),
    [int]$DelayMs = 1500,
    [switch]$DryRun
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 3.0
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
$OutputEncoding = [System.Text.UTF8Encoding]::new($false)

# ---------- helpers ----------

function Write-Step([string]$Message) { Write-Host "`n==> $Message" -ForegroundColor Cyan }

function Invoke-Gh([string[]]$GhArgs) {
    $out = & gh @GhArgs
    if ($LASTEXITCODE -ne 0) {
        throw "gh $($GhArgs -join ' ') failed (exit code $LASTEXITCODE)"
    }
    return $out
}

function Get-StoryKey($Id) { return ('US-{0:000}' -f [int]$Id) }

function ConvertFrom-GhJson($Output) {
    $text = (@($Output) -join "`n").Trim()
    if ([string]::IsNullOrWhiteSpace($text)) { return @() }
    return ($text | ConvertFrom-Json)
}

function New-IssueBody($Story, $ById, $Data) {
    $criteria = (@($Story.acceptanceCriteria) | ForEach-Object { "- [ ] $_" }) -join "`n"

    $deps = '_None_'
    if (@($Story.dependsOn).Count -gt 0) {
        $deps = (@($Story.dependsOn) | ForEach-Object {
            $d = $ById[[int]$_]
            '- {0} {1}' -f (Get-StoryKey $d.id), $d.title
        }) -join "`n"
    }

    $epicLabel = @($Story.labels) | Where-Object { $_ -like 'epic:*' } | Select-Object -First 1
    $epicText = ($Data.labels | Where-Object { $_.name -eq $epicLabel } | Select-Object -First 1).description

    return @"
> **$epicText** | Milestone: **$($Story.milestone)** | Story: **$(Get-StoryKey $Story.id)**

## User story
$($Story.story)

## Business value
$($Story.value)

## Acceptance criteria
$criteria

## Technical notes
$($Story.technicalNotes)

## Depends on
$deps

## Definition of done
- [ ] Implemented as a feature slice with tests at the right level (domain, handler, integration, component)
- [ ] Architecture tests and CI checks pass
- [ ] UI changes are keyboard accessible and responsive
- [ ] Docs or ADR updated when the change needs it
- [ ] Merged through a pull request that references this issue
"@
}

function New-GhIssue($Story, [string]$Body) {
    $tmp = New-TemporaryFile
    try {
        [System.IO.File]::WriteAllText($tmp.FullName, $Body, [System.Text.UTF8Encoding]::new($false))
        $ghArgs = @(
            'issue', 'create',
            '--repo', $Repo,
            '--title', ('{0} {1}' -f (Get-StoryKey $Story.id), $Story.title),
            '--body-file', $tmp.FullName,
            '--label', (@($Story.labels) -join ','),
            '--milestone', $Story.milestone
        )
        for ($attempt = 1; $attempt -le 3; $attempt++) {
            try {
                $out = Invoke-Gh $ghArgs
                return (@($out) | Select-Object -Last 1)
            }
            catch {
                if ($attempt -eq 3) { throw }
                Write-Warning "Attempt $attempt failed, retrying in $(5 * $attempt)s (possible rate limit)..."
                Start-Sleep -Seconds (5 * $attempt)
            }
        }
    }
    finally {
        Remove-Item -LiteralPath $tmp.FullName -Force -ErrorAction SilentlyContinue
    }
}

# ---------- 1. load and validate data ----------

Write-Step "Loading $DataFile"
if (-not (Test-Path -LiteralPath $DataFile)) { throw "Data file not found: $DataFile" }
$data = Get-Content -LiteralPath $DataFile -Raw -Encoding utf8 | ConvertFrom-Json
$stories = @($data.stories | Sort-Object id)
$msTitles = @($data.milestones | ForEach-Object { $_.title })
$labelNames = @($data.labels | ForEach-Object { $_.name })

$problems = [System.Collections.Generic.List[string]]::new()
$byId = @{}
foreach ($s in $stories) {
    $key = Get-StoryKey $s.id
    if ($byId.ContainsKey([int]$s.id)) { $problems.Add("$key is defined twice") }
    $byId[[int]$s.id] = $s
    if ([string]::IsNullOrWhiteSpace($s.milestone)) { $problems.Add("$key has no milestone") }
    elseif ($msTitles -notcontains $s.milestone) { $problems.Add("$key uses unknown milestone '$($s.milestone)'") }
    foreach ($l in @($s.labels)) {
        if ($labelNames -notcontains $l) { $problems.Add("$key uses unknown label '$l'") }
    }
    if (@($s.acceptanceCriteria).Count -eq 0) { $problems.Add("$key has no acceptance criteria") }
}
foreach ($s in $stories) {
    foreach ($d in @($s.dependsOn)) {
        if (-not $byId.ContainsKey([int]$d)) { $problems.Add("$(Get-StoryKey $s.id) depends on unknown story $d") }
    }
}
if ($problems.Count -gt 0) {
    $problems | ForEach-Object { Write-Host "  x $_" -ForegroundColor Red }
    throw "stories.json is invalid ($($problems.Count) problem(s)). Nothing was created."
}

$expected = @{}
foreach ($g in ($stories | Group-Object milestone)) { $expected[$g.Name] = $g.Count }

Write-Host ("{0} stories, {1} milestones, {2} labels. All stories have a milestone." -f $stories.Count, $msTitles.Count, $labelNames.Count) -ForegroundColor Green
foreach ($m in $msTitles) { Write-Host ("  {0,-36} {1,3} stories" -f $m, $expected[$m]) }

if ($DryRun) {
    Write-Step 'Dry run: preview of the first issue (nothing is sent to GitHub)'
    $first = $stories[0]
    Write-Host ('Title:      {0} {1}' -f (Get-StoryKey $first.id), $first.title)
    Write-Host ('Milestone:  {0}' -f $first.milestone)
    Write-Host ('Labels:     {0}' -f (@($first.labels) -join ', '))
    Write-Host ''
    Write-Host (New-IssueBody $first $byId $data)
    Write-Host "`nDry run finished. Run again without -DryRun to import." -ForegroundColor Yellow
    return
}

# ---------- 2. pre-flight checks ----------

Write-Step 'Checking GitHub CLI, login and repository'
if (-not (Get-Command gh -ErrorAction SilentlyContinue)) { throw 'GitHub CLI (gh) not found. Install it from https://cli.github.com and run gh auth login.' }
Invoke-Gh @('auth', 'status') | Out-Null
try { Invoke-Gh @('repo', 'view', $Repo, '--json', 'nameWithOwner') | Out-Null }
catch { throw "Repository '$Repo' not found or not accessible. Create it first (gh repo create $Repo --public) and check the name." }

if ($ProjectNumber -gt 0) {
    if (-not $ProjectOwner) { $ProjectOwner = $Repo.Split('/')[0] }
    try { Invoke-Gh @('project', 'view', "$ProjectNumber", '--owner', $ProjectOwner, '--format', 'json') | Out-Null }
    catch { throw "Cannot open project $ProjectNumber of '$ProjectOwner'. Check the number and owner. If the token lacks the project scope, run: gh auth refresh -s project" }
    Write-Host "Project $ProjectNumber of $ProjectOwner found. Issues will be added to it." -ForegroundColor Green
}
else {
    Write-Host 'No -ProjectNumber given: the project step is skipped.' -ForegroundColor Yellow
}

# ---------- 3. labels and milestones ----------

Write-Step 'Creating or updating labels'
foreach ($l in $data.labels) {
    Invoke-Gh @('label', 'create', $l.name, '--repo', $Repo, '--color', $l.color, '--description', $l.description, '--force') | Out-Null
    Write-Host "  label $($l.name)"
}

Write-Step 'Creating milestones'
$existingMs = @(ConvertFrom-GhJson (Invoke-Gh @('api', "repos/$Repo/milestones?state=all&per_page=100")))
foreach ($m in $data.milestones) {
    if (@($existingMs | Where-Object { $_.title -eq $m.title }).Count -gt 0) {
        Write-Host "  = $($m.title) (exists)"
    }
    else {
        Invoke-Gh @('api', "repos/$Repo/milestones", '-f', "title=$($m.title)", '-f', "description=$($m.description)") | Out-Null
        Write-Host "  + $($m.title)"
    }
}

# ---------- 4. issues ----------

Write-Step 'Reading existing issues'
$existing = @{}
$list = @(ConvertFrom-GhJson (Invoke-Gh @('issue', 'list', '--repo', $Repo, '--state', 'all', '--limit', '1000', '--json', 'number,title,url')))
foreach ($i in $list) {
    if ($i.title -match '^\[US-(\d{3})\]') { $existing[[int]$Matches[1]] = $i }
}
Write-Host "$($existing.Count) of $($stories.Count) stories already exist."

Write-Step 'Creating issues'
$created = 0; $skipped = 0
$failed = [System.Collections.Generic.List[string]]::new()
$projectFailed = [System.Collections.Generic.List[string]]::new()

foreach ($s in $stories) {
    $key = Get-StoryKey $s.id
    $url = $null

    if ($existing.ContainsKey([int]$s.id)) {
        $url = $existing[[int]$s.id].url
        $skipped++
        Write-Host "  = $key exists"
    }
    else {
        try {
            $body = New-IssueBody $s $byId $data
            $url = New-GhIssue $s $body
            $created++
            Write-Host "  + $key $($s.title)  [$($s.milestone)]"
        }
        catch {
            $failed.Add($key)
            Write-Warning "$key failed: $($_.Exception.Message)"
            continue
        }
        Start-Sleep -Milliseconds $DelayMs
    }

    if ($ProjectNumber -gt 0 -and $url) {
        try { Invoke-Gh @('project', 'item-add', "$ProjectNumber", '--owner', $ProjectOwner, '--url', $url) | Out-Null }
        catch {
            $projectFailed.Add($key)
            Write-Warning "$key could not be added to the project: $($_.Exception.Message)"
        }
    }
}

# ---------- 5. verification ----------

Write-Step 'Verifying the result'
$all = @(ConvertFrom-GhJson (Invoke-Gh @('issue', 'list', '--repo', $Repo, '--state', 'all', '--limit', '1000', '--json', 'number,title,milestone')))
$ours = @($all | Where-Object { $_.title -match '^\[US-\d{3}\]' })

$foundIds = @($ours | ForEach-Object { if ($_.title -match '^\[US-(\d{3})\]') { [int]$Matches[1] } })
$missing = @($stories | Where-Object { $foundIds -notcontains [int]$_.id } | ForEach-Object { Get-StoryKey $_.id })
$duplicates = @($foundIds | Group-Object | Where-Object { $_.Count -gt 1 } | ForEach-Object { Get-StoryKey $_.Name })
$noMilestone = @($ours | Where-Object { -not $_.milestone } | ForEach-Object { $_.title })

$actual = @{}
foreach ($i in $ours) {
    if ($i.milestone) { $actual[$i.milestone.title] = 1 + $(if ($actual.ContainsKey($i.milestone.title)) { $actual[$i.milestone.title] } else { 0 }) }
}

$ok = $true
foreach ($m in $msTitles) {
    $a = if ($actual.ContainsKey($m)) { $actual[$m] } else { 0 }
    $e = $expected[$m]
    $flag = if ($a -eq $e) { 'ok' } else { $ok = $false; 'MISMATCH' }
    Write-Host ("  {0,-36} {1,3} / {2,3}  {3}" -f $m, $a, $e, $flag)
}

if ($noMilestone.Count -gt 0) { $ok = $false; Write-Host "Issues without milestone:" -ForegroundColor Red; $noMilestone | ForEach-Object { Write-Host "  - $_" } }
if ($missing.Count -gt 0) { $ok = $false; Write-Host ("Missing stories: " + ($missing -join ', ')) -ForegroundColor Red }
if ($duplicates.Count -gt 0) { $ok = $false; Write-Host ("Duplicate stories: " + ($duplicates -join ', ')) -ForegroundColor Red }
if ($failed.Count -gt 0) { $ok = $false; Write-Host ("Failed to create: " + ($failed -join ', ') + ' (run the script again)') -ForegroundColor Red }

if ($ProjectNumber -gt 0) {
    try {
        $items = ConvertFrom-GhJson (Invoke-Gh @('project', 'item-list', "$ProjectNumber", '--owner', $ProjectOwner, '--limit', '1000', '--format', 'json'))
        $inProject = [int]$items.totalCount
        $flag = if ($inProject -ge $stories.Count) { 'ok' } else { $ok = $false; 'MISSING ITEMS (run the script again)' }
        Write-Host ("  Project items: {0} (expected at least {1})  {2}" -f $inProject, $stories.Count, $flag)
    }
    catch { Write-Warning "Could not count project items: $($_.Exception.Message)" }
    if ($projectFailed.Count -gt 0) { $ok = $false; Write-Host ("Not added to project: " + ($projectFailed -join ', ')) -ForegroundColor Red }
}

Write-Host ''
Write-Host ("Created {0}, skipped {1}, failed {2}." -f $created, $skipped, $failed.Count)
if ($ok) {
    Write-Host 'Import complete and verified: every story exists and has a milestone.' -ForegroundColor Green
}
else {
    Write-Host 'Import finished with problems. See above and run the script again; it only fills the gaps.' -ForegroundColor Red
    exit 1
}
