# Locks: commands/auto-project-run.md step 6 never offers a rule-violating AskUserQuestion option
# and ends BLOCKED instead of asking the user to allow a violation.
# ASCII-only source; CJK literals are written as \u escapes and unescaped at run time.
$ErrorActionPreference = 'Stop'
$cmd = [string](Get-Content -LiteralPath (Join-Path $PSScriptRoot '..\..\..\..\commands\auto-project-run.md') -Raw -Encoding UTF8)
function Need([string]$escaped, [string]$label) {
    $n = [regex]::Unescape($escaped)
    if (-not $cmd.Contains($n)) { Write-Output ('RED: commands/auto-project-run.md missing: ' + $label); exit 1 }
}
Need '\u4e0d\u63d0\u8b70\u7e5e\u904e' 'no bypass proposal'
Need '\u4e0d\u554f\u300c\u80fd\u4e0d\u80fd\u5141\u8a31\u7e5e\u904e\u898f\u5b9a\u300d' 'no ask-to-allow-bypass question'
Need '\u9023\u5230\u5c0d\u61c9\u7684\u6a5f\u5236 item' 'gap filed and linked to mechanism item'
Need '\u4ee5 BLOCKED \u7d50\u675f' 'end BLOCKED when the tool cannot be fixed'
Need 'AskUserQuestion' 'AskUserQuestion scope statement'
Write-Output 'GREEN: auto-project-run never asks the user to allow a violation'
exit 0
