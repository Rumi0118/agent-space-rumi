param([string]$Label = "")
"=== P1 check [$Label] at $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') ==="
"--- java/javaw processes (Win32_Process)"
Get-CimInstance Win32_Process | Where-Object { $_.Name -match '^(java|javaw)\.exe$' } | ForEach-Object {
  "PID=$($_.ProcessId) PPID=$($_.ParentProcessId) Created=$($_.CreationDate.ToString('yyyy-MM-dd HH:mm:ss')) Name=$($_.Name)"
  "  CMD=$($_.CommandLine)"
}
"--- matches by script"
foreach ($n in 'GF2','Bahamut','Ankulua','PokeCard','Nikke') {
  $m = @(Get-CimInstance Win32_Process | Where-Object { $_.Name -match '^(java|javaw)\.exe$' -and $_.CommandLine -match ('-r \.\.\\' + $n) })
  "-r ..\$n : $($m.Count) process(es)" + $(if ($m.Count) { " PIDs=" + (($m | ForEach-Object { $_.ProcessId }) -join ',') } else { "" })
}
"--- RemoteRun_lock.txt (read-only)"
$lf = '<DROPBOX-ROOT>\Game\Ankulua\0AutoLog\RemoteRun_lock.txt'
if (Test-Path $lf) { "exists; content=[" + (Get-Content $lf -Raw).Trim() + "]; LastWriteTime=" + (Get-Item $lf).LastWriteTime.ToString('yyyy-MM-dd HH:mm:ss') } else { "lock file absent" }
