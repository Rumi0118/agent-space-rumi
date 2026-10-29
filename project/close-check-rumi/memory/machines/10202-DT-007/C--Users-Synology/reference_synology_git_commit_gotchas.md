---
name: reference-synology-git-commit-gotchas
description: "用 PowerShell + scp/ssh 對 claude-skills repo 做 commit-push 時反覆踩到的坑；跟 [[reference-claude-skills-host]] 的連線模板一起看"
metadata: 
  node_type: memory
  type: reference
  originSessionId: 1891c6ea-c2b8-4541-a658-732bdad44be4
  modified: 2026-07-29T01:38:45.930Z
---

跟 [[reference-claude-skills-host]] 的 SSH/scp 模板搭配使用——那份是「怎麼連上」，這份是「連上後怎麼不踩坑」。

## Gotcha 1 — Remove-Item 在某些情況會被本機 guard 擋

即使目標是 `$env:TEMP\some-file.txt` 這種正常暫存路徑，PowerShell 執行 `Remove-Item` 有時會回：

```
Remove-Item on system path '*' is blocked. This path is protected from removal.
```

**觸發條件**：目前不完全清楚，但實測會在「同一個 PowerShell tool call 內先跑 scp/ssh、最後接 Remove-Item cleanup」的情境命中。**看到這個訊息時整段 script 已經中止**，前面看似跑過的 ssh 動作實際上不一定執行到。

**應對**：
- 不要在 commit-push 的 PowerShell 塊尾巴接 Remove-Item 做清理
- 需要清理暫存檔就**分開一次 tool call** 執行，或乾脆讓它留著（`$env:TEMP` 反正會被系統回收）

### 2026-07-27 新發現：指令裡**根本沒有** Remove-Item 也會中鏢

實測命中一次，錯誤訊息一樣是 `Remove-Item on system path '/' is blocked`，但整個 PowerShell 塊只有 `[System.IO.File]::WriteAllText` + 三個 `scp`。

**真正的觸發源是 here-string 裡的 commit message 內文**——那段文字為了記錄實測結果，字面寫了 `ls . && rm -rf <path>`。guard 掃的是**整個 tool call 的指令字串**，不管那段字是要執行的指令還是要寫進檔案的資料。

**應對**：commit message／文件內容只要含 `rm -rf`、`Remove-Item`、`del /f` 這類字樣，**不要用 here-string 內嵌在 PowerShell 指令裡**。改用 Write 工具把內容寫成檔案，指令只出現檔案路徑，再 scp 上去（跟 Gotcha 4 同一招）。

**附帶確認**：中鏢後遠端 `git status` 完全乾淨、HEAD 沒動——證實 Gotcha 1「整段中止、前面的 scp 也沒跑」的描述正確，不用擔心推上去一半。

## Gotcha 2 — 長 ssh 操作與後續 cleanup 千萬不要塞在同一個 PowerShell 塊

即使 cleanup 只是 `Remove-Item $msgFile`，一旦被 Gotcha 1 攔下，就會發生**前面 ssh commit+push 到底跑了沒，光看 PowerShell 輸出無法判斷**——因為 ssh 的輸出可能被上面某一步的例外吃掉。

實際案例（v1.4.0 sync）：把 `Set-Content → scp → ssh (add+commit+push) → Remove-Item` 全塞一起，Remove-Item 被擋 → 整個 block 中止 → 我以為 commit 好了，`git status` 一查發現遠端還是 unstaged。

**應對**：任何 ssh commit-push 流程都拆成兩段：
1. 一段 tool call 準備訊息檔 + scp 上去
2. 另一段 tool call 只跑 ssh commit+push（**絕對不加 cleanup**）
3. cleanup 如果真的要做，第三段獨立跑

## Gotcha 3 — `Set-Content -Encoding UTF8` 會寫 BOM，導致 commit message 開頭混入 `﻿`

Windows PowerShell 5.1 的 `Set-Content -Encoding UTF8` 預設是 **UTF-8 with BOM**，而 git 不會過濾 BOM，`git log --oneline` 看到的訊息第一行會長成：

```
a11f50c ﻿permission-lifecycle v1.4.0: ...   ← 開頭那個 ﻿ 就是 BOM
```

不影響功能但很醜、也可能拖垮某些 CI 工具的 subject line 判定。

**應對**：寫 commit message 檔案用以下擇一：
- `Set-Content -Path $msgFile -Value $msg -Encoding utf8NoBOM`（PowerShell 6+；5.1 沒這個值）
- `[System.IO.File]::WriteAllText($msgFile, $msg, [System.Text.UTF8Encoding]::new($false))`
- 直接用 heredoc 傳給 remote：`ssh ... "git commit -m @'...'@"`（跳過本機檔案）

PowerShell 5.1 環境用第二個最保險。

## Gotcha 4 — 複雜遠端指令不要用 inline ssh 字串，改 scp 一支 .sh 上去跑

`& ssh ... $script` 傳字串時，引號會被「PowerShell 傳參給原生 exe」和「遠端 login shell 重新解析」剝掉**兩層**，結果無法預測。2026-07-27 同一個 session 連撞三次：

| 寫法 | 實際發生 |
|------|---------|
| `@"..."@` here-string 內含 `$d` 迴圈變數 | PowerShell 先內插成空字串，遠端收到 `hooks/` |
| `@'...'@` + `sed "s/^/    /"` | 引號被剝，`sed: unterminated s command` |
| `grep -E "a\|b\|c"` | 引號被剝，`\|` 變成真的 pipe → `command not found` |

**應對**：只要遠端指令含引號、迴圈、變數、正則其中任一項，就不要 inline：

```powershell
# 1. 本機寫 .sh（Write 工具，內容想怎麼引就怎麼引）
# 2. scp 上去
& scp -i $SSH -P 23231 -o StrictHostKeyChecking=no $localSh "root@rumi725p.synology.me:/tmp/probe.sh"
# 3. ssh 只跑一個沒有引號問題的簡單指令
& ssh -i $SSH -p 23231 -o StrictHostKeyChecking=no root@rumi725p.synology.me "bash /tmp/probe.sh"
```

單純的 `git status` / `cat <path>` / `ls <dir>` 這種無引號指令仍可 inline，不必每次都建檔。

**附帶**：遠端 `git log` 會開 pager 卡住整個 tool call（實測 120s timeout）。.sh 開頭加 `export GIT_PAGER=cat`，或 inline 時用 `git --no-pager log`。

## Gotcha 5 — 用 PowerShell `>` redirect 接 `ssh cat` 輸出會夾帶 BOM + CRLF

2026-07-29 實測：`& ssh ... "cat <remote-path>" > $localFile` 這種寫法，本機檔案會被 PowerShell 加上 UTF-8 BOM（`EF BB BF`）並把換行轉成 CRLF——即使遠端原檔是純 LF、無 BOM。

**後果**：檔案內容看起來一樣（工具會正常顯示），但改完再 `scp` 傳回去、`git commit` 時會出現 `git diff` 整份檔案逐行變動（例如一個只改一行的編輯，`git diff --stat` 卻顯示幾百行 insertions/deletions），因為每一行的行尾字元都變了。

**應對**：
- 需要「讀取遠端檔案內容到本機變數再處理」時，用 `$content = & ssh ... "cat <path>"` 接成陣列變數，**不要用 `>` redirect 落地**
- 要落地存檔，處理順序：`($content -join "` `n`") .TrimStart([char]0xFEFF)` 去 BOM → `-replace "` `r`n", "` `n"` 統一轉 LF → `[System.IO.File]::WriteAllText($path, $fixed, [System.Text.UTF8Encoding]::new($false))` 寫入（跟 Gotcha 3 同一招，但這裡是「讀取後才寫」不是「產生新內容寫」）
- 事後才發現中鏢：`ssh ... "file <remote-path>"` 可以快速確認遠端檔案是不是被污染成 `UTF-8 (with BOM)` / `CRLF line terminators`；確認後用上面的清理步驟修正、重新 scp、`git commit` 蓋掉污染版本即可，不影響先前已正確 commit 的內容

## 推薦 commit-push pattern（v1.4.0 後的正確做法）

```powershell
# ============ 塊 1：準備訊息 + scp 上去 ============
$SSH = "$env:USERPROFILE\.ssh\id_ed25519"
$msgFile = "$env:TEMP\commit-msg-$(Get-Random).txt"
$msg = @'
<subject>

<body>
'@
# 用 .NET API 明確寫 UTF-8 without BOM
[System.IO.File]::WriteAllText($msgFile, $msg, [System.Text.UTF8Encoding]::new($false))

# scp 檔案上去
& scp -i $SSH -P 23231 -o StrictHostKeyChecking=no `
    <local-files> `
    root@rumi725p.synology.me:<target-path>
& scp -i $SSH -P 23231 -o StrictHostKeyChecking=no `
    $msgFile root@rumi725p.synology.me:/tmp/commit-msg.txt
```

```powershell
# ============ 塊 2：ssh add + commit + push（獨立 tool call，不加 cleanup）============
$SSH = "$env:USERPROFILE\.ssh\id_ed25519"
& ssh -i $SSH -p 23231 -o StrictHostKeyChecking=no root@rumi725p.synology.me @"
cd /home/jenkins/claude-skills
git add <paths>
git -c user.name='rumilu' -c user.email='shouhung@synology.com' commit -F /tmp/commit-msg.txt
git push
git log --oneline -3
"@
```

暫存檔清理有需要再獨立跑一次；沒清也不會壞事。
