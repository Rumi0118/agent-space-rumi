# Locks: commands/auto-project-run.md step 1 runs [[simply-check]] simply-1 on each pending item with a fresh
# read-only subagent, appends a no answer to the item, and lists the no answers in the step 8 output.
# ASCII-only source; CJK literals are written as \u escapes and unescaped at run time.
$ErrorActionPreference = 'Stop'
$cmd = [string](Get-Content -LiteralPath (Join-Path $PSScriptRoot '..\..\..\..\commands\auto-project-run.md') -Raw -Encoding UTF8)
function Need([string]$escaped, [string]$label) {
    $n = [regex]::Unescape($escaped)
    if (-not $cmd.Contains($n)) { Write-Output ('RED: commands/auto-project-run.md missing: ' + $label); exit 1 }
}
Need '### \u7c21\u5316\u6aa2\u67e5\uff08\[\[simply-check]]\uff09' 'simply-check section in step 1'
Need '/home/jenkins/agent-framework/skills/simply-check' 'points at the shared simply-check asset'
Need 'fresh subagent \u56de\u7b54' 'answered by a fresh subagent'
Need '\u4e3b session \u4e0d\u81ea\u5df1\u56de\u7b54' 'main session does not answer'
Need '\u7167 simply-check\u300cFixing a no\u300d' 'no is fixed per simply-check'
Need '**\u7c21\u5316\u6aa2\u67e5**\uff1a\u7b54 `no` \u7684 item' 'output lists the no answers'
Write-Output 'GREEN: step 1 runs simply-check on each pending item'
exit 0
