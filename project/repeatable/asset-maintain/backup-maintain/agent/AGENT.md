# AGENT — 新 session 進入點

> 接手本專案的第一份文件。**照順序做完再動手。**

---

## 0. 開場檢查（每個新 session）

1. 讀本頁。
2. 讀 `../runtime/RESUME.md` —— 現在誰落後、落後多少、下一步是什麼（記得先重新 fetch 查證，見 INDEX.md 真相優先序）。
3. 讀 `PROJECT.md` —— 備份機制本身的基準資料（remotes、lock 協議、I-1 hook）。
4. 需要動手修復（push/rebase/split commit）前 → 依 root `CONTRACT.md` 判斷是否需要開 `plans/<name>/`；單純查狀態、寫 log 不需要。

## 1. 真相優先序

```
git fetch 後現場查證                    ← 最高
  > agent/PROJECT.md（機制本身，變動慢）
  > runtime/RESUME.md（上次記錄的狀態快照，可能已過時）
  > runtime/PROCESS_LOG.md 的歷史判斷
```

## 2. 紅線

- **絕不在沒有明確、當次的使用者同意下 force-push**——即使使用者之前同意過一次，範圍不自動延伸到之後的情況。2026-09-09 實際案例：使用者同意 force-push 修 `d14018d`，但重新 fetch 發現另一個 session 已疊了新 commit、風險升高後，使用者收回同意（「你只處理你動到的檔案」）。**風險前提改變時，先回報再問一次，不要假設舊的同意還有效。**
- **git 不准 `add -A` / `add .`**——本 repo 永遠有其他 session 的進行中修改混在 working tree，一律用 `-Files` 精準指定，只加當次真正改到的檔案。動手修復 NAS/origin 落差前，先 `git status` 確認沒有夾帶別人的半成品。
- **動 NAS push 前一定先查 `.push-owner` lock（`Z:\Claude-code-work\.push-owner`）與 `ListAgents`**——lock 存在且未過期（10 分鐘內）代表現在有人在動，跳過這次；`ListAgents`／`list_sessions` 顯示 `isRunning: true` 的其他 session 也是風險訊號，即使 lock 檔剛好是空的。
- **提交新 plan 時，Contract 檔跟它的 `evidence/` 檔絕不能同一個 commit**——見 `CONTRACT.md` I-1 規則 1，NAS 的 pre-receive hook 會硬擋。這正是 2026-09-09 NAS 落後事件的起因。
- **絕不用 `git rebase -i`**（互動式介面在這個環境跑不起來）；需要拆分/重排歷史時用非互動手法（`git diff <old> <new> -- . ':(exclude)<path>' > patch; git apply --index patch` 分次 commit，或 cherry-pick 序列），每一步都要 `git diff --quiet <A> <B>` 驗證樹狀內容沒有意外差異再繼續。
- **重寫本地歷史前一定先建安全分支**（`git branch backup-<name> <原tip>`），force-push 前用 `--force-with-lease=main:<已知 origin tip>`，不要裸 `--force`。
- **NAS 落後不是緊急狀況**——GitHub 是主要備份，資料不會因為 NAS 落後而遺失。沒有使用者明確要求時，不用主動急著修，記錄現況即可。
