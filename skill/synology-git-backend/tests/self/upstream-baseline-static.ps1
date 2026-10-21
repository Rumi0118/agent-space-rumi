#requires -Version 5.1
# v2.21.0 static contract: the upstream baseline rule is implemented in the script and documented; version is consistent.
$ErrorActionPreference = 'Stop'
$assetRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
function Read-AssetText($n) { Get-Content -LiteralPath (Join-Path $assetRoot $n) -Raw -Encoding UTF8 }
$tool = 'synology-git-' + 'backend'
$ps1 = Read-AssetText ($tool + '.ps1'); $readme = Read-AssetText 'README.md'; $skill = Read-AssetText 'SKILL.md'
$fail = $false
function Need($ok, $msg) { if (-not $ok) { Write-Host "FAIL: $msg"; $script:fail = $true } }
Need ($ps1 -match '(?m)^# ' + [regex]::Escape($tool + '.ps1') + '\s+\(v2\.(2[1-9]|[3-9]\d)\.\d+\)') 'ps1 header not >= v2.21.0'
Need ($ps1 -match "version\s*=\s*'2\.(2[1-9]|[3-9]\d)\.\d+'") 'describe version not >= 2.21.0'
Need ($skill -match '(?m)^version:\s*v2\.(2[1-9]|[3-9]\d)\.\d+\s*$') 'SKILL.md frontmatter not >= v2.21.0'
Need ($ps1 -match "'fetch-upstream-ref'") 'fetch-upstream-ref not in the script'
Need ($ps1 -match "capabilities\s*=\s*@\([^)]*'fetch-upstream-ref'") 'fetch-upstream-ref missing from describe capabilities'
Need ($ps1 -match '(?m)^\s*\[string\]\$Commit,?') 'param $Commit missing'
Need ($ps1 -match '(?m)^\s*\[string\]\$LocalRepo,?') 'param $LocalRepo missing'
Need ($ps1 -like '*upstream-baseline.ps1*') 'script does not load upstream-baseline.ps1'
foreach ($f in @('Test-CommitPublished', 'Invoke-UpstreamDiffPaths', 'Invoke-UpstreamRevParse', 'Invoke-UpstreamLog', 'Invoke-FetchUpstreamRef', 'Get-PublishedHint')) {
    Need ($ps1 -like "*$f*") "script does not call $f"
}
Need (Test-Path -LiteralPath (Join-Path $assetRoot 'upstream-baseline.ps1')) 'upstream-baseline.ps1 missing'
foreach ($doc in @(@('README.md', $readme), @('SKILL.md', $skill))) {
    $n = $doc[0]; $t = $doc[1]
    foreach ($s in @('Upstream baseline rule', 'verify-published -Commit', 'fetch-upstream-ref', 'NOT PUSHED TO UPSTREAM', 'MAIN TREE LAGS UPSTREAM', 'v2.21.0', 'refs/sgb/upstream')) {
        Need ($t -like "*$s*") "$n missing '$s'"
    }
}
# AC1: each doc has a section whose heading is `Upstream baseline rule`, and that section states the three judgements
foreach ($doc in @(@('README.md', $readme), @('SKILL.md', $skill))) {
    $dn = $doc[0]; $dt = $doc[1] -replace "`r", ''
    $m = [regex]::Match($dt, '(?ms)^#{1,6}[ \t]+Upstream baseline rule[ \t]*$(.*?)(?=^#{1,6}[ \t]|\z)')
    Need $m.Success "$dn has no section whose heading is 'Upstream baseline rule'"
    if ($m.Success) {
        foreach ($term in @('\u5df2\u767c\u5e03|published', '\u8b8a\u66f4\u4e86\u54ea\u4e9b\u8def\u5f91|which paths changed', '\u6539\u52d5\u524d\u57fa\u6e96|state before the change', '\u4e0a\u6e38 commit|upstream commit', 'NAS \u4e3b\u6a39|NAS main tree', '\u5de5\u4f5c\u6a94|working files')) {
            Need ($m.Groups[1].Value -match $term) "$dn section 'Upstream baseline rule' lacks '$term'"
        }
    }
}
# every action the script's ValidateSet lists is documented in both docs (C09 sibling check for the new action)
Need ($readme -match 'fetch-upstream-ref' -and $skill -match 'fetch-upstream-ref') 'new action undocumented'
# the TempWorktree publish prints the hint
Need ($ps1 -like '*Get-PublishedHint*') 'TempWorktree publish does not print the published-sha hint'
if ($fail) { exit 1 }
Write-Host 'PASS'
exit 0
