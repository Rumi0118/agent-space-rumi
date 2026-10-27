# sgb sync-upload-ahead TempWorktree 後 verify-published 誤判 hop 不一致，且 basehash 過舊需覆寫旗標

## 現象
auto-project-run 交付（agent-space-rumi commit 8133896）用 `synology-git-backend` 的 `sync-upload-ahead` 搭配 TempWorktree 發布時：
1. 第一次因本機 `install/manifest/install-items.json` 的 `.basehash` 為舊值（7060b3cc…）被 baseline guard 拒絕；遠端內容實際與本機 HEAD 相同（以 `read` 到暫存檔 diff 確認），故改帶 backend 的覆寫旗標通過。
2. 推送成功後 `verify-published` 失敗：NAS 主工作樹 HEAD（40ecb26）與 origin HEAD（8133896）不同，訊息稱第二 hop 未到；實際 origin 已含該 commit，之後本機 `git fetch` 與 `ff-only` 皆取得，屬 TempWorktree 的已知 caveat（NAS 本地 branch 落後 origin）被當成發布失敗。
另：`publish` 沒有 `-LocalFile`，要先 `write` 再 `publish`，我誤用一次而 commit 失敗（無副作用）。

## 為什麼 agent 不能直接處理
修正 backend 的 verify-published 判定（TempWorktree 後應改比對 origin ref，或先 pull NAS 主樹）與 baseline 過舊時的提示，屬 synology-git-backend 資產的行為變更，須走 asset-set／execute-division，並由使用者排優先序。

## 建議下一步
在 synology-agent-script-maintain 專案評估：TempWorktree 成功後讓 verify-published 以 origin ref 為準或提示「NAS 主樹落後屬預期」；baseline 不符時印出「遠端與本機 HEAD 是否相同」的一行自檢結果。相關：[[synology-agent-script-maintain]] 既有 item「sync-upload-ahead baseline guard hint」。

```reverify
manual: backend 行為需人工判斷是否已改，無可機械重驗的單一指令
```

## 2026-10-25 /auto-project-run 範疇檢查：移出

- 原專案：`agent-space-rumi/project/close-check-rumi`
- 判定不在範圍的依據：`~/.claude/commands/close-check-rumi.md`（本專案核心文件）：本專案負責收尾流程、三層同步、本機 clone 與暫存環境；本項要修改的是別的專案所維護的資產；對照 `project/synology-agent-script-maintain/STATE.md`「範疇」：該專案維護 synology-agent-script 與 synology-git-backend 的邊界、本機安裝與設定；本項要改的是 synology-git-backend／其 action 或該專案自己的 STATE
- 移往：`agent-space-rumi/project/synology-agent-script-maintain/items/`（檔名不變）

## 2026-10-27 結案（/auto-project-run 第 13 輪）

替代證據：synology-git-backend v2.20–v2.22 以上游 tip 為 baseline 並加上傳守門，過舊 basehash 不再需要覆寫旗標；verify-published 暫態失敗另由 `items/todo-sgb-verify-published-shquote-closure-20261021.md` 追蹤。
