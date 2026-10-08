# docs: SKILL.md carries v1.17.0 and no stale dual-copy / union / PSScriptRoot-data statements.
. "$PSScriptRoot\_common.ps1"
$s = Get-Content (Join-Path $script:SkillDir 'SKILL.md') -Raw
Assert-True ($s -match '(?m)^version: v1\.17\.0') 'SKILL.md version v1.17.0'
Assert-True ($s -notmatch 'exist as two separate copies') 'no dual-copy limitation'
Assert-True ($s -notmatch 'taking the union of both') 'no union-count statement'
Assert-True ($s -notmatch 'Split-Path \$SCRIPT_DIR -Parent') 'no parent-derived DATA_DIR statement'
Assert-True ($s -notmatch 'asset-storage-path') 'no asset-storage-path lookup for the code dir'
Assert-True ($s -match 'PL_DATA_DIR') 'SKILL.md documents PL_DATA_DIR'
Assert-True ($s -match 'Get-PLRuleCount') 'SKILL.md documents Get-PLRuleCount'
Assert-True ($s -match 'PreToolUse registration') 'SKILL.md notes PreToolUse registration fact'
foreach ($f in 'SKILL.md','README.md') {
    $t = Get-Content (Join-Path $script:SkillDir $f) -Raw
    Assert-True (-not ($t -match '[\x00-\x08\x0B\x0C\x0E-\x1F]')) "$f has no control characters (corrupted escapes)"
}
Exit-Result
