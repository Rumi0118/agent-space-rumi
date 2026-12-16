# sgb-hb-spec.ps1 -- content assertion: SPEC section 11 carries the heartbeat clauses ob-4, ob-5.
$ErrorActionPreference = 'Stop'
$specPath = 'C:\Users\User\.claude\agent-space-rumi\project\synology-agent-script-maintain\Synology-git-backend-SPEC.md'
$t = [IO.File]::ReadAllText($specPath, [Text.Encoding]::UTF8)
$i = $t.IndexOf('## 11.')
$sec = if ($i -ge 0) { $t.Substring($i) } else { '' }
$fails = 0
function Check([string]$n, [bool]$ok) { if ($ok) { Write-Output "  ok   $n" } else { Write-Output "  FAIL $n"; $script:fails++ } }
Check 'H1 section 11 exists' ($sec.Length -gt 0)
Check 'H2 ob-4 holder updates heartbeat after every step' ($sec -match 'ob-4[^\r\n]*\u6bcf\u505a\u5b8c\u4e00\u500b\u6b65\u9a5f\u5c31\u66f4\u65b0 heartbeat')
Check 'H3 ob-4 dead holder (owner file over 600 s) is taken over by the next request' ($sec -match 'ob-4[^\r\n]*600 \u79d2\u6c92\u66f4\u65b0[^\r\n]*\u63a5\u624b\u9019\u628a\u9396')
Check 'H4 ob-4 live holder is not taken over' ($sec -match 'ob-4[^\r\n]*\u9084\u6d3b\u8457[^\r\n]*\u4e0d\u63a5\u624b')
Check 'H5 ob-5 checks the lock is still ours before the next mutating step' ($sec -match 'ob-5[^\r\n]*\u4e0b\u4e00\u500b\u6703\u6539\u52d5 NAS \u7684\u6b65\u9a5f\u4e4b\u524d\u5148\u6aa2\u67e5\u9396\u9084\u662f\u4e0d\u662f\u81ea\u5df1\u7684')
Check 'H6 ob-5 stops and reports LOCK_LOST' ($sec -match 'ob-5[^\r\n]*\u7acb\u5373\u505c\u624b[^\r\n]*LOCK_LOST')
Check 'H7 ob-5 states the no-overlap guarantee does not cover check-to-step-end' ($sec -match 'ob-5[^\r\n]*\u4e0d\u4fdd\u8b49\u4e0d\u8207\u65b0\u6301\u6709\u8005\u91cd\u758a')
if ($fails -gt 0) { Write-Output "FAIL: $fails check(s) failed"; exit 1 }
Write-Output 'SGB-HB-SPEC: all ok'
exit 0
