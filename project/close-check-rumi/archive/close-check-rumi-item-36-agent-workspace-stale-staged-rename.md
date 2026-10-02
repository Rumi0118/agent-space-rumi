# item 36：`agent-workspace` 本機 scratch clone 有過期 staged rename 擋住快轉，已停下回報

## 現象

`close-check-rumi` 步驟 2 對 `agent-workspace` 檢查本機 clone（`C:\ClaudeCode\tmp\aw-clone`，非正式
clone 路徑，本次 session 用作 scratch clone）時，發現該 clone 落後 NAS/上游 4 個 commit（可快轉），
但工作區有 2 筆已 staged 但從未 commit 的 rename，日期落在 2026-09-29（超過一天以上未處理）：

```
R  asset-maintain/asset-maintenance/items/todo-low-wiki-save-skill-creation.md
     -> asset-maintain/asset-maintenance/archive/todo-low-wiki-save-skill-creation.md
R  asset-maintain/asset-maintenance/items/todo-wiki-save-reorg.md
     -> asset-maintain/asset-maintenance/archive/todo-wiki-save-reorg.md
```

HEAD 為 `5ee68b5`（wiki-save-completion: commit Contract block）。這兩筆 rename 看起來是先前某個
session 執行 `wiki-save` 相關項目收尾（`todo-*` 移入 `archive/`）時 stage 了，但該 session 尚未
commit 就結束，留下半完成狀態。

## 為什麼 agent 不能直接處理

`/close-check-rumi` 步驟 2 對「本地有未提交/未追蹤內容導致無法快轉」的處理原則明文規定：「不強制清除，
列出本地異動檔案清單與落後的 commit 數/摘要，停下回報供使用者決定。」這兩筆 staged rename 究竟是
（a）應該直接 commit 讓它完成、（b）已經是重複/過時操作應該 reset 捨棄、還是（c）需要先核對
`asset-maintenance` 專案 `STATE.md`/`items/` 目前實際狀態才能判斷是否仍有效，屬於需要人工確認的語意
判斷，不可由 agent 自行決定 commit 或 discard。

## 建議下一步

- 人工核對 `asset-maintenance` 專案（位於 `agent-workspace` 內）目前 `STATE.md` 待辦索引，確認
  `todo-low-wiki-save-skill-creation.md`／`todo-wiki-save-reorg.md` 這兩項是否仍標記為待辦——若已經
  在 NAS/上游的最新版本中完成並移檔，這兩筆 staged rename 可直接 `git reset` 捨棄後再 `fetch`+
  `merge --ff-only`；若尚未完成，應該直接 commit 這兩筆 rename（代表完成動作）再繼續同步。
- 若確認需要保留，可依 Session 收尾要求規則 2（封存後才刪）換一個正式的 clone 路徑重做，而非繼續使用
  `C:\ClaudeCode\tmp\aw-clone` 這個 scratch 位置。

## 已解決（2026-10-03，重新執行 `/close-check-rumi` 核對）

核對這 2 筆 staged rename 的實際內容與 `origin/master` 現行版本：直接 `diff` 時每一行都顯示差異，
但用 `file` 檢查後發現純屬換行符號不同（本機 staged 版本是 LF，`origin/master` 版本是 CRLF）；
將 `origin/master` 版本以 `tr -d '\r'` 去除 CRLF 後與本機 staged 版本重新比對，兩個檔案內容逐位元組
完全相同——確認這 2 筆 rename 是過時的重複操作（`todo-low-wiki-save-skill-creation.md`／
`todo-wiki-save-reorg.md` 的「移入 archive/」動作已經在 `origin/master` 上以另一個 commit 完成），
沒有任何本機獨有、尚未落地的內容。

處理方式：`git reset --mixed HEAD` 取消 staged 狀態、`git checkout -- .` 還原工作區，移除因此殘留的
2 個 untracked 目的檔，再 `git merge --ff-only origin/master` 快轉——`aw-clone` 現已與
`origin/master` 完全一致（乾淨、0 ahead/0 behind，`HEAD` 為 `dc0b933`）。本項結案，移至 `archive/`。
