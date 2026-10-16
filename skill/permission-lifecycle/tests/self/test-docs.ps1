# docs: SKILL.md carries v1.21.0 and no stale dual-copy / union / PSScriptRoot-data statements.
. "$PSScriptRoot\_common.ps1"
$s = Get-Content (Join-Path $script:SkillDir 'SKILL.md') -Raw
Assert-True ($s -match '(?m)^version: v1.22.0') 'SKILL.md version v1.22.0'
# v1.21.2: the command's completion report carries exactly two counts, each with its definition.
$cmd = Join-Path $script:SkillDir '..\..\commands\permissions-organize.md'
if (Test-Path $cmd) {
    $r = Get-Content $cmd -Raw -Encoding UTF8
    $tpl = [regex]::Match($r, '(?s)## Completion report.*?```(.*?)```').Groups[1].Value
    Assert-True ($tpl -match 'processed this run: <N>') 'report template has processed-this-run count'
    Assert-True ($tpl -match 'remaining unprocessed: <M>') 'report template has remaining-unprocessed count'
    Assert-True ($tpl -notmatch 'before -> after') 'report template drops before->after rule counts'
    Assert-True ($tpl -notmatch 'changes in total') 'report template drops the changes-in-total footer'
    Assert-True ($r -match 'Counting rules') 'command defines what each count includes'
    # v1.21.3: the remaining line also lists the unprocessed log entry count ([one-off] + [UNCHECKABLE]).
    Assert-True ($tpl -match 'remaining unprocessed: <M>[^\r\n]*unprocessed log entries: <L> \(one-off <a>, \[UNCHECKABLE\] <b>\)') 'remaining line carries the unprocessed log entry count by class'
    Assert-True ($r -match '`unprocessed log entries` = [^\r\n]*\[one-off\][^\r\n]*\[UNCHECKABLE\]') 'counting rules define unprocessed log entries as one-off + UNCHECKABLE'
    Assert-True ($r -notmatch 'log entry counts or a changes-in-total') 'log entry count is no longer prohibited'
}
Assert-True ($s -match 'closed decision table') 'SKILL.md C-3 has the closed decision table'
Assert-True ($s -match 'accept-pattern' -and $s -match 'list-accepted' -and $s -match 'accepted-prompts\.json') 'SKILL.md documents accepted prompts and their verbs'
Assert-True ($s -match 'Audit window' -and $s -match '-All') 'SKILL.md documents the audit window and -All'
Assert-True ($s -match 'standing to-do') 'SKILL.md routes missing-script cases to one standing to-do'
Assert-True ($s -match '13 `-Action` subcommands') 'SKILL.md verb count is 13'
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
