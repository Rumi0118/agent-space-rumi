# test-attribution.ps1 -- O3 / O4 acceptance matrix for the repo-freshness attribution fix.
#
# Runs the REAL hook scripts against a throwaway repo via $env:REPO_FRESHNESS_REPO, with
# $env:CLAUDE_CODE_SESSION_ID controlled per scenario. $prev is set by writing the state file
# directly, which is how the hook itself stores it.
#
# Scenarios 2 and 4 are the load-bearing ones:
#   2 = the entire point of the change (own commits must be silent)
#   4 = regression test for the empty-sid under-reporting hole found in review round 2

$ErrorActionPreference = 'Continue'
$HOOKS = '<USER-HOME>\.claude\hooks\repo-freshness'
# 拋棄式 repo 必須建在 scratchpad，不可建在 evidence/ 底下——那是 workflow-backup 追蹤範圍內，
# 一個內嵌的 .git 會被 git 當成 gitlink（mode 160000）提交進去，變成壞掉的 submodule 參照。
# 2026-08-30 初版就是這樣寫的，實際踩到並已清除。
$ROOT  = Join-Path $env:TEMP 'repo-freshness-attr-test'
$MYSID = 'MY-SESSION-ID-1111'
$PEER  = 'PEER-SESSION-2222'

if (Test-Path $ROOT) { Remove-Item $ROOT -Recurse -Force }
New-Item -ItemType Directory $ROOT | Out-Null
& git init $ROOT --quiet
& git -C $ROOT config user.email t@t
& git -C $ROOT config user.name t

function Commit-As {
    param([string]$File, [string]$Subject, [string]$Sid)
    'x' | Set-Content (Join-Path $ROOT $File)
    & git -C $ROOT add -A
    $m = if ($Sid) { "$Subject`n`nX-Claude-Session: $Sid" } else { $Subject }
    $tmp = Join-Path $env:TEMP "attr-msg.txt"
    [System.IO.File]::WriteAllText($tmp, $m, [System.Text.UTF8Encoding]::new($false))
    & git -C $ROOT commit -q -F $tmp
    Remove-Item $tmp -Force
}

function Run-Drift {
    param([string]$Label, [string]$Prev, [string]$Sid, [string]$Expect)
    $sanitized = if ($Sid) { $Sid -replace '[^A-Za-z0-9_-]','_' } else { 'default' }
    $sd = Join-Path $HOOKS 'state'
    if (-not (Test-Path $sd)) { New-Item -ItemType Directory $sd -Force | Out-Null }
    $sf = Join-Path $sd "head-$sanitized.txt"
    Set-Content -Path $sf -Value $Prev -Encoding ASCII -NoNewline

    $env:REPO_FRESHNESS_REPO = $ROOT
    if ($Sid) { $env:CLAUDE_CODE_SESSION_ID = $Sid } else { Remove-Item Env:CLAUDE_CODE_SESSION_ID -EA SilentlyContinue }
    $out  = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $HOOKS 'hook-userpromptsubmit-drift.ps1')
    $code = $LASTEXITCODE
    Remove-Item Env:REPO_FRESHNESS_REPO -EA SilentlyContinue
    Remove-Item Env:CLAUDE_CODE_SESSION_ID -EA SilentlyContinue
    Remove-Item $sf -Force -EA SilentlyContinue

    "=============================================================="
    "SCENARIO: $Label"
    "expect  : $Expect"
    "exit    : $code"
    if ($out) { "stdout  : $out" } else { "stdout  : <SILENT>" }
}

# ---------------------------------------------------------------- build history
Commit-As 'base.txt' 'base commit' $null
$base = & git -C $ROOT rev-parse HEAD

Commit-As 'peer1.txt' 'peer session work' $PEER
$afterPeer = & git -C $ROOT rev-parse HEAD

Commit-As 'mine1.txt' 'my own work' $MYSID
$afterMine = & git -C $ROOT rev-parse HEAD

"##### O3 -- 6 情境驗收矩陣 #####"
""

# 1. only peer
# HEAD 必須退到「自己那筆 commit 還不存在」的位置，否則這個情境會退化成情境 3 的重複。
# （初版就是這樣寫錯的：所有 commit 都先建好，情境 1 的 HEAD 已含 mine1，兩者輸出完全相同，
#   「只有 peer」從未真正被測到——正是「測試看起來過了但測錯東西」的典型。）
& git -C $ROOT checkout -q $afterPeer
Run-Drift '1. 只有 peer commit（HEAD 退至 mine1 之前）' $base $MYSID '回報 1 筆 peer'
& git -C $ROOT checkout -q master

# 2. only own  *** load-bearing ***
Run-Drift '2. 只有自己的 commit  <== 本次改動的唯一目的' $afterPeer $MYSID '靜默'

# 3. mixed
Run-Drift '3. 混合（peer + 自己）' $base $MYSID '只報 peer，檔案清單不含 mine1.txt'

# 4. empty sid  *** load-bearing ***
Run-Drift '4. CLAUDE_CODE_SESSION_ID 為空  <== 漏報洞的迴歸測' $base '' '全部回報（2 筆，含帶 trailer 的 peer）'

# 5. rebased-away prev
& git -C $ROOT checkout -q -b side $base
Commit-As 'side.txt' 'divergent work' $PEER
$sideOld = & git -C $ROOT rev-parse HEAD
& git -C $ROOT rebase master --quiet 2>$null | Out-Null
Run-Drift '5. prev 已被 rebase 改寫' $sideOld $MYSID '走「歷史已改寫」分支'
& git -C $ROOT checkout -q master

# 6. CJK
Commit-As '測試檔案.md' '修正魚缸提醒的落點' $PEER
$afterCjk = & git -C $ROOT rev-parse HEAD
Run-Drift '6. CJK 檔名 + CJK subject' $afterMine $MYSID '可讀中文，非八進位跳脫'

""
"##### O4 -- heartbeat #####"
""
$sd    = Join-Path $HOOKS 'state'
$probe = Join-Path $sd 'head-hbprobe.txt'
$HB    = 'drift hook 的 state 已逾'   # 判讀依據：heartbeat 字樣的有無，不是「總體靜默」
                                       # （測試 repo 無 remote，pull 必然失敗並印分岔 WARNING，
                                       #   那是預期噪音，不可拿來當 heartbeat 的判準）

# 快照真實 session 的 state 檔 mtime，測完還原——不可污染 live state
$snapshot = @{}
Get-ChildItem $sd -Filter 'head-*.txt' -EA SilentlyContinue | ForEach-Object { $snapshot[$_.FullName] = $_.LastWriteTime }

try {
    Set-Content $probe -Value $base -Encoding ASCII -NoNewline
    $env:REPO_FRESHNESS_REPO = $ROOT

    # A. 未逾期
    $o1 = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $HOOKS 'hook-session-start.ps1')
    $c1 = $LASTEXITCODE
    $hb1 = ($o1 -join '') -match $HB
    "SCENARIO: A. state 為今日（未逾期）"
    "expect  : 不含 heartbeat WARNING"
    "exit    : $c1"
    "含 heartbeat 字樣 : $hb1  -> " + $(if (-not $hb1) {'PASS'} else {'FAIL'})

    # B. 逾期
    Get-ChildItem $sd -Filter 'head-*.txt' | ForEach-Object { $_.LastWriteTime = (Get-Date).AddDays(-10) }
    $o2 = & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $HOOKS 'hook-session-start.ps1')
    $c2 = $LASTEXITCODE
    $hb2 = ($o2 -join '') -match $HB
    "=============================================================="
    "SCENARIO: B. 所有 state 檔 mtime = 10 天前（逾期）"
    "expect  : 含 heartbeat WARNING"
    "exit    : $c2"
    "含 heartbeat 字樣 : $hb2  -> " + $(if ($hb2) {'PASS'} else {'FAIL'})
    "stdout  : $o2"
}
finally {
    Remove-Item Env:REPO_FRESHNESS_REPO -EA SilentlyContinue
    Remove-Item $probe -Force -EA SilentlyContinue
    # 還原 live state 檔的 mtime，避免真實 session 下次開場收到假的 heartbeat 警告
    foreach ($k in $snapshot.Keys) { if (Test-Path $k) { (Get-Item $k).LastWriteTime = $snapshot[$k] } }
    "`n(已還原 $($snapshot.Count) 個 live state 檔的 mtime)"
}
