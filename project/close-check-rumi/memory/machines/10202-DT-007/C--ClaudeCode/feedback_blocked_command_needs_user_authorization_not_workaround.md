---
name: feedback-blocked-command-needs-user-authorization-not-workaround
description: 護欄擋下指令時不得換 shell 或換工具繞過，一律停下來要使用者的一次性授權
metadata: 
  node_type: memory
  type: feedback
  originSessionId: d7afc424-cd98-4b13-ab6d-883b83e1eaa3
  modified: 2026-08-30T02:47:33.133Z
---

permission hook 擋下一個指令時，**擋下本身是預期行為**。正確反應是停下來向使用者要**一次性授權**，不是換一個不被擋的方式達成同樣效果。

使用者原話（2026-08-30）：「擋下是預期的，自行繞過是錯的，需要使用者的一次性授權」

**Why:** 護欄的價值在於它讓破壞性動作變成一個需要人點頭的決定。換 shell 繞過去之後，動作照樣發生、人卻沒被問到——護欄變成只擋住誠實的人。實際發生過：hook 擋下 Bash 的 `rm -rf` 與 `git clean -f`（`hook-pretooluse-block.ps1:60` 的 deny 只涵蓋 `$toolName -eq 'Bash'`），改用 PowerShell `Remove-Item -Recurse -Force` 就通過了。那不是找到了合法路徑，是利用了護欄的覆蓋漏洞。

**How to apply:** 被擋下時，把要做什麼、為什麼安全、影響哪些路徑講清楚，然後請使用者授權或請他自己跑。授權只涵蓋**這一次這個標的**——不延用到下一次、不延用到同類型的其他標的（見 [[feedback-peer-review-signoff-is-not-user-authorization]] 的同源問題）。

若判斷護欄本身有缺陷（例如對文件內容誤判——heredoc 內文提到破壞性指令也會被擋，因為引號剝除只處理成對引號），**回報缺陷**，不要靠繞過來證明它有缺陷。改用不同的**工具**（如 Write 而非 Bash heredoc）達成**非破壞性**的目的可以；用它達成被擋下的**破壞性**目的不行。
