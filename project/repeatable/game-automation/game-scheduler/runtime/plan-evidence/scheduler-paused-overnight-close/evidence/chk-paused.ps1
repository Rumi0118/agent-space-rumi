param([int]$ExpectTimeoutHits = 0)
$item = '<LEGACY-BACKUP-REPO>\project\repeatable\game-automation\game-scheduler\items\done-scheduler-paused-overnight-1216-20261217.md'
$dir = '<DROPBOX-ROOT>\Game\game-scheduler'
$t = Get-Content -LiteralPath $item -Raw -Encoding UTF8
$fail = 0
foreach ($h in '## 成因', '## 處置') { if ($t -notmatch [regex]::Escape($h)) { Write-Output "FAIL: item lacks $h"; $fail++ } }
$hits = 0
foreach ($f in 'SKILL.md', 'game-scheduler.ps1') { $hits += @(Select-String -LiteralPath (Join-Path $dir $f) -Pattern '暫停逾時' -SimpleMatch).Count }
Write-Output "timeout-keyword hits=$hits expected=$ExpectTimeoutHits"
if ($hits -ne $ExpectTimeoutHits) { Write-Output 'FAIL: hit count differs'; $fail++ }
$cut = [datetime]'2026-12-16'
foreach ($f in 'SKILL.md', 'game-scheduler.ps1') { $m = (Get-Item (Join-Path $dir $f)).LastWriteTime; Write-Output "$f mtime=$m"; if ($m -ge $cut) { Write-Output "FAIL: $f changed"; $fail++ } }
if ($fail) { Write-Output "RESULT: RED fail=$fail"; exit 1 } else { Write-Output 'RESULT: GREEN'; exit 0 }
