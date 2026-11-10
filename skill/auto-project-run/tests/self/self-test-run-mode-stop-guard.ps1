# Locks: hooks/hook-stop-auto-run-guard.ps1 blocks ending the turn during /auto-project-run --run
# until the last RUNNABLE-COUNT printed by a list_runnable.py call is 0, ignores counts printed by
# any other command, and lets every other case through (fail-open).
$ErrorActionPreference = 'Stop'
$hook = Join-Path $PSScriptRoot '..\..\hooks\hook-stop-auto-run-guard.ps1'
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('apr-stop-guard-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null

function Human([string]$args2) {
    $c = "<command-message>auto-project-run</command-message>`n<command-name>/auto-project-run</command-name>`n<command-args>" + $args2 + "</command-args>"
    return (@{ type = 'user'; origin = @{ kind = 'human' }; message = @{ role = 'user'; content = $c } } | ConvertTo-Json -Compress -Depth 6)
}
function Plain([string]$text) {
    return (@{ type = 'user'; origin = @{ kind = 'human' }; message = @{ role = 'user'; content = $text } } | ConvertTo-Json -Compress -Depth 6)
}
$script:n = 0
# A Bash tool_use line plus its tool_result line. $cmd defaults to a list_runnable.py call.
function Call([string]$text, [string]$cmd = 'python3 script/list_runnable.py demo/project') {
    $script:n++
    $id = 'toolu_' + $script:n
    $u = @(@{ type = 'tool_use'; id = $id; name = 'Bash'; input = @{ command = $cmd } })
    $use = (@{ type = 'assistant'; message = @{ role = 'assistant'; content = $u } } | ConvertTo-Json -Compress -Depth 8)
    $c = @(@{ type = 'tool_result'; tool_use_id = $id; content = @(@{ type = 'text'; text = $text }) })
    $res = (@{ type = 'user'; message = @{ role = 'user'; content = $c } } | ConvertTo-Json -Compress -Depth 8)
    return @($use, $res)
}
function Result([string]$text) { return (Call $text) }
function Other([string]$text) { return (Call $text 'python3 /tmp/copy/list_items.py') }
function RunHook([string]$name, [object[]]$lines, [bool]$missing = $false) {
    $p = Join-Path $tmp ($name + '.jsonl')
    $flat = [string[]]@($lines | ForEach-Object { $_ })
    if (-not $missing) { [IO.File]::WriteAllLines($p, $flat, (New-Object Text.UTF8Encoding($false))) }
    $stdin = (@{ transcript_path = $p; hook_event_name = 'Stop' } | ConvertTo-Json -Compress)
    $out = $stdin | powershell -NoProfile -ExecutionPolicy Bypass -File $hook
    return ([string]($out -join ''))
}
$fail = 0
function Expect([string]$label, [string]$out, [bool]$block) {
    $isBlock = $out -match '"decision":\s*"block"'
    if ($isBlock -ne $block) { Write-Output ('RED: ' + $label + ' got [' + $out + ']'); $script:fail++ }
}
try {
    $proj = 'demo/project'
    Expect 'run without COUNT 0 blocks' (RunHook 'a' @((Human ($proj + ' --run')), (Result "RUNNABLE x`nRUNNABLE-COUNT 27"))) $true
    Expect 'run with COUNT 0 passes' (RunHook 'b' @((Human ($proj + ' --run')), (Result "RUNNABLE-COUNT 27"), (Result "SKIP open-ruling y`nRUNNABLE-COUNT 0"))) $false
    Expect 'review mode passes' (RunHook 'c' @((Human $proj), (Result "RUNNABLE-COUNT 3"))) $false
    Expect 'later human prompt passes' (RunHook 'd' @((Human ($proj + ' --run')), (Result "RUNNABLE-COUNT 3"), (Plain 'stop here'))) $false
    Expect 'missing transcript passes' (RunHook 'e' @() $true) $false
    Expect 'inline mention of COUNT 0 still blocks' (RunHook 'f' @((Human ($proj + ' --run')), (Result "when it prints RUNNABLE-COUNT 0 go to run-8"))) $true
    Expect 'new --run after COUNT 0 blocks again' (RunHook 'g' @((Human ($proj + ' --run')), (Result "RUNNABLE-COUNT 0"), (Human ($proj + ' --run')))) $true
    Expect 'args holding < still arm --run' (RunHook 'h' @((Human ($proj + ' <x> --run')), (Result "RUNNABLE-COUNT 2"))) $true
    Expect 'session without the command passes' (RunHook 'i' @((Plain 'hello'), (Result "RUNNABLE-COUNT 2"))) $false
    Expect 'non-zero count after a 0 blocks again' (RunHook 'j' @((Human ($proj + ' --run')), (Result "RUNNABLE-COUNT 0"), (Result "RUNNABLE x`nRUNNABLE-COUNT 27"))) $true
    Expect 'COUNT 0 from another command does not release' (RunHook 'k' @((Human ($proj + ' --run')), (Other "RUNNABLE-COUNT 0"))) $true
    Expect 'COUNT 0 from another command after 27 still blocks' (RunHook 'l' @((Human ($proj + ' --run')), (Result "RUNNABLE-COUNT 27"), (Other "RUNNABLE-COUNT 0"))) $true
    Expect 'last list_runnable 0 after an earlier 0 and 14 passes' (RunHook 'm' @((Human ($proj + ' --run')), (Result "RUNNABLE-COUNT 0"), (Result "RUNNABLE-COUNT 14"), (Result "RUNNABLE-COUNT 0"))) $false
} finally {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
if ($fail -gt 0) { exit 1 }
Write-Output 'GREEN: stop guard blocks only an unfinished /auto-project-run --run'
exit 0
