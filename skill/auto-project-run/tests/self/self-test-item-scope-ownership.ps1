# Locks: commands/auto-project-run.md step 1 checks each pending item against this project's responsibility scope,
# moves out-of-scope items to the owning project, and asks via AskUserQuestion when the owner is unknown.
# ASCII-only source; CJK literals are written as \u escapes and unescaped at run time.
$ErrorActionPreference = 'Stop'
$cmd = [string](Get-Content -LiteralPath (Join-Path $PSScriptRoot '..\..\..\..\commands\auto-project-run.md') -Raw -Encoding UTF8)
function Need([string]$escaped, [string]$label) {
    $n = [regex]::Unescape($escaped)
    if (-not $cmd.Contains($n)) { Write-Output ('RED: commands/auto-project-run.md missing: ' + $label); exit 1 }
}
Need '### \u8ca0\u8cac\u7bc4\u570d\u6aa2\u67e5' 'scope check section'
Need '\u662f\u4e0d\u662f\u672c\u5c08\u6848\u7684\u8ca0\u8cac\u7bc4\u570d' 'checks whether the change scope is this project responsibility'
Need '\u80fd\u78ba\u5b9a\u8ca0\u8cac\u7684\u5c08\u6848**\uff08\u4f9d\u64da\u672c\u5c08\u6848\u6838\u5fc3\u6587\u4ef6' 'known owner from core docs'
Need '\u79fb\u5230\u8a72\u5c08\u6848' 'moves the item to the owning project'
Need '\u4e0d\u77e5\u9053\u8a72\u79fb\u5230\u54ea\u500b\u5c08\u6848**\uff08\u5305\u62ec\u53ea\u6709\u4e00\u90e8\u5206\u4fee\u6539\u4e0d\u5728\u7bc4\u570d\u5167\uff09\uff1a\u7576\u5834\u7528 AskUserQuestion \u554f' 'unknown owner asked via AskUserQuestion'
Need 'item \u7559\u5728\u539f\u5c08\u6848\u3001\u4e0d\u79fb\u52d5' 'deferred answer keeps the item'
Need '**\u5c01\u5b58\u3001\u5408\u4f75\u8207\u79fb\u51fa**' 'output lists moved items'
Write-Output 'GREEN: out-of-scope items are moved to the owning project or asked'
exit 0
