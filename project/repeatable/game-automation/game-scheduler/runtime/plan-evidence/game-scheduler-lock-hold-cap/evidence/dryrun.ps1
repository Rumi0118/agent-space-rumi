# Dry-run for lock-hold cap. Loads functions from SKILL.md; process, start, stop and clock are stubbed.
# No real process is stopped or started.
$ErrorActionPreference = 'Stop'
$src  = '<DROPBOX-ROOT>\Game\game-scheduler\SKILL.md'
$real = '<DROPBOX-ROOT>\Game\Ankulua\0AutoLog'
$work = Join-Path $env:TEMP ('lockcap-dryrun-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path "$work\Detail" | Out-Null

$code = Get-Content $src -Raw -Encoding UTF8
$errs = $null
$ast = [System.Management.Automation.Language.Parser]::ParseInput($code, [ref]$null, [ref]$errs)
"parse errors: $($errs.Count)"
$want = 'Get-GameDay','Get-FinishSemPath','Test-GameRunning','Invoke-Bat','Find-LockHolder','Get-SikuliProcessKeys','Stop-LockHolder','Invoke-LockCap','Test-LockCapHold','Invoke-Tick'
foreach ($f in $ast.FindAll({ param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true)) {
    if ($want -contains $f.Name) { Invoke-Expression $f.Extent.Text }
}
Invoke-Expression ([regex]::Match($code, '(?m)^\$LockCapMinutes = .*$').Value)

$script:Now = $null
function Get-Date { param($Format) $d = if ($script:Now) { $script:Now } else { [datetime]::Now }; if ($Format) { $d.ToString($Format) } else { $d } }
function Write-SchedLog($m) { $script:Logs += $m }
function Update-TrayMenu {}
function Invoke-SyncCleanup {}
function Invoke-SyncAndArchive {}
function Watch-RunningProcess {}
function Invoke-CompressGameLogs {}
function Stop-GameScripts { $script:Logs += 'STUB Stop-GameScripts' }
function Get-CimInstance { param($ClassName, $Filter) $script:Fake | Where-Object { $Filter -like "*$($_.Name)*" } }
function Stop-Process { param($Id, [switch]$Force, $ErrorAction) $script:Stopped += $Id; $script:Fake = @($script:Fake | Where-Object ProcessId -ne $Id) }
function Start-Process {
    param($FilePath, $ArgumentList, $WindowStyle, [switch]$PassThru)
    if ($script:StartFails) { throw 'stub start failure' }
    $script:Started += "$ArgumentList takeover=$($env:GS_REBOOT_TAKEOVER)"
    [pscustomobject]@{ Id = 999; HasExited = $false }
}

$SKL = 'X:\SKL'
$Bats = @{}; foreach ($n in 'Ankulua','Bahamut','Nikke','GF2','RemoteReboot') { $Bats[$n] = "$SKL\$n.bat" }
$LogPath = $work
$SemFile = Join-Path $work 'RemoteRun_lock.txt'
$NASGamePath = "$work\nas"

function P($id, $name, $cmd) { [pscustomobject]@{ ProcessId = $id; Name = $name; CommandLine = $cmd; CreationDate = [datetime]'2026-12-14T08:00:00' } }
function Reset {
    $script:Logs = @(); $script:Stopped = @(); $script:Started = @(); $script:StartFails = $false; $script:RunningProcs = @{}
    $script:Fake = @(
        (P 1 'cmd.exe'  'cmd /c "X:\SKL\Nikke.bat"'), (P 2 'java.exe' 'java -jar sikulix.jar -r ..\Nikke.sikuli'),
        (P 3 'java.exe' 'java -jar sikulix.jar -r ..\Ankulua.sikuli'), (P 4 'cmd.exe' 'cmd /c "X:\SKL\GF2.bat"'),
        (P 5 'java.exe' 'java -jar sikulix.jar -r ..\GF2.sikuli'), (P 6 'java.exe' 'java -jar sikulix.jar -r fix1214.sikuli'))
    Get-ChildItem $work -File | Remove-Item -Force; Get-ChildItem "$work\Detail" -File | Remove-Item -Force
}
function Set-Lock($t) { Set-Content $SemFile 'lock'; (Get-Item $SemFile).LastWriteTime = $t }
function Set-FakeHolder($game, $minutesAgo) {
    $t = [datetime]::Now.AddMinutes(-$minutesAgo)
    Set-Content (Join-Path $work ("{0}_{1}_Log.txt" -f $game, $t.ToString('yyyy-MM-dd'))) ("{0}_{1} created." -f $t.ToString('HH:mm:ss'), $SemFile) -Encoding UTF8
    Set-Lock $t
}
$script:pass = 0; $script:fail = 0
function Check($label, $cond) { if ($cond) { $script:pass++; "PASS  $label" } else { $script:fail++; "FAIL  $label" } }

"--- holder identification on real logs"
Reset
foreach ($n in 'Nikke_2026-12-14_Log.txt','GF2_2026-12-14_Log.txt') { Copy-Item "$real\$n" $work }
Check 'Nikke lock 12-14 10:00:13 -> Nikke' ((Find-LockHolder ([datetime]'2026-12-14T10:00:13')) -eq 'Nikke')
Check 'GF2 lock 12-14 08:45:40 -> GF2'     ((Find-LockHolder ([datetime]'2026-12-14T08:45:40')) -eq 'GF2')
Check 'Bahamut lock 12-14 04:10:54 -> none' ($null -eq (Find-LockHolder ([datetime]'2026-12-14T04:10:54')))
$old = '<NAS-SMB>\OldData\00 Old Game Log\Record\GF2_2026-10-27_Log.txt'
if (Test-Path $old) {
    Copy-Item $old $work
    $line = Get-Content "$work\GF2_2026-10-27_Log.txt" -Encoding UTF8 | Select-String 'RemoteRun_lock\.txt created\.' | Select-Object -Last 1
    $t = [datetime]("2026-10-27T" + $line.Line.Substring(0, 8))
    Check "archived GF2 10-27 lock $($t.ToString('HH:mm:ss')) -> GF2" ((Find-LockHolder $t) -eq 'GF2')
} else { "SKIP  archived GF2 10-27 log not found" }

"--- thresholds"
foreach ($c in @(@('Nikke',239,$false), @('Nikke',241,$true), @('GF2',149,$false), @('GF2',151,$true))) {
    Reset; Set-FakeHolder $c[0] $c[1]
    Check "$($c[0]) held $($c[1]) min -> act=$($c[2])" ((Invoke-LockCap) -eq $c[2])
}
Reset; Set-Lock ([datetime]::Now.AddMinutes(-600))
Check 'unknown holder (600 min) -> no action' ((-not (Invoke-LockCap)) -and $script:Stopped.Count -eq 0 -and $script:Started.Count -eq 0)

"--- steps 1-4"
Reset; Set-FakeHolder 'Nikke' 241; $before = (Get-Item $SemFile).LastWriteTime
$r = Invoke-LockCap
$script:Logs | ForEach-Object { "      log: $_" }
Check 'step1 log names holder and duration' ([bool]($script:Logs -match 'Lock cap: Nikke held lock 24\d min'))
Check 'step2 only Nikke processes stopped (1,2)' ((($script:Stopped | Sort-Object) -join ',') -eq '1,2')
Check 'step3 lock kept' (Test-Path $SemFile)
Check 'step3 RemoteReboot started with takeover=1' ($script:Started.Count -eq 1 -and $script:Started[0] -match 'RemoteReboot.*takeover=1')
Check 'step3 env var cleared afterwards' (-not $env:GS_REBOOT_TAKEOVER)
Check 'step3 lock time updated after successful start' ((Get-Item $SemFile).LastWriteTime -gt $before)
Check 'step3 next call does nothing' (-not (Invoke-LockCap))

Reset; Set-FakeHolder 'Nikke' 241; $before = (Get-Item $SemFile).LastWriteTime
$script:Fake += P 7 'java.exe' 'java -jar sikulix.jar -r ..\RemoteReboot.sikuli'
$r = Invoke-LockCap
Check 'RemoteReboot already running -> lock time unchanged, nothing started' ($r -and $script:Started.Count -eq 0 -and (Get-Item $SemFile).LastWriteTime -eq $before)
Reset; Set-FakeHolder 'Nikke' 241; $before = (Get-Item $SemFile).LastWriteTime; $script:StartFails = $true
$r = Invoke-LockCap
Check 'start failure -> lock kept, time unchanged' ($r -and (Test-Path $SemFile) -and (Get-Item $SemFile).LastWriteTime -eq $before -and -not $env:GS_REBOOT_TAKEOVER)

"--- step 5 hold"
Reset; Set-FakeHolder 'Nikke' 241; $null = Invoke-LockCap
Check 'held while queued scripts alive' (Test-LockCapHold 'Nikke')
$script:Fake = @(P 7 'java.exe' 'java -jar sikulix.jar -r ..\RemoteReboot.sikuli')
Check 'held while RemoteReboot alive' (Test-LockCapHold 'Nikke')
$script:Fake = @(P 8 'java.exe' 'java -jar sikulix.jar -r ..\Ankulua.sikuli')
Check 'released when queued and RemoteReboot ended (new Ankulua ignored)' (-not (Test-LockCapHold 'Nikke'))
Check 'marker removed' (-not (Test-Path "$work\Detail\game-scheduler_hold_Nikke.txt"))
Reset; Set-FakeHolder 'Nikke' 241; $script:Fake = @(P 2 'java.exe' 'java -jar sikulix.jar -r ..\Nikke.sikuli'); $null = Invoke-LockCap
$script:Fake = @()
Check 'empty queue -> released after RemoteReboot ends' (-not (Test-LockCapHold 'Nikke'))

"--- tick: hour<4 removed, 04:00 cleanup, hold in trigger path"
Reset; $script:Fake = @(); $script:Now = [datetime]'2026-12-15T01:00:00'; Invoke-Tick
Check '01:00 tick runs and triggers Nikke' ([bool]($script:Started -match 'Nikke\.bat') -and -not ($script:Logs -match 'hour < 4'))
Reset; $script:Fake = @(); $script:Now = [datetime]'2026-12-15T04:00:00'; Invoke-Tick
Check '04:00 first tick: cleanup + RemoteReboot only, takeover off' ([bool]($script:Logs -match 'STUB Stop-GameScripts') -and $script:Started.Count -eq 1 -and $script:Started[0] -match 'RemoteReboot.*takeover=$')
Reset; $script:Now = [datetime]'2026-12-15T10:00:00'
Set-Content "$work\Detail\game-scheduler_hold_Nikke.txt" 'hold','3,639000000000000000'
$script:Fake = @(P 7 'java.exe' 'java -jar sikulix.jar -r ..\RemoteReboot.sikuli'); Invoke-Tick
Check 'tick skips held Nikke, still triggers GF2' ([bool]($script:Logs -match 'Nikke skip: lock-cap hold') -and [bool]($script:Started -match 'GF2\.bat') -and -not ($script:Started -match 'Nikke\.bat'))
$script:Logs | Where-Object { $_ -match 'ERROR' }

"--- result: pass=$($script:pass) fail=$($script:fail)"
Remove-Item $work -Recurse -Force
