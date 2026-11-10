# auto-project-run Stop guard. Blocks ending the turn while a /auto-project-run --run is still going.
# Reads only the session transcript (JSONL). Independent of the shared project-run hooks.
#
# Get-AutoRunState returns:
#   ACTIVE  - the last human-typed prompt is /auto-project-run with --run in its args, and the last
#             "RUNNABLE-COUNT <N>" line printed since then by a Bash call running list_runnable.py is
#             missing or not 0. Counts printed by any other command are ignored.
#   IDLE    - anything else (no such command, last list_runnable.py count is 0, a later human prompt, review mode)
#   UNKNOWN - the transcript is missing or unreadable (nothing printed, so nothing blocked)

$script:CountPattern = '^RUNNABLE-COUNT (\d+)\s*$'
$script:ListCmdPattern = 'list_runnable\.py'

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
    $last = $null
    $listIds = New-Object 'System.Collections.Generic.HashSet[string]'
    $reader = $null
    try {
        $fs = New-Object IO.FileStream($TranscriptPath, [IO.FileMode]::Open, [IO.FileAccess]::Read, [IO.FileShare]::ReadWrite)
        $reader = New-Object IO.StreamReader($fs, [Text.Encoding]::UTF8)
        while ($null -ne ($line = $reader.ReadLine())) {
            # Only human prompts arm or reset; only list_runnable.py calls and their results set the count. Skip parsing the rest.
            $maybeHuman = $line.IndexOf('"human"', [StringComparison]::Ordinal) -ge 0
            $maybeList = $armed -and ($line.IndexOf('list_runnable', [StringComparison]::Ordinal) -ge 0 -or
                                      $line.IndexOf('RUNNABLE-COUNT', [StringComparison]::Ordinal) -ge 0)
            if (-not $maybeHuman -and -not $maybeList) { continue }
            try { $o = $line | ConvertFrom-Json } catch { continue }
            if ($null -eq $o.message) { continue }
            $content = $o.message.content
            if ($o.type -eq 'assistant') {
                if ($armed) {
                    foreach ($c in @($content)) {
                        if ($c.type -eq 'tool_use' -and $c.id -and $c.input -and
                            ([string]$c.input.command) -match $script:ListCmdPattern) { [void]$listIds.Add([string]$c.id) }
                    }
                }
                continue
            }
            if ($o.type -ne 'user') { continue }
            $kind = $null
            if ($o.origin) { $kind = $o.origin.kind }
            if ($kind -eq 'human') {
                $text = Get-AutoEntryText $content
                $armed = $false
                $last = $null
                $listIds.Clear()
                if ($text -match '<command-name>/auto-project-run</command-name>' -and
                    $text -match '(?s)<command-args>(.*?)</command-args>' -and
                    (@($Matches[1].Trim() -split '\s+') -contains '--run')) {
                    $armed = $true
                }
                continue
            }
            if ($armed -and $content -isnot [string]) {
                foreach ($c in @($content)) {
                    if ($null -eq $c -or $c -is [string] -or $c.type -ne 'tool_result') { continue }
                    if (-not $listIds.Contains([string]$c.tool_use_id)) { continue }
                    foreach ($l in ((Get-AutoEntryText $c.content) -split "\r?\n")) {
                        if ($l -match $script:CountPattern) { $last = [int]$Matches[1] }
                    }
                }
            }
        }
    } catch { return 'UNKNOWN' } finally { if ($reader) { $reader.Dispose() } }
    if ($armed -and ($null -eq $last -or $last -ne 0)) { return 'ACTIVE' }
    return 'IDLE'
}

try {
    $raw = [Console]::In.ReadToEnd()
    $in = $raw | ConvertFrom-Json
    $state = Get-AutoRunState ([string]$in.transcript_path)
    if ($state -eq 'ACTIVE') {
        $reason = '/auto-project-run --run is still going: the last list_runnable.py run since the command has not printed "RUNNABLE-COUNT 0" (counts printed by other commands do not count). Do not end the turn, do not call wrap_up, do not ask the user. NEXT: finish the current item (a question goes into its open-ruling section per run-4), publish per run-6, then go back to run-1 per run-7 and run list_runnable.py again. The run ends only when list_runnable.py prints RUNNABLE-COUNT 0 (run-8).'
        [Console]::Out.Write((@{ decision = 'block'; reason = $reason } | ConvertTo-Json -Compress))
    }
} catch { }
exit 0
