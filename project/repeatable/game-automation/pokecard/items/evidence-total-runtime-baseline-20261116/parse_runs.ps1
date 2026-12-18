# Parse PokeCard main logs (newest-first) and compute per-run phase durations. READ-ONLY.
# NOTE: keep this file ASCII-only. PowerShell 5.1 reads BOM-less files as ANSI; a multi-byte
#       char before a line break swallowed the next line once (min_friend_click came out empty).
# Usage: powershell -NoProfile -File parse_runs.ps1 -From 2026-10-20 -OutCsv runs.csv
# Input: NAS archive <NAS-SMB>\OldData\00 Old Game Log\Record + local 0AutoLog (local wins on same name)
# Each `PokeCard start` line = one run. Phase markers = FIRST occurrence inside that run:
#   fc/dg/dr/mr = `Status: friend_click / daily_get / daily_reward / mail_receive`
#   spvpEnd     = `RunSelfPVP COMPLETE`
#   end         = `GREEN LIGHT complete run`  (missing -> not a finished run)
#   wins5       = a `win count: 5/5` line seen in this run (selfPVP battles were done in THIS run)
# Run is filed under its START date. Negative time difference = crossed midnight (+24h).
param([string]$From = '2026-10-20', [string]$OutCsv = '')
$nas = '<NAS-SMB>\OldData\00 Old Game Log\Record'
$loc = 'D:\Dropbox\ImageShare\Dropbox\Game\Ankulua\0AutoLog'
$files = @{}
foreach ($dir in @($nas, $loc)) {
    Get-ChildItem $dir -Filter 'PokeCard_2026-*-*_Log.txt' -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '^PokeCard_(\d{4}-\d\d-\d\d)_Log\.txt$' -and $matches[1] -ge $From } |
        ForEach-Object { $files[$_.Name] = $_.FullName }
}
function Mins($a, $b) {
    if (-not $a -or -not $b) { return $null }
    $d = ([datetime]::ParseExact($b, 'HH:mm:ss', $null) - [datetime]::ParseExact($a, 'HH:mm:ss', $null)).TotalMinutes
    if ($d -lt 0) { $d += 1440 }
    return [math]::Round($d)
}
$rows = @()
foreach ($name in ($files.Keys | Sort-Object)) {
    $L = Get-Content $files[$name] -Encoding UTF8
    [array]::Reverse($L)
    $cur = $null
    foreach ($l in $L) {
        if ($l -notmatch '^(\d\d:\d\d:\d\d)_(.*)$') { continue }
        $t = $matches[1]; $m = $matches[2]
        if ($m -match '^PokeCard start') {
            $cur = [ordered]@{ date = $name.Substring(9, 10); start = $t; branch = ''; wins5 = $false; fc = ''; dg = ''; dr = ''; mr = ''; spvpEnd = ''; end = '' }
            $rows += , $cur
            continue
        }
        if (-not $cur) { continue }
        if ($m -match 'MAIN: daily_reward NOT done') { $cur.branch = 'SelfPVP+Pool50' }
        elseif ($m -match 'RunPool START target=random' -and -not $cur.branch) { $cur.branch = 'RandomPool20' }
        if ($m -match '^win count: 5/5') { $cur.wins5 = $true }
        if ($m -match '^Status: friend_click' -and -not $cur.fc) { $cur.fc = $t }
        if ($m -match '^Status: daily_get' -and -not $cur.dg) { $cur.dg = $t }
        if ($m -match '^Status: daily_reward' -and -not $cur.dr) { $cur.dr = $t }
        if ($m -match '^Status: mail_receive' -and -not $cur.mr) { $cur.mr = $t }
        if ($m -match 'RunSelfPVP COMPLETE') { $cur.spvpEnd = $t }
        if ($m -match 'GREEN LIGHT complete run') { $cur.end = $t }
    }
}
$out = foreach ($r in $rows) {
    $fin = [bool]($r.branch -eq 'SelfPVP+Pool50' -and $r.spvpEnd -and $r.end)
    [pscustomobject]@{
        date = $r.date; start = $r.start; branch = $r.branch
        finished = $fin
        full_run = [bool]($fin -and $r.wins5)
        min_start_to_fc  = Mins $r.start $r.fc
        min_friend_click = Mins $r.fc $r.dg
        min_daily_get    = Mins $r.dg $r.dr
        min_daily_reward = Mins $r.dr $r.mr
        min_mail_receive = Mins $r.mr $r.spvpEnd
        min_spvp_total   = Mins $r.start $r.spvpEnd
        min_pool50       = Mins $r.spvpEnd $r.end
        min_total        = Mins $r.start $r.end
        end = $r.end
    }
}
if ($OutCsv) { $out | Export-Csv $OutCsv -NoTypeInformation -Encoding UTF8 }
$out | Format-Table -AutoSize | Out-String -Width 300
foreach ($set in @(@('full_run (finished + selfPVP 5/5 done in this run)', 'full_run'), @('finished (any finished SelfPVP+Pool50 run)', 'finished'))) {
    $c = @($out | Where-Object { $_.($set[1]) })
    ''
    '--- {0}: n={1} ---' -f $set[0], $c.Count
    foreach ($col in 'min_start_to_fc', 'min_friend_click', 'min_daily_get', 'min_daily_reward', 'min_mail_receive', 'min_spvp_total', 'min_pool50', 'min_total') {
        $v = @($c | ForEach-Object { $_.$col } | Where-Object { $_ -ne $null } | Sort-Object)
        if ($v.Count) {
            $i25 = [int][math]::Floor(($v.Count - 1) * 0.25); $i50 = [int][math]::Floor(($v.Count - 1) * 0.5); $i75 = [int][math]::Floor(($v.Count - 1) * 0.75)
            '{0,-17} n={1,2} min={2,3} p25={3,3} median={4,3} p75={5,3} max={6,3}' -f $col, $v.Count, $v[0], $v[$i25], $v[$i50], $v[$i75], $v[-1]
        }
    }
}
