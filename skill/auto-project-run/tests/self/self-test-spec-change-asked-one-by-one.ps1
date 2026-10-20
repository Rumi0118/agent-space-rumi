# Locks: commands/auto-project-run.md step 6 asks each SPEC change as its own question, in plain language with cause and effect.
# and ends BLOCKED instead of asking the user to allow a violation.
# ASCII-only source; CJK literals are written as \u escapes and unescaped at run time.
$ErrorActionPreference = 'Stop'
$cmd = [string](Get-Content -LiteralPath (Join-Path $PSScriptRoot '..\..\..\..\commands\auto-project-run.md') -Raw -Encoding UTF8)
function Need([string]$escaped, [string]$label) {
    $n = [regex]::Unescape($escaped)
    if (-not $cmd.Contains($n)) { Write-Output ('RED: commands/auto-project-run.md missing: ' + $label); exit 1 }
}
Need '\u4e00\u689d\u4e00\u689d\u554f' 'SPEC changes asked one by one'
Need '\u53e3\u8a9e\u4ea4\u4ee3\u524d\u56e0\u5f8c\u679c' 'plain-language cause and effect'
Need '\u4f7f\u7528\u8005\u7b54\u5b8c\u9019\u4e00\u984c\u624d\u554f\u4e0b\u4e00\u984c' 'next question only after the answer'
Need '\u4f7f\u7528\u8005\u6c92\u9ede\u982d\u7684 SPEC \u4e0d\u6539' 'no SPEC change without consent'
Need '\u6539\u5b8c\u4e4b\u5f8c\u9084\u8981\u518d\u554f\u4e00\u6b21' 'confirm the result after the edit'
Need '\u76f4\u5230\u7b26\u5408\u70ba\u6b62' 'repeat until the user says it matches'
Write-Output 'GREEN: SPEC changes are asked one at a time'
exit 0
