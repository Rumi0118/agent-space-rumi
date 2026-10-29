---
name: feedback-recheck-delegation-before-manual-ops
description: 寫完「查 wrapper 再動手」的 feedback memory後，下一個動作又立刻手動組多檔 shell 指令；記憶要當下套用，不是寫完就忘
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 61bad9d8-ad59-4ecc-96b0-6e05415f11d9
  modified: 2026-08-25T09:30:43.178Z
---

同一個 session、同一輪 /close 收尾內，前一步才因為手動組 `synology-git-backend.ps1` identity 參數
被使用者糾正、寫成 [[feedback-use-script-steward-for-git-not-raw-backend]]，不到三分鐘後，清理本機
temp 檔案時又直接手動組一長串 `rm -f <path1> <path2> ... <pathN>` chain，完全沒有先暫停檢查「這個操作
有沒有更安全/已委派的做法」，也沒意識到多檔 `-f` chain 本質上就是上一步同一類「手動組指令」的錯誤。

**Why**：使用者原話「你剛剛才記 memory 馬上又忘了 不到三分鐘」——這不是 script-steward 沒有覆蓋
本機清理（它確實沒有），而是「查過再動手」這個原則沒有被當成**每個動作前都要重新套用的檢查點**，
只當成「這次事件的教訓」記錄完就結案。教訓寫進 memory 不等於下一步會自動套用；必須在下一次要下
手動指令前，主動回想「這一步是不是又要犯同一種錯」。

**How to apply**：
- 任何要發多檔/多步驟 shell 操作前，先問自己：這個操作屬不屬於「已知會被 permission-lifecycle 擋」
  的類別（`rm -rf`、`-f` 批次刪除、`git clean` 等強制性 flag）？屬於的話，直接跳過嘗試，改用
  「列出指令 + 請使用者手動執行」，不要先撞牆再道歉。
- 剛寫完一條 feedback memory 的當下幾步，主動自我檢查「我現在做的動作，是不是又踩了同一類問題」，
  不要等使用者第二次指出來。
- 本機清理若找不到委派得到的 verb/tool，就是「先問使用者要不要手動跑」而非「先試手動指令」。

[[feedback-use-script-steward-for-git-not-raw-backend]] [[feedback-delete-no-archive]]
