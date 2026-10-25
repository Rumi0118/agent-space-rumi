# agent-workspace 本機 clone 殘留舊 worktree 與他人本機獨有檔案已對齊，留存備份

## 現象

- 2026-10-16 `/close-check-rumi` 步驟 2：NAS 端四個 repo 皆乾淨且 HEAD 與上游一致。agent-workspace 本機 clone 的 HEAD `e065a39` 落後 2 個 commit，且 worktree 有 86 項異動（61 個檔案與 `origin/master` 不同、多為舊內容或缺檔，含 synocam 的 `env-baseline-20261016`、inbox 三份 permission 紀錄、`USER-PROMPT.md` 等）。本機 clone 是唯讀鏡像，故先備份再對齊：備份分支 `backup/pre-sync-20261016-1400`（只含已提交內容，等同舊 HEAD）、worktree 差異 patch 存於 `C:\ClaudeCode\tmp\.trash\20261016\agent-workspace-local-worktree-before-sync.patch`，之後 `reset --hard origin/master` 到 `f432c15`，乾淨。
- 對齊時另有 4 個本機 untracked 檔案移到 `C:\ClaudeCode\tmp\.trash\20261016\aw-untracked\`：兩個檔名結尾含字面 `$f` 的 item 副本（我先前指令誤植產生）、`todo-contract-scope-creep-beyond-user-prompt.md`（NAS 已改名為 contract-/execute- 資料夾）、以及 `synocam/synocam-web-ui-autotest/runtime/items/run26-2026-1015-full-run-basic_20261015-1757-results.md`——這份在 NAS 上不存在，可能是另一台機器或另一個 session 寫在本機而沒發布的內容，歸屬不明。
- 重驗方式：`git -C ~/.claude/agent-workspace branch --list "backup/pre-sync-20261016-1400"` 仍存在，且 `ssh -p 23231 root@rumi725p.synology.me "ls /home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/runtime/items | grep run26-2026-1015"` 仍無輸出，代表 run26 結果檔尚未在 NAS 上。

## 為什麼 agent 不能直接處理

- run26 結果檔是否為有價值的測試結果、是否該發布到 NAS，需要知道 synocam autotest 那邊的 session／機器歸屬，我無法判斷；本機 clone 不能直接 push，發布只能在 NAS 端做。
- 備份分支與 patch 的取捨（保留或刪除）屬使用者決定；清理規則是「有疑慮不刪」，所以先留著。

## 建議下一步

1. 若 run26 結果檔有用，從 `C:\ClaudeCode\tmp\.trash\20261016\aw-untracked\` 取回，經 `synology-git-backend` 發布到 NAS 同路徑；否則連同 patch 一併刪除。
2. 確認 patch 沒有 NAS 沒有的內容後，刪除 `backup/pre-sync-20261016-1400`。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
check: nas ls /home/jenkins/agent-workspace/synocam/synocam-web-ui-autotest/runtime/items
still-true-if: not-contains run26-2026-1015
manual: unclear condition
```

## 2026-10-25 /auto-project-run 判定：merged（併入別的 item）

併入 [close-check-rumi-item-20261025-090000-d3f1-local-aw-clone-ahead13-behind729-spec-dirty-unalignable.md](../items/close-check-rumi-item-20261025-090000-d3f1-local-aw-clone-ahead13-behind729-spec-dirty-unalignable.md)。本機 aw clone backup 分支 pre-sync-20261016-1400 去留；`.trash/20261016` 在 `C:\ClaudeCode\tmp\.trash` 已不存在。
