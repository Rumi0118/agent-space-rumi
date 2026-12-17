# git-queue-sheet.ps1 -- sheet-backed FIFO queue in front of the NAS lock (synology-git-backend v2.32.0+; I..M columns v2.33.0).
# Dot-sourced by synology-git-backend.ps1. ASCII only: every CJK label is built from code points. PS 5.1 compatible.
#
# One spreadsheet tab is the queue. Columns A..M: token | machine | repo | action | status | entered | heartbeat | result |
# summary | detail | held-at | job note | version. H stays a short result code; I (first message line, secrets removed, <=200,
# blank on OK), J (branch= base= commit= after=), K (UTC time the row was held), L (SGB_QUEUE_NOTE), M (sgb version) explain it.
# An old 8-column sheet is still read (missing cells blank) and its header is upgraded to 13 cells.
# Row 1 is the header. Rows are only appended or updated in place, never deleted.
# A caller appends a "wait" row, polls until it is the top live row of its repo, then takes the NAS lock as before.
# Live = status wait/hold with a heartbeat no older than 600 s; an older wait/hold row is marked "stale" with
# STALE_TAKEOVER:<marker token> in its result. When the sheet cannot be read or written the call prints one WARN line
# (SHEET_DOWN), goes on with the NAS lock only, and keeps its result in a local backlog file that the next call with a
# working sheet appends as "done" rows.
#
# Environment: SGB_QUEUE=off (disable) | SGB_QUEUE_SHEET | SGB_QUEUE_TAB | SGB_QUEUE_CLI (synoagentcli cli.js) |
# SGB_QUEUE_FAKE_FILE (file-backed fake sheet for tests) | SGB_QUEUE_FAKE_FAIL=1 | SGB_QUEUE_POLL_SEC | SGB_QUEUE_BACKLOG |
# SGB_QUEUE_NOTE (job note written to column L, max 80 chars).
# Queue messages go to stderr so the result JSON stays the last stdout line.

function New-SgbQText([int[]]$Cp) { return [string]::new([char[]]$Cp) }

$script:SgbQL = @{
    Tab    = 'git ' + (New-SgbQText @(0x6392, 0x968A))
    Wait   = New-SgbQText @(0x7B49, 0x5F85)
    Hold   = New-SgbQText @(0x6301, 0x6709)
    Done   = New-SgbQText @(0x5B8C, 0x6210)
    Stale  = New-SgbQText @(0x903E, 0x6642)
    Pending = New-SgbQText @(0x5F85, 0x8655, 0x7406)
    Header = @(
        (New-SgbQText @(0x865F, 0x78BC, 0x724C)), (New-SgbQText @(0x6A5F, 0x5668)), 'repo', (New-SgbQText @(0x52D5, 0x4F5C)),
        (New-SgbQText @(0x72C0, 0x614B)), (New-SgbQText @(0x9032, 0x5834, 0x6642, 0x9593)), (New-SgbQText @(0x5FC3, 0x8DF3)),
        (New-SgbQText @(0x7D50, 0x679C)),
        (New-SgbQText @(0x6458, 0x8981)), (New-SgbQText @(0x7D30, 0x7BC0)), (New-SgbQText @(0x6301, 0x6709, 0x6642, 0x9593)),
        (New-SgbQText @(0x5DE5, 0x4F5C, 0x8B58, 0x5225)), (New-SgbQText @(0x7248, 0x672C)))
}
$script:SgbQVersion = '2.43.0'
$script:SgbQStaleSec = 600
$script:SgbQBeatSec = 60
$script:SgbQDefaultSheet = '16hxfbz5j4kWqgimnzrCbcQAGCzTOnHu'
$script:SgbQ = @{
    On = $false; Token = ''; External = $false; Codes = (New-Object System.Collections.ArrayList); Down = $false
    LastBeat = [datetime]::MinValue; Repo = ''; Action = ''; Machine = [string]$env:COMPUTERNAME; Status = ''
    Finished = $false; Enter = ''; Held = ''; DownWhy = ''
}
if (-not (Test-Path variable:script:SgbLastStatus)) { $script:SgbLastStatus = '' }
if (-not (Test-Path variable:script:SgbLastCode)) { $script:SgbLastCode = '' }
if (-not (Test-Path variable:script:SgbLastLockOwner)) { $script:SgbLastLockOwner = '' }

function Test-SgbQueueOn { return (([string]$env:SGB_QUEUE).Trim().ToLowerInvariant() -ne 'off') }

function Add-SgbQCode([string]$Code) {
    if ($Code -and -not $script:SgbQ.Codes.Contains($Code)) { [void]$script:SgbQ.Codes.Add($Code) }
}

function Set-SgbQDown([string]$Why) {
    if ($script:SgbQ.Down) { return }
    $script:SgbQ.Down = $true
    Add-SgbQCode 'SHEET_DOWN'
    $w = (([string]$Why) -replace '\s+', ' ').Trim()
    if ($w.Length -gt 200) { $w = $w.Substring(0, 200) }
    $script:SgbQ.DownWhy = $w
    [Console]::Error.WriteLine("WARN: git queue sheet unavailable ($w); publishing with the NAS lock only. SHEET_DOWN")
}

function Get-SgbQNow { return [datetime]::UtcNow.ToString("yyyy-MM-dd'T'HH:mm:ss'Z'", [Globalization.CultureInfo]::InvariantCulture) }

function ConvertFrom-SgbQTime([string]$Text) {
    $t = ([string]$Text).Trim()
    if (-not $t) { return $null }
    $inv = [Globalization.CultureInfo]::InvariantCulture
    $st = [Globalization.DateTimeStyles]::AssumeUniversal -bor [Globalization.DateTimeStyles]::AdjustToUniversal
    $d = [datetime]::MinValue
    if ([datetime]::TryParseExact($t, "yyyy-MM-dd'T'HH:mm:ss'Z'", $inv, $st, [ref]$d)) { return $d }
    $n = 0.0
    if ([double]::TryParse($t, [Globalization.NumberStyles]::Float, $inv, [ref]$n) -and $n -gt 20000 -and $n -lt 2958465) {
        return [datetime]::SpecifyKind([datetime]::FromOADate($n), [DateTimeKind]::Utc)
    }
    if ([datetime]::TryParse($t, $inv, $st, [ref]$d)) { return $d }
    return $null
}

function Get-SgbQAgeSec([string]$Text) {
    # Seconds since the given sheet time; an unreadable time counts as infinitely old (stale).
    $d = ConvertFrom-SgbQTime $Text
    if ($null -eq $d) { return [int]::MaxValue }
    $s = ([datetime]::UtcNow - $d).TotalSeconds
    if ($s -ge [int]::MaxValue) { return [int]::MaxValue }
    if ($s -lt 0) { return 0 }
    return [int]$s
}

function New-SgbQToken { return ('{0}:{1}:{2}' -f $env:COMPUTERNAME, $PID, [guid]::NewGuid().ToString('N').Substring(0, 8)) }

function ConvertTo-SgbQJson($Value) {
    # Minimal JSON writer; every non-ASCII char becomes \uXXXX so the text survives any code page.
    if ($null -eq $Value) { return 'null' }
    if ($Value -is [string] -or $Value -is [char]) {
        $sb = New-Object System.Text.StringBuilder
        [void]$sb.Append('"')
        foreach ($ch in ([string]$Value).ToCharArray()) {
            $c = [int]$ch
            if ($c -eq 34) { [void]$sb.Append('\"') }
            elseif ($c -eq 92) { [void]$sb.Append('\\') }
            elseif ($c -lt 0x20 -or $c -gt 0x7e) { [void]$sb.Append(('\u{0:x4}' -f $c)) }
            else { [void]$sb.Append($ch) }
        }
        [void]$sb.Append('"')
        return $sb.ToString()
    }
    if ($Value -is [bool]) { if ($Value) { return 'true' } else { return 'false' } }
    if ($Value -is [int] -or $Value -is [long] -or $Value -is [double] -or $Value -is [decimal]) {
        return [string]::Format([Globalization.CultureInfo]::InvariantCulture, '{0}', $Value)
    }
    if ($Value -is [System.Collections.IDictionary]) {
        $parts = New-Object System.Collections.ArrayList
        foreach ($k in $Value.Keys) { [void]$parts.Add((ConvertTo-SgbQJson ([string]$k)) + ':' + (ConvertTo-SgbQJson $Value[$k])) }
        return '{' + ($parts.ToArray() -join ',') + '}'
    }
    if ($Value -is [System.Collections.IEnumerable]) {
        $parts = New-Object System.Collections.ArrayList
        foreach ($x in $Value) { [void]$parts.Add((ConvertTo-SgbQJson $x)) }
        return '[' + ($parts.ToArray() -join ',') + ']'
    }
    return (ConvertTo-SgbQJson ([string]$Value))
}

function ConvertTo-SgbQCrtArg([string]$A) {
    # Quote one argument for the MSVC CRT command-line parser.
    if ($A -and $A -notmatch '[\s"]') { return $A }
    $bs = [char]92
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append('"')
    $n = 0
    foreach ($ch in ([string]$A).ToCharArray()) {
        if ($ch -eq $bs) { $n++; continue }
        if ([int]$ch -eq 34) { [void]$sb.Append($bs, 2 * $n + 1); [void]$sb.Append('"'); $n = 0; continue }
        if ($n -gt 0) { [void]$sb.Append($bs, $n); $n = 0 }
        [void]$sb.Append($ch)
    }
    if ($n -gt 0) { [void]$sb.Append($bs, 2 * $n) }
    [void]$sb.Append('"')
    return $sb.ToString()
}

function Invoke-SgbQCli([string[]]$CliArgs) {
    $cli = if ($env:SGB_QUEUE_CLI) { $env:SGB_QUEUE_CLI } else { Join-Path $env:APPDATA 'npm\node_modules\@synology-tsg\synoagentcli\dist\cli.js' }
    if (-not (Test-Path -LiteralPath $cli)) { throw "synoagentcli not found: $cli" }
    $bun = Join-Path $env:USERPROFILE '.bun\bin\bun.exe'
    if (-not (Test-Path -LiteralPath $bun)) {
        $c = Get-Command bun -ErrorAction SilentlyContinue
        if (-not $c) { throw 'bun not found' }
        $bun = $c.Source
    }
    $psi = New-Object System.Diagnostics.ProcessStartInfo
    $psi.FileName = $bun
    $psi.Arguments = (@(@($cli) + $CliArgs | ForEach-Object { ConvertTo-SgbQCrtArg $_ }) -join ' ')
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.CreateNoWindow = $true
    $psi.StandardOutputEncoding = [Text.Encoding]::UTF8
    $psi.StandardErrorEncoding = [Text.Encoding]::UTF8
    $psi.EnvironmentVariables['PATH'] = (Split-Path $bun -Parent) + ';' + $env:PATH
    $p = [System.Diagnostics.Process]::Start($psi)
    $oTask = $p.StandardOutput.ReadToEndAsync()
    $eTask = $p.StandardError.ReadToEndAsync()
    if (-not $p.WaitForExit(60000)) { try { $p.Kill() } catch { }; throw 'synoagentcli timed out after 60 s' }
    $out = [string]$oTask.Result
    $err = [string]$eTask.Result
    if ($p.ExitCode -ne 0) { throw ("synoagentcli exit {0}: {1}" -f $p.ExitCode, ($err + ' ' + $out).Trim()) }
    $i = $out.IndexOf('{')
    if ($i -lt 0) { throw "synoagentcli printed no JSON: $($out.Trim())" }
    $j = $out.Substring($i) | ConvertFrom-Json
    if ($j.PSObject.Properties['success'] -and -not $j.success) { throw "synoagentcli failed: $($out.Substring($i).Trim())" }
    return $j
}

function Invoke-SgbQFake([string]$Op, [string]$Range, $Values) {
    # File-backed fake sheet: {"values":[[...],...]}; a named mutex serialises concurrent test processes.
    if ($env:SGB_QUEUE_FAKE_FAIL -eq '1') { throw 'fake sheet failure (SGB_QUEUE_FAKE_FAIL=1)' }
    if ($env:SGB_QUEUE_FAKE_HANG -eq '1') { Start-Sleep -Seconds 3600 }
    $path = $env:SGB_QUEUE_FAKE_FILE
    $m = New-Object System.Threading.Mutex($false, ('sgbq-fake-' + ($path -replace '[^A-Za-z0-9]', '_')))
    $owned = $false
    try { $owned = $m.WaitOne(30000) } catch [System.Threading.AbandonedMutexException] { $owned = $true }
    try {
        $rows = New-Object System.Collections.ArrayList
        if (Test-Path -LiteralPath $path) {
            $raw = [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8)
            if ($raw.Trim()) {
                $j = $raw | ConvertFrom-Json
                if ($null -ne $j.values) { foreach ($r in $j.values) { [void]$rows.Add([object[]]@(@($r) | ForEach-Object { if ($null -eq $_) { '' } else { [string]$_ } })) } }
            }
        }
        if ($Op -eq 'get') { return [pscustomobject]@{ values = $rows.ToArray() } }
        if ($Op -eq 'append') {
            foreach ($r in $Values) { [void]$rows.Add([object[]]@($r)) }
        } elseif ($Op -eq 'update') {
            if ($Range -notmatch '!A(\d+):') { throw "fake sheet: unsupported update range $Range" }
            $idx = [int]$Matches[1] - 1
            foreach ($r in $Values) {
                while ($rows.Count -le $idx) { [void]$rows.Add([object[]]@()) }
                $rows[$idx] = [object[]]@($r)
                $idx++
            }
        } else { throw "fake sheet: unknown op $Op" }
        [IO.File]::WriteAllText($path, (ConvertTo-SgbQJson ([ordered]@{ values = $rows })), [Text.UTF8Encoding]::new($false))
        return [pscustomobject]@{ success = $true }
    } finally {
        if ($owned) { $m.ReleaseMutex() }
        $m.Dispose()
    }
}

function Get-SgbQTab { if ($env:SGB_QUEUE_TAB) { return $env:SGB_QUEUE_TAB } return $script:SgbQL.Tab }

function Get-SgbQRange([string]$Cells = 'A:M') {
    $t = Get-SgbQTab
    if ($t -notmatch '^[A-Za-z0-9_]+$') { $t = "'" + ($t -replace "'", "''") + "'" }
    return ($t + '!' + $Cells)
}

function Invoke-SgbQSheet([string]$Op, [string]$Range, $Values = $null) {
    if ($env:SGB_QUEUE_FAKE_FILE) { return (Invoke-SgbQFake -Op $Op -Range $Range -Values $Values) }
    $sheet = if ($env:SGB_QUEUE_SHEET) { $env:SGB_QUEUE_SHEET } else { $script:SgbQDefaultSheet }
    $a = @('office', 'spreadsheet', 'values', $Op, $sheet, '--range', $Range)
    if ($null -ne $Values) { $a += @('--values-json', (ConvertTo-SgbQJson $Values)) }
    return (Invoke-SgbQCli $a)
}

function Get-SgbQRows {
    # All queue rows (header and blank rows skipped) as objects with their 1-based sheet row number.
    $r = Invoke-SgbQSheet -Op 'get' -Range (Get-SgbQRange)
    $vals = $null
    if ($r.PSObject.Properties['values']) { $vals = $r.values }
    elseif ($r.PSObject.Properties['data'] -and $r.data -and $r.data.PSObject.Properties['values']) { $vals = $r.data.values }
    $list = New-Object System.Collections.ArrayList
    $i = 0
    $oldHeader = 0
    if ($null -ne $vals) {
        foreach ($row in $vals) {
            $i++
            $c = @(@($row) | ForEach-Object { if ($null -eq $_) { '' } else { [string]$_ } })
            $raw = $c.Count
            while ($c.Count -lt 13) { $c += '' }
            $tok = $c[0].Trim()
            if ($tok -and $tok -eq $script:SgbQL.Header[0]) { if ($raw -lt 13 -and $oldHeader -eq 0) { $oldHeader = $i }; continue }
            if (-not $tok) { continue }
            [void]$list.Add([pscustomobject]@{
                Row = $i; Token = $tok; Machine = $c[1]; Repo = $c[2]; Action = $c[3]; Status = $c[4].Trim()
                Enter = $c[5]; Beat = $c[6]; Result = $c[7]; Summary = $c[8]; Detail = $c[9]; Held = $c[10]; Note = $c[11]; Version = $c[12]
                RawCount = $raw
            })
        }
    }
    if ($oldHeader -gt 0) {
        # an old 8-column header becomes the 13-cell header (in place)
        [void](Invoke-SgbQSheet -Op 'update' -Range (Get-SgbQRange ('A{0}:M{0}' -f $oldHeader)) -Values @(, $script:SgbQL.Header))
    }
    if ($i -eq 0) { [void](Invoke-SgbQSheet -Op 'append' -Range (Get-SgbQRange) -Values @(, $script:SgbQL.Header)) }
    return , $list
}

function Find-SgbQRow($Rows, [string]$Token) {
    $hit = $null
    foreach ($r in $Rows) { if ($r.Token -eq $Token) { $hit = $r } }
    return $hit
}

function Merge-SgbQResult([string[]]$Parts) {
    $seen = New-Object System.Collections.ArrayList
    foreach ($p in $Parts) {
        foreach ($x in (([string]$p) -split ';')) {
            $t = $x.Trim()
            if ($t -and -not $seen.Contains($t)) { [void]$seen.Add($t) }
        }
    }
    return ($seen.ToArray() -join '; ')
}

function Test-SgbQOwnRow($Mine, [string[]]$Expect) {
    # True when our row is there with one of the expected statuses; otherwise records why (ROW_LOST / STOLEN / ROW_CHANGED).
    if ($null -eq $Mine) { Add-SgbQCode 'ROW_LOST'; return $false }
    if ($Mine.Status -eq $script:SgbQL.Stale) {
        $by = 'unknown'
        $ms = [regex]::Matches([string]$Mine.Result, 'STALE_TAKEOVER:([^;\s]+)')
        if ($ms.Count -gt 0) { $by = $ms[$ms.Count - 1].Groups[1].Value }
        Add-SgbQCode "STOLEN:$by"
        return $false
    }
    if ($Expect -notcontains $Mine.Status) {
        $s = if ($Mine.Status) { $Mine.Status } else { '(empty)' }
        Add-SgbQCode "ROW_CHANGED:$s"
        return $false
    }
    return $true
}

function Get-SgbQNote {
    $n = (([string]$env:SGB_QUEUE_NOTE) -replace '\s+', ' ').Trim()
    if ($n.Length -gt 80) { $n = $n.Substring(0, 80) }
    return $n
}

function Hide-SgbQSecret([string]$Text) {
    $t = [string]$Text
    $t = [regex]::Replace($t, '(?i)(pass(?:word|wd)?|token|secret|api[_-]?key|passphrase)(\s*[=:]\s*)\S+', '$1$2***')
    $t = [regex]::Replace($t, '(?i)(://[^/\s:@]+:)[^@\s/]+@', '$1***@')
    return $t
}

function Get-SgbQExtra($Mine, [string]$Primary) {
    # I..M for our row: I = first message line when the call did not end OK (secrets hidden, <=200), J = branch/base/commit/after,
    # K = when the row was held, L = job note, M = sgb version.
    $q = $script:SgbQ
    $sum = ''
    if ($Primary -notlike 'OK*') {
        $first = ''
        foreach ($ln in (([string]$script:SgbLastMessage) -split "`r?`n")) { if ($ln.Trim()) { $first = $ln.Trim(); break } }
        if (-not $first) { $first = [string]$q.DownWhy }
        $first = ((Hide-SgbQSecret $first) -replace '\s+', ' ').Trim()
        if ($first.Length -gt 200) { $first = $first.Substring(0, 200) }
        $sum = $first
    } elseif ($q.DownWhy) {
        $w = ((Hide-SgbQSecret ([string]$q.DownWhy)) -replace '\s+', ' ').Trim()
        if ($w.Length -gt 200) { $w = $w.Substring(0, 200) }
        $sum = $w
    }
    $st = $script:SgbState
    $parts = New-Object System.Collections.ArrayList
    $br = if ($st.Branch) { [string]$st.Branch } else { [string]$BranchName }
    if ($br) { [void]$parts.Add("branch=$br") }
    $bc = ([string]$BaseCommit).Trim()
    if ($bc) { [void]$parts.Add('base=' + $bc.Substring(0, [Math]::Min(7, $bc.Length))) }
    $cm = ([string]$st.Commit).Trim()
    if ($cm) { [void]$parts.Add('commit=' + $cm.Substring(0, [Math]::Min(7, $cm.Length))) }
    $se = @($st.SideEffects)
    if ($se.Count -gt 0) {
        $a = (([string]$se[$se.Count - 1]) -replace '\s+', ' ').Trim()
        if ($a.Length -gt 80) { $a = $a.Substring(0, 80) }
        if ($a) { [void]$parts.Add("after=$a") }
    }
    $held = if ($q.Held) { [string]$q.Held } elseif ($null -ne $Mine -and $Mine.Held) { [string]$Mine.Held } else { Get-SgbQNow }
    return [pscustomobject]@{ I = $sum; J = ($parts.ToArray() -join ' '); K = $held; L = (Get-SgbQNote); M = $script:SgbQVersion }
}

function Write-SgbQOwnRow($Mine, [string]$Status, [string]$Result, $Extra = $null) {
    # Update our row in place (keeping who/what/when entered) or append a new one when $Mine is $null. 13 cells A..M;
    # without $Extra the row keeps its own I..M (a new row gets the job note, version and held-at).
    $q = $script:SgbQ
    $now = Get-SgbQNow
    if ($null -ne $Extra) { $x = @($Extra.I, $Extra.J, $Extra.K, $Extra.L, $Extra.M) }
    elseif ($null -ne $Mine) {
        $k = if ($q.Held) { $q.Held } else { $Mine.Held }
        $x = @($Mine.Summary, $Mine.Detail, $k, $Mine.Note, $Mine.Version)
    } else { $x = @('', '', $q.Held, (Get-SgbQNote), $script:SgbQVersion) }
    $x = @($x | ForEach-Object { [string]$_ })
    if ($null -ne $Mine) {
        $cells = @($q.Token, $Mine.Machine, $Mine.Repo, $Mine.Action, $Status, $Mine.Enter, $now, $Result) + $x
        [void](Invoke-SgbQSheet -Op 'update' -Range (Get-SgbQRange ('A{0}:M{0}' -f $Mine.Row)) -Values @(, $cells))
    } else {
        $cells = @($q.Token, $q.Machine, $q.Repo, $q.Action, $Status, $now, $now, $Result) + $x
        [void](Invoke-SgbQSheet -Op 'append' -Range (Get-SgbQRange) -Values @(, $cells))
    }
    $q.Status = $Status
    $q.LastBeat = [datetime]::UtcNow
}

function Repair-SgbQOwnRow($Mine, [string]$Status) {
    # After Test-SgbQOwnRow said no: a lost or stolen row is appended again (at the end), a changed one is fixed in place.
    $q = $script:SgbQ
    if ($null -eq $Mine -or $Mine.Status -eq $script:SgbQL.Stale) { Write-SgbQOwnRow $null $Status (Merge-SgbQResult @($q.Codes)) }
    else { Write-SgbQOwnRow $Mine $Status (Merge-SgbQResult (@($Mine.Result) + @($q.Codes))) }
}

function Sync-SgbQOwnRow([string[]]$Expect, [string]$Status) {
    $rows = Get-SgbQRows
    $mine = Find-SgbQRow $rows $script:SgbQ.Token
    if (Test-SgbQOwnRow $mine $Expect) { Write-SgbQOwnRow $mine $Status (Merge-SgbQResult (@($mine.Result) + @($script:SgbQ.Codes))) }
    else { Repair-SgbQOwnRow $mine $Status }
}

function Get-SgbQBacklogPath {
    if ($env:SGB_QUEUE_BACKLOG) { return $env:SGB_QUEUE_BACKLOG }
    $b = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { [IO.Path]::GetTempPath() }
    return (Join-Path $b 'synology-git-backend\queue-backlog.jsonl')
}

function Add-SgbQBacklog([string]$Result, $Extra = $null) {
    try {
        $q = $script:SgbQ
        $p = Get-SgbQBacklogPath
        $d = Split-Path $p -Parent
        if ($d -and -not (Test-Path -LiteralPath $d)) { New-Item -ItemType Directory -Force -Path $d | Out-Null }
        $now = Get-SgbQNow
        $enter = if ($q.Enter) { $q.Enter } else { $now }
        if ($null -eq $Extra) { $Extra = [pscustomobject]@{ I = ''; J = ''; K = $now; L = (Get-SgbQNote); M = $script:SgbQVersion } }
        $line = ConvertTo-SgbQJson ([ordered]@{ t = $q.Token; m = $q.Machine; r = $q.Repo; a = $q.Action; e = $enter; x = $now; s = $Result
                i = [string]$Extra.I; j = [string]$Extra.J; k = [string]$Extra.K; l = [string]$Extra.L; v = [string]$Extra.M })
        $lines = New-Object System.Collections.ArrayList
        if (Test-Path -LiteralPath $p) { foreach ($l in [IO.File]::ReadAllLines($p)) { if ($l.Trim()) { [void]$lines.Add($l) } } }
        [void]$lines.Add($line)
        while ($lines.Count -gt 200) { $lines.RemoveAt(0) }
        [IO.File]::WriteAllLines($p, [string[]]$lines.ToArray())
    } catch {
        [Console]::Error.WriteLine("WARN: git queue backlog not written: $($_.Exception.Message)")
    }
}

function Invoke-SgbQBacklogFlush {
    # Append every backlog line as a "done" row in one call; on failure put the lines back and mark the sheet down.
    $p = Get-SgbQBacklogPath
    if (-not (Test-Path -LiteralPath $p)) { return }
    $tmp = "$p.flush-$PID"
    try { Move-Item -LiteralPath $p -Destination $tmp -Force -ErrorAction Stop } catch { return }
    $lines = @([IO.File]::ReadAllLines($tmp) | Where-Object { $_.Trim() })
    $why = $null
    try {
        $rows = New-Object System.Collections.ArrayList
        foreach ($l in $lines) {
            $o = $null
            try { $o = $l | ConvertFrom-Json } catch { continue }
            $enter = if ($o.e) { [string]$o.e } else { [string]$o.x }
            [void]$rows.Add([object[]]@([string]$o.t, [string]$o.m, [string]$o.r, [string]$o.a, $script:SgbQL.Done, $enter, [string]$o.x, [string]$o.s,
                    [string]$o.i, [string]$o.j, [string]$o.k, [string]$o.l, [string]$o.v))
        }
        if ($rows.Count -gt 0) {
            [void](Get-SgbQRows)
            [void](Invoke-SgbQSheet -Op 'append' -Range (Get-SgbQRange) -Values $rows.ToArray())
        }
    } catch { $why = $_.Exception.Message }
    if ($null -eq $why) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue; return }
    try {
        if ($lines.Count -gt 0) { [IO.File]::AppendAllLines($p, [string[]]$lines) }
        Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
    } catch { }
    Set-SgbQDown $why
}

function Enter-SgbQueue {
    # Join the queue for $Repo and return when we are the top live row of that repo.
    # Throws a LOCK_TIMEOUT object (same shape as Enter-RemoteLock's) after $TimeoutSec; any sheet error -> SHEET_DOWN, return.
    param([string]$Repo, [string]$ActionName, [int]$TimeoutSec = 300, [string]$QueueToken)
    if (-not (Test-SgbQueueOn)) { return }
    $q = $script:SgbQ
    $q.On = $true; $q.Repo = $Repo; $q.Action = $ActionName; $q.Enter = Get-SgbQNow; $q.Finished = $false
    if ($QueueToken) { $q.Token = $QueueToken; $q.External = $true } else { $q.Token = New-SgbQToken; $q.External = $false }
    $L = $script:SgbQL
    $timeout = $null
    try {
        Invoke-SgbQBacklogFlush
        if ($q.Down) { return }
        if ($q.External) {
            $mine = Find-SgbQRow (Get-SgbQRows) $q.Token
            if ($null -ne $mine -and $mine.Status -eq $L.Hold) {
                # The whole span is already ours: refresh the heartbeat, no queueing.
                Write-SgbQOwnRow $mine $L.Hold (Merge-SgbQResult (@($mine.Result) + @($q.Codes)))
                return
            }
            [void](Test-SgbQOwnRow $mine @($L.Hold))
            Repair-SgbQOwnRow $mine $L.Wait
        } else {
            [void](Get-SgbQRows)   # an empty sheet gets its header row first, so the header is always row 1
            Write-SgbQOwnRow $null $L.Wait ''
        }
        $poll = 5
        if ([string]$env:SGB_QUEUE_POLL_SEC -match '^\d+$' -and [int]$env:SGB_QUEUE_POLL_SEC -gt 0) { $poll = [int]$env:SGB_QUEUE_POLL_SEC }
        $sw = [System.Diagnostics.Stopwatch]::StartNew()
        $noted = $false
        while ($true) {
            $rows = Get-SgbQRows
            $mine = Find-SgbQRow $rows $q.Token
            if (-not (Test-SgbQOwnRow $mine @($L.Wait))) { Repair-SgbQOwnRow $mine $L.Wait; continue }
            $blocker = $null
            foreach ($r in $rows) {
                if ($r.Row -ge $mine.Row) { break }
                if ($r.Repo -ne $q.Repo -or $r.Token -eq $q.Token) { continue }
                if ($r.Status -ne $L.Wait -and $r.Status -ne $L.Hold) { continue }
                if ((Get-SgbQAgeSec $r.Beat) -gt $script:SgbQStaleSec) {
                    $res = Merge-SgbQResult @($r.Result, "STALE_TAKEOVER:$($q.Token)")
                    $cells = @($r.Token, $r.Machine, $r.Repo, $r.Action, $L.Stale, $r.Enter, $r.Beat, $res, $r.Summary, $r.Detail, $r.Held, $r.Note, $r.Version)
                    [void](Invoke-SgbQSheet -Op 'update' -Range (Get-SgbQRange ('A{0}:M{0}' -f $r.Row)) -Values @(, $cells))
                    [Console]::Error.WriteLine("QUEUE: marked stale row $($r.Token) (no heartbeat for over $($script:SgbQStaleSec) s)")
                    continue
                }
                if ($null -eq $blocker) { $blocker = $r }
            }
            if ($null -eq $blocker) { return }
            if ($sw.Elapsed.TotalSeconds -ge $TimeoutSec) {
                $timeout = [pscustomobject]@{ Type = 'LOCK_TIMEOUT'; Owner = $blocker.Token; AgeSec = (Get-SgbQAgeSec $blocker.Enter) }
                break
            }
            if (-not $noted) { [Console]::Error.WriteLine("QUEUE: waiting behind $($blocker.Token) in the git queue sheet"); $noted = $true }
            if (([datetime]::UtcNow - $q.LastBeat).TotalSeconds -ge $script:SgbQBeatSec) {
                Write-SgbQOwnRow $mine $L.Wait (Merge-SgbQResult (@($mine.Result) + @($q.Codes)))
            }
            Start-Sleep -Seconds $poll
        }
    } catch {
        Set-SgbQDown $_.Exception.Message
        return
    }
    if ($timeout) { throw $timeout }
}

function Set-SgbQHeld {
    $q = $script:SgbQ
    if (-not $q.On -or $q.Down -or $q.Status -eq $script:SgbQL.Hold) { return }
    $q.Held = Get-SgbQNow
    try { Sync-SgbQOwnRow @($script:SgbQL.Wait, $script:SgbQL.Hold) $script:SgbQL.Hold } catch { Set-SgbQDown $_.Exception.Message }
}

function Update-SgbQueueBeat {
    # Called with the NAS lock heartbeat; throttled to one sheet write per 60 s.
    $q = $script:SgbQ
    if (-not $q.On -or $q.Down -or $q.Finished) { return }
    if (([datetime]::UtcNow - $q.LastBeat).TotalSeconds -lt $script:SgbQBeatSec) { return }
    try { Sync-SgbQOwnRow @($q.Status) $q.Status } catch { Set-SgbQDown $_.Exception.Message }
}

function Get-SgbQPrimary {
    $st = [string]$script:SgbLastStatus
    $code = [string]$script:SgbLastCode
    if ($code -eq 'LOCK_TIMEOUT') {
        $o = [string]$script:SgbLastLockOwner
        if (-not $o) { $o = 'unknown' }
        return "LOCK_TIMEOUT:$o"
    }
    if ($st -eq 'COMPLETED' -or $st -eq 'ALREADY_SYNCED') {
        $c = [string]$script:SgbState.Commit
        if ($c) { return ('OK ' + $c.Substring(0, [Math]::Min(7, $c.Length))) }
        return 'OK'
    }
    if ($st -eq 'FAILED' -or $st -eq 'BLOCKED') { return "FAIL:$code" }
    if (-not $st) { return 'OTHER:NO_RESULT' }
    return ("OTHER:$st $code").Trim()
}

function Complete-SgbQueue {
    # Close our row with the result: "done" normally; a row held through -QueueToken stays "hold" until queue-release.
    $q = $script:SgbQ
    if (-not $q.On -or $q.Finished) { return }
    $q.Finished = $true
    $L = $script:SgbQL
    $primary = Get-SgbQPrimary
    if (-not $q.Down) {
        try {
            $mine = Find-SgbQRow (Get-SgbQRows) $q.Token
            $x = Get-SgbQExtra $mine $primary
            if ($q.External -and $null -ne $mine -and $mine.Status -eq $L.Hold) {
                $more = @()
                if ($primary -notlike 'OK*') { $more = @($primary) }
                Write-SgbQOwnRow $mine $L.Hold (Merge-SgbQResult (@($mine.Result) + $more + @($q.Codes))) $x
                return
            }
            if (Test-SgbQOwnRow $mine @($L.Wait, $L.Hold)) {
                Write-SgbQOwnRow $mine $L.Done (Merge-SgbQResult (@($primary) + @($mine.Result) + @($q.Codes))) $x
            } elseif ($null -eq $mine -or $mine.Status -eq $L.Stale) {
                Write-SgbQOwnRow $null $L.Done (Merge-SgbQResult (@($primary) + @($q.Codes))) $x
            } else {
                Write-SgbQOwnRow $mine $L.Done (Merge-SgbQResult (@($primary) + @($mine.Result) + @($q.Codes))) $x
            }
            return
        } catch { Set-SgbQDown $_.Exception.Message }
    }
    Add-SgbQBacklog (Merge-SgbQResult (@($primary) + @($q.Codes))) (Get-SgbQExtra $null $primary)
}

function Add-SgbQPushedUnder {
    # UPLOAD_BASE_STALE inside a queued call: someone pushed upstream after our base. Record who (upstream tip short sha + author).
    $txt = 'unknown'
    try {
        $run = New-RemoteGitRunner
        $tip = Get-UpstreamTip -RunGit $run -Remote $UpstreamRemote -Branch $BranchName
        $l = & $run @('log', '-1', '--format=%h %an', $tip.Sha)
        if ($l.Code -eq 0 -and "$($l.Out)".Trim()) { $txt = ("$($l.Out)".Trim() -split "`n")[0].Trim() }
    } catch { }
    Add-SgbQCode "PUSHED_UNDER:$txt"
}

function Invoke-SgbQueueHold {
    # queue-hold: queue up and mark the row "hold" without taking the NAS lock; with -QueueToken it refreshes the heartbeat.
    param([string]$Repo, [int]$TimeoutSec, [string]$QueueToken)
    Enter-SgbQueue -Repo $Repo -ActionName 'queue-hold' -TimeoutSec $TimeoutSec -QueueToken $QueueToken
    Set-SgbQHeld
    $script:SgbQ.Finished = $true
    return $script:SgbQ.Token
}

function Invoke-SgbQueueRelease {
    param([string]$Repo, [string]$QueueToken)
    $q = $script:SgbQ
    $q.On = $true; $q.Token = $QueueToken; $q.External = $false; $q.Repo = $Repo; $q.Action = 'queue-release'
    $q.Enter = Get-SgbQNow; $q.Finished = $false
    try { Invoke-SgbQBacklogFlush } catch { Set-SgbQDown $_.Exception.Message }
    Complete-SgbQueue
}

function Invoke-SgbRecordNote {
    # record-note: append one done row (Result NOTE, or FAIL:<CODE> when -Result is given) with I = summary, J = detail (both secret-masked), K = now, L = job note, M = version.
    # A sheet error never throws: the row goes to the backlog and the code is SHEET_DOWN.
    param([string]$Repo, [string]$Summary, [string]$Detail, [string]$Result = 'NOTE')
    $q = $script:SgbQ
    $q.On = $true; $q.Token = (New-SgbQToken); $q.External = $false; $q.Repo = $Repo; $q.Action = 'record-note'
    $q.Enter = Get-SgbQNow; $q.Finished = $true
    $sum = ((Hide-SgbQSecret $Summary) -replace '\s+', ' ').Trim()
    if ($sum.Length -gt 200) { $sum = $sum.Substring(0, 200) }
    $det = ((Hide-SgbQSecret $Detail) -replace '\s+', ' ').Trim()
    if ($det.Length -gt 1000) { $det = $det.Substring(0, 1000) }
    $x = [pscustomobject]@{ I = $sum; J = $det; K = (Get-SgbQNow); L = (Get-SgbQNote); M = $script:SgbQVersion }
    try { Invoke-SgbQBacklogFlush } catch { Set-SgbQDown $_.Exception.Message }
    if (-not $q.Down) {
        try {
            [void](Get-SgbQRows)
            Write-SgbQOwnRow $null $script:SgbQL.Done $Result $x
        } catch { Set-SgbQDown $_.Exception.Message }
    }
    if ($q.Down) { Add-SgbQBacklog $Result $x; return 'SHEET_DOWN' }
    return 'NOTE_RECORDED'
}

function Invoke-SgbOutboxSubmit {
    # outbox-submit: append one pending row (action outbox, status Pending, J = branch=/base=/commit=/bundle=) and return the token.
    # Takes no queue turn and no NAS lock. A sheet error is not hidden: it throws, so the caller reports it and the bundle is not orphaned silently.
    param([string]$Repo, [string]$Summary, [string]$Detail)
    $q = $script:SgbQ
    $q.On = $true; $q.Token = (New-SgbQToken); $q.External = $false; $q.Repo = $Repo; $q.Action = 'outbox'
    $q.Enter = Get-SgbQNow; $q.Finished = $false
    $sum = ((Hide-SgbQSecret $Summary) -replace '\s+', ' ').Trim()
    if ($sum.Length -gt 200) { $sum = $sum.Substring(0, 200) }
    $det = ((Hide-SgbQSecret $Detail) -replace '\s+', ' ').Trim()
    if ($det.Length -gt 1000) { $det = $det.Substring(0, 1000) }
    $x = [pscustomobject]@{ I = $sum; J = $det; K = ''; L = (Get-SgbQNote); M = $script:SgbQVersion }
    [void](Get-SgbQRows)
    Write-SgbQOwnRow $null $script:SgbQL.Pending '' $x
    return $q.Token
}

function Get-SgbOutboxPending([string]$Repo) {
    # Pending outbox rows of one repo, oldest first (sheet order). The drainer works them in this order.
    $all = Get-SgbQRows
    return @($all | Where-Object { $_.Repo -eq $Repo -and $_.Action -eq 'outbox' -and $_.Status -eq $script:SgbQL.Pending } | Sort-Object { [int]$_.Row })
}

function Set-SgbOutboxRowResult($Row, [string]$Result) {
    # The drainer writes the outcome back to the submitter's own row: status done, result text. Write-SgbQOwnRow works
    # on $q.Token, so the row's token is borrowed for the write and the drainer's own token is restored afterwards.
    $q = $script:SgbQ
    $keep = @($q.Token, $q.Held, $q.Status)
    try {
        $q.Token = $Row.Token; $q.Held = ''
        Write-SgbQOwnRow $Row $script:SgbQL.Done (Hide-SgbQSecret $Result)
    } finally { $q.Token = $keep[0]; $q.Held = $keep[1]; $q.Status = $keep[2] }
}
