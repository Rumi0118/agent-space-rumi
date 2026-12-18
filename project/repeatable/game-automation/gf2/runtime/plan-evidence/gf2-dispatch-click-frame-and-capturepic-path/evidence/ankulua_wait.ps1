# O3 waiting protocol for Ankulua.py: poll every 120 s, at most 60 min counted from T0 (first observed running).
# Read-only: never kills, never edits. Exit code 0 = no -r ..\Ankulua process (gate open); 2 = timeout (BLOCKED).
$T0 = [datetime]'2026-10-15 10:35:56'
$deadline = $T0.AddMinutes(60)
$log = '<LEGACY-BACKUP-REPO>\plans\gf2-dispatch-click-frame-and-capturepic-path\evidence\O3_Ankulua_wait_log.txt'
function Poll {
  $m = @(Get-CimInstance Win32_Process | Where-Object { $_.Name -match '^(java|javaw)\.exe$' -and $_.CommandLine -match '-r \.\.\\Ankulua' })
  $lf = '<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt'
  $lock = if (Test-Path $lf) { '[' + (Get-Content $lf -Raw).Trim() + '] mtime=' + (Get-Item $lf).LastWriteTime.ToString('HH:mm:ss') } else { 'absent' }
  $line = "{0} Ankulua procs={1} PIDs={2} lock={3}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m.Count, (($m | ForEach-Object { $_.ProcessId }) -join ','), $lock
  Add-Content -Path $log -Value $line -Encoding utf8
  return $m.Count
}
Add-Content -Path $log -Value "=== wait start T0=$($T0.ToString('yyyy-MM-dd HH:mm:ss')) deadline=$($deadline.ToString('yyyy-MM-dd HH:mm:ss')) interval=120s ===" -Encoding utf8
while ($true) {
  $n = Poll
  if ($n -eq 0) { Add-Content -Path $log -Value "GATE OPEN: no -r ..\Ankulua process" -Encoding utf8; exit 0 }
  if ((Get-Date) -ge $deadline) { Add-Content -Path $log -Value "TIMEOUT at 60 min: Ankulua still running -> BLOCKED" -Encoding utf8; exit 2 }
  Start-Sleep -Seconds 120
}
