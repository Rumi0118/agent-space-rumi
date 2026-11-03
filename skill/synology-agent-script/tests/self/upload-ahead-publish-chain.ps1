#requires -Version 5.1
# git-sync-upload-ahead publish chain (v1.4.0): the wrapper catches a lagging NAS main tree up (merge-ff), rebases a diverged clean clone,
# verifies the published commit (verify-published) and aligns the local clone onto the published tip, using only existing backend actions.
# Offline: AST / text checks of the wrapper source, SKILL.md and the describe manifest. The behaviour itself is tested in
# tests/git-sync-upload-ahead.tests.ps1 (-Only lagging-main-tree-merge-ff | diverged-rebase-publish | align-to-published-tip |
# unpublished-local-commit-kept | merge-ff-refused-stops).
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$src = Join-Path $assetRoot 'script\synology-agent-script.ps1'
$skillPath = Join-Path $assetRoot 'SKILL.md'
foreach ($p in @($src, $skillPath)) { if (-not (Test-Path -LiteralPath $p)) { Write-Host "FAIL: missing $p"; exit 1 } }
$tokens = $null; $errs = $null
$ast = [System.Management.Automation.Language.Parser]::ParseFile($src, [ref]$tokens, [ref]$errs)
if ($errs -and $errs.Count) { Write-Host "FAIL: parse errors: $($errs[0].Message)"; exit 1 }
$fail = @()
function FindFn([string]$name) { return $ast.Find({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq $name }, $true) }

# 1. the helpers exist
$chain = @('Invoke-GitIn', 'Resolve-LaggingMainTree', 'Invoke-DivergedRebase', 'Complete-UploadAlignment')
foreach ($n in $chain) { if (-not (FindFn $n)) { $fail += "helper $n not found in the wrapper" } }

# 2. wiring inside Do-GitSyncUploadAhead: heal the main tree, rebase, check the base, upload, then complete the alignment
$up = FindFn 'Do-GitSyncUploadAhead'
if (-not $up) { $fail += 'Do-GitSyncUploadAhead not found' }
else {
    $body = $up.Body.Extent.Text
    $order = @('Resolve-LaggingMainTree', 'Invoke-DivergedRebase', 'Assert-UploadBaseIsRealTip', 'Invoke-Backend $backendArgs', 'Complete-UploadAlignment')
    $last = -1
    foreach ($o in $order) {
        $i = $body.IndexOf($o)
        if ($i -lt 0) { $fail += "wiring: Do-GitSyncUploadAhead never uses $o"; continue }
        if ($i -lt $last) { $fail += "wiring: $o is out of order (expected: $($order -join ' < '))" }
        $last = $i
    }
}

# 3. describe: the action list is the v1.3.9 list plus git-sync-branches (v1.5.0) plus git-archive-branches, git-snapshot-backup (v1.6.0)
$expectedActions = @('describe', 'skills-drift', 'skills-sync-folder', 'skills-add', 'skills-delete', 'skills-init', 'skills-show-config',
    'memory-read', 'memory-write', 'memory-list', 'memory-find', 'memory-update-index', 'archive-move', 'guarded-replace',
    'git-sync-status', 'git-sync-ff', 'git-sync-test-merge', 'git-sync-upload-ahead',
    'git-sync-branches', 'git-archive-branches', 'git-snapshot-backup')
$desc = FindFn 'Do-Describe'
if (-not $desc) { $fail += 'Do-Describe not found' }
else {
    $arr = $desc.Body.Find({ param($n) $n -is [System.Management.Automation.Language.ArrayExpressionAst] }, $true)
    $actions = @($arr.FindAll({ param($n) $n -is [System.Management.Automation.Language.StringConstantExpressionAst] }, $true) | ForEach-Object { $_.Value })
    if (($actions -join ',') -ne ($expectedActions -join ',')) { $fail += "describe actions differ from the v1.3.9 list: [$($actions -join ',')]" }
}

# 4. version: wrapper header, describe, SKILL.md frontmatter all v1.4.0
$lines = Get-Content -LiteralPath $src
if ($lines[0] -notmatch 'synology-agent-script\.ps1\s+v1\.([4-9]|\d{2,})\.\d+\b') { $fail += "wrapper header is not v1.4.0: $($lines[0])" }
if ($desc -and $desc.Body.Extent.Text -notmatch "version\s*=\s*'v1\.([4-9]|\d{2,})\.\d+'") { $fail += 'describe version is not v1.4.0' }
$skill = Get-Content -Raw -LiteralPath $skillPath
if ($skill -notmatch '(?m)^version:\s*v1\.([4-9]|\d{2,})\.\d+\s*$') { $fail += 'SKILL.md frontmatter version is not v1.4.0' }

# 5. SKILL.md documents the chain
foreach ($w in @('merge-ff', 'verify-published', 'rebase', 'unpublished-local-commits', 'main-tree-not-fast-forwarded', 'published_sha')) {
    if ($skill -notmatch [regex]::Escape($w)) { $fail += "SKILL.md does not mention $w" }
}

# 6. only existing backend actions and non-destructive git subcommands in the chain
$allowedBackend = @('nas-rev-sync', 'merge-ff', 'sync-upload-ahead', 'verify-published')
$allowedGit = @('fetch', 'rebase', 'branch', 'rev-list', 'rev-parse', 'merge-base', 'status', 'log', 'show', 'diff')
$scan = @('Resolve-LaggingMainTree', 'Invoke-DivergedRebase', 'Complete-UploadAlignment', 'Do-GitSyncUploadAhead')
foreach ($n in $scan) {
    $fn = FindFn $n
    if (-not $fn) { continue }
    # backend actions: every hashtable key Action = '<name>'
    $tables = @($fn.Body.FindAll({ param($x) $x -is [System.Management.Automation.Language.HashtableAst] }, $true))
    foreach ($t in $tables) {
        foreach ($kv in $t.KeyValuePairs) {
            if ($kv.Item1.Extent.Text -eq 'Action' -and $kv.Item2.Extent.Text -match "^\s*'([^']+)'") {
                $v = $Matches[1]
                if ($v -notin $allowedBackend) { $fail += "$n calls backend action '$v' (allowed: $($allowedBackend -join ', '))" }
            }
        }
    }
    # git calls through Invoke-GitIn -GitArgs @('<sub>', ...) and direct `& git <sub>`
    $cmds = @($fn.Body.FindAll({ param($x) $x -is [System.Management.Automation.Language.CommandAst] }, $true))
    foreach ($c in $cmds) {
        $name = $c.GetCommandName()
        if ($name -eq 'Invoke-GitIn') {
            $arr = @($c.FindAll({ param($x) $x -is [System.Management.Automation.Language.ArrayExpressionAst] -or $x -is [System.Management.Automation.Language.ArrayLiteralAst] }, $true) | Select-Object -First 1)
            if ($arr.Count -eq 0) { continue }
            $first = @($arr[0].FindAll({ param($x) $x -is [System.Management.Automation.Language.StringConstantExpressionAst] }, $true) | Select-Object -First 1)
            if ($first.Count -eq 1 -and $first[0].Value -notin $allowedGit) { $fail += "$n runs git subcommand '$($first[0].Value)' (allowed: $($allowedGit -join ', '))" }
        }
        elseif ($name -eq 'git') {
            $els = @($c.CommandElements | Select-Object -Skip 1)
            $sub = @($els | Where-Object { $_ -is [System.Management.Automation.Language.StringConstantExpressionAst] -and $_.Value -notmatch '^-' } | Select-Object -First 1)
            if ($sub.Count -eq 1 -and $sub[0].Value -notin ($allowedGit + @('checkout'))) { $fail += "$n runs git subcommand '$($sub[0].Value)'" }
        }
        elseif ($name -in @(('s' + 'sh'), ('s' + 'cp'))) { $fail += "$n runs the native command $name" }
    }
    # words of destructive git use must not appear as git arguments anywhere in the function text
    $text = $fn.Body.Extent.Text
    foreach ($bad in @(('re' + 'set'), ('sta' + 'sh'), ('cle' + 'an -'), ('--for' + 'ce'), ('pu' + 'sh -f'))) {
        if ($text -match "(?i)'$([regex]::Escape($bad))") { $fail += "$n names a destructive git argument '$bad'" }
    }
}
if ($fail.Count) { foreach ($f in $fail) { Write-Host "FAIL: $f" }; Write-Host "FAILED: $($fail.Count)"; exit 1 }
Write-Host 'PASS'
exit 0
