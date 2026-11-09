# auto-project-run Stop guard. Blocks ending the turn while a /auto-project-run --run is still going.
# Reads only the session transcript (JSONL). Independent of the shared project-run hooks.
#
# Get-AutoRunState returns:
#   ACTIVE  - the last human-typed prompt is /auto-project-run with --run in its args, and no tool result
#             after it holds a line that is exactly "RUNNABLE-COUNT 0" (printed by list_runnable.py)
#   IDLE    - anything else (no such command, COUNT 0 seen, a later human prompt, review mode)
#   UNKNOWN - the transcript is missing or unreadable (nothing printed, so nothing blocked)

$script:CountZeroPattern = '^RUNNABLE-COUNT 0\s*$'

function Get-AutoEntryText($content) {
    if ($content -is [string]) { return $content }
    $parts = New-Object System.Collections.Generic.List[string]
    foreach ($c in @($content)) {
        if ($null -eq $c) { continue }
        if ($c -is [string]) { $parts.Add($c); continue }
        if ($c.type -eq 'text' -and $c.text) { $parts.Add([string]$c.text) }
        elseif ($c.type -eq 'tool_result') {
            $inner = Get-AutoEntryText $c.content
            if ($inner) { $parts.Add($inner) }
        }
    }
    return ($parts -join "`n")
}

function Get-AutoRunState([string]$TranscriptPath) {
    if ([string]::IsNullOrWhiteSpace($TranscriptPath)) { return 'UNKNOWN' }
    if (-not (Test-Path -LiteralPath $TranscriptPath -PathType Leaf)) { return 'UNKNOWN' }
    $armed = $false
    $reader = $null
    try {
        $fs = New-Object IO.FileStream($TranscriptPath, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
        $reader = New-Object IO.StreamReader($fs, [Text.Encoding]::UTF8)
        while ($null -ne ($line = $reader.ReadLine())) {
            # Only human prompts can arm or reset; only a COUNT 0 line can release. Skip parsing the rest.
            $maybeHuman = $line.IndexOf('"human"', [StringComparison]::Ordinal) -ge 0
            $maybeZero = $armed -and $line.IndexOf('RUNNABLE-COUNT 0', [StringComparison]::Ordinal) -ge 0
            if (-not $maybeHuman -and -not $maybeZero) { continue }
            try { $o = $line | ConvertFrom-Json } catch { continue }
            if ($o.type -ne 'user' -or $null -eq $o.message) { continue }
            $content = $o.message.content
            $text = Get-AutoEntryText $content
            $kind = $null
            if ($o.origin) { $kind = $o.origin.kind }
            if ($kind -eq 'human') {
                $armed = $false
                if ($text -match '<command-name>/auto-project-run</command-name>' -and
                    $text -match '(?s)<command-args>(.*?)</command-args>' -and
                    (@($Matches[1].Trim() -split '\s+') -contains '--run')) {
                    $armed = $true
                }
                continue
            }
            if ($armed -and $content -isnot [string]) {
                foreach ($l in ($text -split "\r?\n")) {
                    if ($l -match $script:CountZeroPattern) { $armed = $false; break }
                }
            }
        }
    } catch { return 'UNKNOWN' } finally { if ($reader) { $reader.Dispose() } }
    if ($armed) { return 'ACTIVE' }
    return 'IDLE'
}

try {
    $raw = [Console]::In.ReadToEnd()
    $in = $raw | ConvertFrom-Json
    $state = Get-AutoRunState ([string]$in.transcript_path)
    if ($state -eq 'ACTIVE') {
        $reason = '/auto-project-run --run is still going: no "RUNNABLE-COUNT 0" has been printed since the command. Do not end the turn, do not call wrap_up, do not ask the user. NEXT: finish the current item (a question goes into its open-ruling section per run-4), publish per run-6, then go back to run-1 per run-7 and run list_runnable.py again. The run ends only when list_runnable.py prints RUNNABLE-COUNT 0 (run-8).'
        [Console]::Out.Write((@{ decision = 'block'; reason = $reason } | ConvertTo-Json -Compress))
    }
} catch { }
exit 0
