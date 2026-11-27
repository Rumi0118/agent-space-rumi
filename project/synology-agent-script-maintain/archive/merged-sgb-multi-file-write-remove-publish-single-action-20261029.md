# 固定動作：寫入既有檔再發布要手動串 aside 備份→read→還原→write→publish→fetch/reset，應包成單一 action

## 現象

2026-10-29 `/project-run`（selftest baseline reds）與 `/close-check-rumi` 在 agent-workspace、agent-space-rumi 發布已存在的檔案時，每次都重複同一串不需 LLM 判斷的動作：

1. 把本機改好的檔複製到 `C:\tmp\fl\aside.tmp`；
2. `synology-git-backend.ps1 -Action read`（為了刷新 `.basehash` 基準）會覆蓋本機檔；
3. 把備份還原回本機檔；
4. `-Action write`；
5. `-Action publish -Message ... -Paths a,b,c`（刪除檔另需先 `remove`，且 `-Paths` 要含被刪檔）；
6. `git fetch`、`git reset --hard @{u}` 讓本機 clone 對齊，並清掉遺留 `.basehash`。

每個檔案重跑一遍，且曾因 bash 對 `\` 的處理出錯（路徑被吃掉）而多跑一輪。

```reverify
manual: 判斷 synology-agent-script 是否已有一個 action 涵蓋「多檔 write＋remove＋publish＋對齊本機」，需讀 SKILL.md／script 說明，沒有單一唯讀指令可判斷。
```

## 為什麼 agent 不能直接處理

這是 Intent 2 的固定動作（不需 LLM 介入），應由 `synology-agent-script`／`synology-git-backend` 的腳本提供，不在 close-check-rumi 這輪的範圍內；改 `~/.claude/scripts` 下的腳本也需要走該專案的 Contract、測試與發布流程。

## 建議下一步

在 `synology-agent-script` 新增（或確認已有）一個 action：輸入「本機根目錄、檔案清單（含要刪的）、commit message」，自動完成上述 1～6 步並在結尾輸出結果；Windows 路徑一律由腳本組，不讓呼叫端用 bash 字串拼接。順帶把 `*.basehash` 寫入後自動清除，與 [[todo-upload-ahead-nas-toctou-and-uncommitted-wip-20261007]] 一起看。

## 合併（2026-11-27，/auto-project-run review-3）

- merged：併入 [todo-sgb-publish-sync-sequence-helper-20261029](../items/todo-sgb-publish-sync-sequence-helper-20261029.md)；理由：同一個發布序列 helper 一次涵蓋多檔 write／remove／publish 與收尾上傳。
