# sgb-lhd-spec.ps1 -- content assertion: SPEC section 11 carries the lock-holder-drains clauses ob-1, ob-2, ob-3.
$ErrorActionPreference = 'Stop'
$specPath = 'C:\Users\User\.claude\agent-space-rumi\project\synology-agent-script-maintain\Synology-git-backend-SPEC.md'
$t = [IO.File]::ReadAllText($specPath, [Text.Encoding]::UTF8)
$i = $t.IndexOf('## 11.')
$sec = if ($i -ge 0) { $t.Substring($i) } else { '' }
$fails = 0
function Check([string]$n, [bool]$ok) { if ($ok) { Write-Output "  ok   $n" } else { Write-Output "  FAIL $n"; $script:fails++ } }
Check 'L1 section 11 exists' ($sec.Length -gt 0)
Check 'L2 ob-1 registers then tries the NAS lock once, no wait, no LOCK_TIMEOUT' ($sec -match 'ob-1[^\r\n]*\u767b\u8a18[^\r\n]*\u53ea\u8a66\u4e00\u6b21\u53d6 NAS \u9396')
Check 'L3 ob-2 has no dedicated drainer: whoever holds the lock drains' ($sec -match 'ob-2[^\r\n]*\u6c92\u6709\u5c08\u7528\u8655\u7406\u8005[^\r\n]*\u62ff\u5230\u9396\u5c31\u662f\u6d88\u5316\u8005')
Check 'L4 ob-2 drains until no pending before releasing the lock' ($sec -match 'ob-2[^\r\n]*\u4e00\u76f4\u6d88\u5316\u5230\u6c92\u6709 pending \u624d\u653e\u9396')
Check 'L5 ob-2 any machine can drain another machine row' ($sec -match 'ob-2[^\r\n]*\u4efb\u4f55\u4e00\u53f0\u96fb\u8166\u90fd\u80fd\u6d88\u5316\u5225\u53f0\u767b\u8a18\u7684\u5217')
Check 'L6 ob-3 exists: after release re-check, retry the lock if pending' ($sec -match 'ob-3[^\r\n]*\u653e\u9396\u5f8c\u518d\u67e5\u4e00\u6b21\u8868\u683c[^\r\n]*\u518d\u8a66\u53d6\u9396')
Check 'L7 the old text is gone (no lock taken / only one dedicated processor)' ($sec -notmatch '\u4e0d\u53d6 NAS \u9396' -and $sec -notmatch '\u53ea\u6709\u4e00\u500b\u5c08\u9580\u7684\u8655\u7406\u8005')
if ($fails -gt 0) { Write-Output "FAIL: $fails check(s) failed"; exit 1 }
Write-Output 'SGB-LHD-SPEC: all ok'
exit 0
