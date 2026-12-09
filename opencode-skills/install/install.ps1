<#
.SYNOPSIS
    Installs or refreshes the global OpenCode skills from their upstream repositories.

.DESCRIPTION
    Re-clones every source repository (shallow) into a local cache, copies the curated
    selection into the global skills directory, and re-applies the local patches that
    upstream does not ship:

      1. Superpowers cross-reference rewrite: "superpowers:<skill>" -> "<skill>"
         so references resolve as plain global skill IDs.
      2. Windows path notes are NOT patched into upstream files; see README.md.

    Run from anywhere. Safe to re-run: it overwrites managed skill folders and leaves
    skills you authored yourself untouched.

.PARAMETER SkillsRoot
    Global skills directory. Defaults to ~/.config/opencode/skills.

.PARAMETER CacheDir
    Where upstream repositories are cloned. Defaults to .cache next to this script.

.PARAMETER SkipClone
    Reuse the existing repository cache instead of fetching updates.

.EXAMPLE
    pwsh -File update-skills.ps1

.EXAMPLE
    pwsh -File update-skills.ps1 -SkipClone
#>
[CmdletBinding()]
param(
    [string] $SkillsRoot = (Join-Path $HOME '.config\opencode\skills'),
    [string] $CacheDir,
    [switch] $SkipClone
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not $CacheDir) {
    $CacheDir = Join-Path $HOME '.cache\opencode-skills'
}

# ---------------------------------------------------------------------------
# Manifest: one entry per upstream repository, with the curated selection.
#   From : path inside the repository. A trailing wildcard means "every
#          sub-directory of this folder that contains a SKILL.md".
#   To   : target folder name under the skills root.
# ---------------------------------------------------------------------------
$sources = @(
    @{
        Repo  = 'obra/superpowers'
        Items = @(
            @{ From = 'skills/*'; To = '*' }
        )
    }
    @{
        Repo  = 'mattpocock/skills'
        Items = @(
            @{ From = 'skills/engineering/code-review';      To = 'code-review' }
            @{ From = 'skills/engineering/domain-modeling';  To = 'domain-modeling' }
            @{ From = 'skills/engineering/pr';               To = 'pr' }
            @{ From = 'skills/engineering/research';         To = 'research' }
            @{ From = 'skills/engineering/to-spec';          To = 'to-spec' }
            @{ From = 'skills/engineering/to-tickets';       To = 'to-tickets' }
            @{ From = 'skills/productivity/grilling';        To = 'grilling' }
            @{ From = 'skills/productivity/grill-me';        To = 'grill-me' }
        )
    }
    @{
        Repo  = 'Nutlope/hallmark'
        Items = @(
            @{ From = 'skills/hallmark'; To = 'hallmark' }
        )
    }
    @{
        Repo  = 'pbakaus/impeccable'
        Items = @(
            @{ From = '.opencode/skills/impeccable'; To = 'impeccable' }
        )
    }
    @{
        # Folder is skills/taste-skill, but the skill ID comes from frontmatter:
        # name: design-taste-frontend. Installed under that ID so @-invocation matches.
        Repo  = 'Leonxlnx/taste-skill'
        Items = @(
            @{ From = 'skills/taste-skill'; To = 'design-taste-frontend' }
        )
    }
    @{
        Repo  = 'chiruu12/OSS-Skills'
        Items = @(
            @{ From = 'skills/*'; To = '*' }
        )
    }
    @{
        Repo  = 'abullaisi/upwork-skills'
        Items = @(
            @{ From = 'upwork-client-messenger';      To = 'upwork-client-messenger' }
            @{ From = 'upwork-invitation-responder';  To = 'upwork-invitation-responder' }
            @{ From = 'upwork-job-qualifier';         To = 'upwork-job-qualifier' }
            @{ From = 'upwork-profile-optimizer';     To = 'upwork-profile-optimizer' }
            @{ From = 'upwork-proposal-writer';       To = 'upwork-proposal-writer' }
        )
    }
    @{
        Repo  = 'alvindemesadev/boring-engineering'
        Items = @(
            @{ From = '.'; To = 'boring-engineering' }
        )
    }
    @{
        # Documents, decks, brand assets, browser verification. Apache-2.0 per skill.
        # Office skills need Python helpers (python-pptx, python-docx, openpyxl, pypdf).
        Repo  = 'anthropics/skills'
        Items = @(
            @{ From = 'skills/frontend-design';  To = 'frontend-design' }
            @{ From = 'skills/pptx';             To = 'pptx' }
            @{ From = 'skills/docx';             To = 'docx' }
            @{ From = 'skills/xlsx';             To = 'xlsx' }
            @{ From = 'skills/pdf';              To = 'pdf' }
            @{ From = 'skills/webapp-testing';   To = 'webapp-testing' }
            @{ From = 'skills/canvas-design';    To = 'canvas-design' }
            @{ From = 'skills/brand-guidelines'; To = 'brand-guidelines' }
            @{ From = 'skills/theme-factory';    To = 'theme-factory' }
        )
    }
    @{
        # Security. OpenCode-native and MIT.
        Repo  = 'waybarrios/opencode-power-pack'
        Items = @(
            @{ From = 'skills/security-review';        To = 'security-review' }
            @{ From = 'skills/security-threat-model';  To = 'security-threat-model' }
            @{ From = 'skills/insecure-defaults';      To = 'insecure-defaults' }
            @{ From = 'skills/differential-review';    To = 'differential-review' }
            @{ From = 'skills/sharp-edges';            To = 'sharp-edges' }
            @{ From = 'skills/semgrep';                To = 'semgrep' }
        )
    }
    @{
        # Engineering breadth: a11y, perf, API design, CI/CD, release. MIT.
        Repo  = 'addyosmani/agent-skills'
        Items = @(
            @{ From = 'skills/accessibility-engineering'; To = 'accessibility-engineering' }
            @{ From = 'skills/performance-optimization';  To = 'performance-optimization' }
            @{ From = 'skills/api-and-interface-design';  To = 'api-and-interface-design' }
            @{ From = 'skills/ci-cd-and-automation';      To = 'ci-cd-and-automation' }
            @{ From = 'skills/shipping-and-launch';       To = 'shipping-and-launch' }
        )
    }
    @{
        # Marketing: copy, launch campaign, analytics. MIT.
        Repo  = 'coreyhaines31/marketingskills'
        Items = @(
            @{ From = 'skills/copywriting'; To = 'copywriting' }
            @{ From = 'skills/launch';      To = 'launch' }
            @{ From = 'skills/analytics';   To = 'analytics' }
        )
    }
    @{
        # Official shadcn skill. Large repo: sparse checkout to skills/.
        Repo   = 'shadcn-ui/ui'
        Sparse = 'skills'
        Items  = @(
            @{ From = 'skills/shadcn'; To = 'shadcn' }
        )
    }
    @{
        Repo  = 'currents-dev/playwright-best-practices-skill'
        Items = @(
            @{ From = 'playwright-best-practices'; To = 'playwright-best-practices' }
        )
    }
    @{
        # Video: HTML/React to MP4. Apache-2.0. Clone with --sparse (repo is ~570 MB).
        Repo  = 'heygen-com/hyperframes'
        Sparse = 'skills'
        Items = @(
            @{ From = 'skills/hyperframes'; To = 'hyperframes' }
            @{ From = 'skills/media-use';   To = 'media-use' }
        )
    }
)

# Folders inside a skill that are never useful at runtime.
$excludeDirs = @('.git', 'node_modules', '.cache')

function Write-Step {
    param([string] $Message)
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Get-RepoCachePath {
    param([string] $Repo)
    $leaf = $Repo -replace '/', '__'
    return (Join-Path $CacheDir $leaf)
}

function Update-RepoCache {
    param(
        [string] $Repo,
        [string] $Sparse
    )

    $path = Get-RepoCachePath -Repo $Repo

    if ($SkipClone) {
        if (-not (Test-Path $path)) {
            throw "Cache miss for $Repo at $path and -SkipClone was specified."
        }
        return $path
    }

    if (Test-Path (Join-Path $path '.git')) {
        Write-Step "Updating $Repo"
        git -C $path fetch --depth 1 --quiet origin
        if ($LASTEXITCODE -ne 0) { throw "git fetch failed for $Repo" }
        git -C $path reset --hard --quiet FETCH_HEAD
        if ($LASTEXITCODE -ne 0) { throw "git reset failed for $Repo" }
    }
    elseif ($Sparse) {
        # Large repositories: fetch trees only, then materialise one folder.
        Write-Step "Cloning $Repo (sparse: $Sparse)"
        if (Test-Path $path) { Remove-Item $path -Recurse -Force }
        git clone --depth 1 --filter=blob:none --sparse --quiet "https://github.com/$Repo.git" $path
        if ($LASTEXITCODE -ne 0) { throw "git clone failed for $Repo" }
        git -C $path sparse-checkout set $Sparse
        if ($LASTEXITCODE -ne 0) { throw "git sparse-checkout failed for $Repo" }
    }
    else {
        Write-Step "Cloning $Repo"
        if (Test-Path $path) { Remove-Item $path -Recurse -Force }
        git clone --depth 1 --quiet "https://github.com/$Repo.git" $path
        if ($LASTEXITCODE -ne 0) { throw "git clone failed for $Repo" }
    }

    return $path
}

function Remove-WithRetry {
    param(
        [string] $Path,
        [int]    $Attempts = 6
    )

    for ($attempt = 1; $attempt -le $Attempts; $attempt++) {
        try {
            Remove-Item -LiteralPath $Path -Recurse -Force -ErrorAction Stop
            return $true
        }
        catch {
            if ($attempt -eq $Attempts) { return $false }
            Start-Sleep -Milliseconds (250 * $attempt)
        }
    }
    return $false
}

function Copy-SkillTree {
    param(
        [string] $Source,
        [string] $Destination
    )

    $sourceRoot = (Resolve-Path $Source).Path
    $stagingRoot = Join-Path $HOME '.cache\opencode-skills\.staging'
    if (-not (Test-Path $stagingRoot)) {
        New-Item -ItemType Directory -Path $stagingRoot -Force | Out-Null
    }
    $staging = Join-Path $stagingRoot (Split-Path $Destination -Leaf)

    # Build the new tree beside the target first, so a locked file can never
    # leave a half-deleted skill behind.
    if (Test-Path $staging) { [void](Remove-WithRetry $staging) }
    New-Item -ItemType Directory -Path $staging -Force | Out-Null

    Get-ChildItem -LiteralPath $sourceRoot -Recurse -Force -File | ForEach-Object {
        $relative = $_.FullName.Substring($sourceRoot.Length).TrimStart('\', '/')
        $segments = $relative -split '[\\/]'
        if ($segments | Where-Object { $excludeDirs -contains $_ }) { return }

        $target = Join-Path $staging $relative
        $parent = Split-Path $target -Parent
        if (-not (Test-Path $parent)) {
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
        }
        Copy-Item -LiteralPath $_.FullName -Destination $target -Force
    }

    if (-not (Test-Path $Destination)) {
        Move-Item -LiteralPath $staging -Destination $Destination
        return
    }

    if (Remove-WithRetry $Destination) {
        Move-Item -LiteralPath $staging -Destination $Destination
        return
    }

    # Still locked (antivirus or an indexer holding a handle). Overwrite in place
    # rather than deleting, so the installed skill stays usable.
    Write-Warning "Locked, merging over the top: $Destination"
    Copy-Item -Path (Join-Path $staging '*') -Destination $Destination -Recurse -Force
    [void](Remove-WithRetry $staging)
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------
if (-not (Test-Path $SkillsRoot)) {
    New-Item -ItemType Directory -Path $SkillsRoot -Force | Out-Null
}
if (-not (Test-Path $CacheDir)) {
    New-Item -ItemType Directory -Path $CacheDir -Force | Out-Null
}

$installed = @{}
$superpowersIds = New-Object System.Collections.Generic.List[string]

foreach ($source in $sources) {
    $sparse = if ($source.ContainsKey('Sparse')) { $source.Sparse } else { $null }
    $repoPath = Update-RepoCache -Repo $source.Repo -Sparse $sparse

    foreach ($item in $source.Items) {
        $from = Join-Path $repoPath $item.From

        if ($item.From.EndsWith('/*')) {
            $parent = Split-Path $from -Parent
            $candidates = Get-ChildItem -LiteralPath $parent -Directory |
                Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') }

            foreach ($candidate in $candidates) {
                $id = $candidate.Name
                Copy-SkillTree -Source $candidate.FullName -Destination (Join-Path $SkillsRoot $id)
                $installed[$id] = $source.Repo
                if ($source.Repo -eq 'obra/superpowers') { $superpowersIds.Add($id) }
            }
            continue
        }

        if (-not (Test-Path $from)) {
            throw "Missing source path: $from (repo $($source.Repo))"
        }

        $id = $item.To
        Copy-SkillTree -Source $from -Destination (Join-Path $SkillsRoot $id)
        $installed[$id] = $source.Repo
    }
}

# ---------------------------------------------------------------------------
# Patch: Superpowers cross-references use a "superpowers:<id>" namespace that
# only exists when the plugin is installed. Rewrite to bare global skill IDs.
# The colon makes this safe: it never touches "docs/superpowers/" or
# ".superpowers/sdd/" paths.
# ---------------------------------------------------------------------------
Write-Step 'Patching Superpowers cross-references'

$idSet = [System.Collections.Generic.HashSet[string]]::new([string[]]$superpowersIds)
$evaluator = [System.Text.RegularExpressions.MatchEvaluator] {
    param($match)
    if ($idSet.Contains($match.Groups[1].Value)) { return $match.Groups[1].Value }
    return $match.Value
}

$patchedFiles = 0
foreach ($id in $superpowersIds) {
    $skillDir = Join-Path $SkillsRoot $id
    Get-ChildItem -LiteralPath $skillDir -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Extension -in '.md', '.txt' } |
        ForEach-Object {
        $text = [System.IO.File]::ReadAllText($_.FullName)
        $updated = [regex]::Replace($text, 'superpowers:([a-z0-9][a-z0-9-]*)', $evaluator)
        if ($updated -ne $text) {
            [System.IO.File]::WriteAllText($_.FullName, $updated, (New-Object System.Text.UTF8Encoding($false)))
            $patchedFiles++
        }
    }
}

# ---------------------------------------------------------------------------
# Personal skills and global rules (repo-only; not part of the upstream manifest)
# ---------------------------------------------------------------------------
$repoRoot = Split-Path $PSScriptRoot -Parent

$localSkills = Join-Path $repoRoot 'local-skills'
if (Test-Path $localSkills) {
    Write-Step 'Installing personal skills'
    Get-ChildItem -LiteralPath $localSkills -Directory |
        Where-Object { Test-Path (Join-Path $_.FullName 'SKILL.md') } |
        ForEach-Object {
            Copy-SkillTree -Source $_.FullName -Destination (Join-Path $SkillsRoot $_.Name)
            $installed[$_.Name] = 'local'
        }
}

$configRoot = Split-Path $SkillsRoot -Parent
$agentsSource = Join-Path $repoRoot 'AGENTS.md'
$agentsTarget = Join-Path $configRoot 'AGENTS.md'
if ((Test-Path $agentsSource) -and -not (Test-Path $agentsTarget)) {
    Copy-Item -LiteralPath $agentsSource -Destination $agentsTarget
    Write-Step "Wrote $agentsTarget"
}
elseif (Test-Path $agentsTarget) {
    Write-Step "Left existing $agentsTarget in place"
}

# ---------------------------------------------------------------------------
# Report
# ---------------------------------------------------------------------------
Write-Step 'Result'

$managed = $installed.Keys | Sort-Object
foreach ($id in $managed) {
    $skillFile = Join-Path $SkillsRoot "$id\SKILL.md"
    if (Test-Path $skillFile) {
        Write-Host ("  ok    {0,-32} {1}" -f $id, $installed[$id])
    }
    else {
        Write-Warning ("  MISSING SKILL.md: {0}" -f $id)
    }
}

Write-Host ''
Write-Host ("Installed skills : {0}" -f $managed.Count)
Write-Host ("Patched files    : {0}" -f $patchedFiles)
Write-Host ("Skills root      : {0}" -f $SkillsRoot)
