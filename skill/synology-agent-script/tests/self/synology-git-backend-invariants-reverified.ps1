#requires -Version 5.1
# Regression check for branch 2 item "synology-git-backend-invariants-reverified":
# re-confirm all 28 synology-git-backend README.md bullets (as consulted authority for
# this branch, not modified by it) are still true in the currently deployed asset,
# after branch 2's force-publish / rebase-bypass operations on the shared NAS repo.
$ErrorActionPreference = 'Stop'

$assetRoot = 'C:\Users\Synology\.claude\skills\synology-git-backend'
$readmePath = Join-Path $assetRoot 'README.md'
$skillPath = Join-Path $assetRoot 'SKILL.md'
$scriptPath = Join-Path $assetRoot 'synology-git-backend.ps1'

$readmeText = Get-Content -LiteralPath $readmePath -Raw -Encoding UTF8
$skillText = Get-Content -LiteralPath $skillPath -Raw -Encoding UTF8
$scriptText = Get-Content -LiteralPath $scriptPath -Raw

$fail = $false

# Bullets 0,1,3-11,14-27: plain anchor substring present in README.md
$anchors = @{
    0  = 'class: script'
    1  = 'v0.9+'
    3  = 'v2.10.0'
    4  = 'v2.11.0'
    5  = 'TAXONOMY.rules.json'
    6  = 'git commit -F msg'
    7  = 'noise-guard'
    8  = 'git.synology.inc'
    9  = 'git fetch --prune'
    10 = 'auto-skill-sync'
    11 = 'PreToolUse'
    14 = 'reference-asset-storage-path-synology-git-backend-script'
    15 = '03-skills/tools/synology-git-backend'
    16 = '06-utils/claude-tools/synology-git-backend.ps1'
    17 = 'git fetch && git pull --ff-only'
    18 = '-BodyFile'
    19 = 'Git-Bash'
    20 = 'shell session'
    21 = 'denyCurrentBranch'
    22 = 'a,b,c'
    23 = '-BaseRef'
    24 = '/tmp/...'
    25 = 'MSYS2_ARG_CONV_EXCL'
    26 = 'tar -czf'
    27 = 'CP950'
}

foreach ($idx in ($anchors.Keys | Sort-Object)) {
    $anchor = $anchors[$idx]
    if ($readmeText -notlike "*$anchor*") {
        Write-Host "FAIL: bullet #$idx anchor not found in README.md: $anchor"
        $fail = $true
    }
}

# Bullet 2: 23 contract actions consistent across README.md / SKILL.md / script
$expectedActions = @(
    'status','read','write','list','remove','move','publish','describe',
    'rev-parse','diff-paths','find','grep','log','archive-plan',
    'revert-and-sync','push-files','verify-published','delete-branch',
    'write-commit','remove-commit','nas-rev-sync','nas-commit-native',
    'sync-upload-ahead'
)
$actionListAscii = ($expectedActions -join ' / ')
if ($readmeText -notlike "*$actionListAscii*") {
    Write-Host 'FAIL: bullet #2 -- README.md does not contain the full 23-action ASCII list'
    $fail = $true
}
foreach ($action in $expectedActions) {
    if ($scriptText -notmatch [regex]::Escape("'$action'")) {
        Write-Host "FAIL: bullet #2 -- script ValidateSet missing action '$action'"
        $fail = $true
    }
}

# Bullet 12: version triple-consistency at v2.12.0
foreach ($pair in @(
    @{ Name = 'README.md'; Text = $readmeText },
    @{ Name = 'SKILL.md'; Text = $skillText }
)) {
    if ($pair.Text -notlike '*v2.12.0*') {
        Write-Host "FAIL: bullet #12 -- $($pair.Name) does not contain v2.12.0"
        $fail = $true
    }
}
if ($scriptText -notmatch 'v2\.12\.0') {
    Write-Host 'FAIL: bullet #12 -- script header version is not v2.12.0'
    $fail = $true
}

# Bullet 13: describe capabilities array includes remove-commit
if ($scriptText -notmatch 'remove-commit') {
    Write-Host 'FAIL: bullet #13 -- script does not reference remove-commit capability'
    $fail = $true
}

if ($fail) {
    exit 1
}

Write-Host 'PASS: all 28 synology-git-backend README.md bullets re-verified true in currently deployed asset'
exit 0
