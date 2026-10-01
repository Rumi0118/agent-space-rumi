# item 37：`agent-space-rumi` 本機 clone 另有未提交的 in-progress 改動（`nas-rev-sync` action），與 item 35 分屬不同層面問題

## 現象

`close-check-rumi` 步驟 4 對 `agent-space-rumi` 執行 `/space-verify` 時，`sync-status.ps1`（已帶
`-IgnorePatterns` 排除 `*.basehash`/`publish-ignorenoise-audit.log`/`auto-sync-cache.json` 三類已知噪音）
回報 `DIRTY`，而非 item 35 原先記錄的 `DIVERGED`。核對 `git status --porcelain=v1`：

```
 M skill/synology-git-backend/synology-git-backend.ps1
?? skill/synology-git-backend/nas-rev-sync-parser.ps1
?? skill/synology-git-backend/tests/nas-rev-sync.tests.ps1
```

`git diff` 核對內容：這是對 `synology-git-backend.ps1` 新增一個 `nas-rev-sync`（read-only，單次 SSH
round-trip 取得 NAS 端 dirty/HEAD/ahead-behind 狀態）action 的完整 in-progress 實作——新增
`ValidateSet` 項目、`describe` capabilities 列表、switch case 本體，並把輸出解析邏輯拆到獨立的
`nas-rev-sync-parser.ps1`（供 `tests/nas-rev-sync.tests.ps1` 不需要真的 SSH 往返即可單元測試）。這明顯是
一個完整但尚未收尾（commit）的功能實作，不是殘留噪音或半成品垃圾。

HEAD 仍為 `f931f4b`（與 item 35 記錄的 DIVERGED 衝突同一個 commit 點），working tree 的這三個檔案改動是
在那之後疊加上去、從未 commit 的狀態。執行 `/space-install`（`bootstrap-install.ps1`）確認其按規則在
`sync-status=DIRTY` 時正確拒絕，不動任何部署目標（`RESULT: REFUSED (sync-status=DIRTY) -- clone/remote
not in a trustworthy state, not touching any deploy target`）。

## 為什麼 agent 不能直接處理

`/close-check-rumi` 步驟 2 對「本地有未提交/未追蹤內容導致無法快轉」的處理原則明文規定：「不強制清除，
列出本地異動檔案清單與落後的 commit 數/摘要，停下回報供使用者決定。」這份改動內容完整、看起來是有意義的
功能實作（新 action + 獨立 parser + 測試骨架），究竟是（a）應該先完成並 commit、（b）是另一個並發 session
目前正在進行中、不應打擾、還是（c）需要先核對是否與 [[close-check-rumi-item-35-agent-space-rumi-local-clone-conflict]]
中「新增待辦——native-ssh post-publish 複查手法腳本化」這筆待辦相關（`nas-rev-sync` 的用途疑似正是為了
取代/輔助目前靠 `synology-git-backend.ps1` wrapper 之外另行手動 SSH 複查的痛點），屬於需要人工確認意圖與
時機的語意判斷，不可由 agent 自行決定 commit、stash 或丟棄。

## 建議下一步

- 人工確認這批改動是否為使用者自己或另一個進行中 session 的 in-progress 工作；若是，不應介入，待該工作
  自然完成並 commit。
- 若確認目前沒有任何 session 正在處理這件事（例如查無近期活動），且內容完整可用，可考慮直接在本機 clone
  commit 這三個檔案改動，並視 [[close-check-rumi-item-35-agent-space-rumi-local-clone-conflict]] 的裁示
  結果決定後續同步順序（先處理 item 35 的衝突對齊，或先 commit 這筆再一起處理，需人工排序）。
- 若判斷這是重複或已被取代的實作（例如功能已用其他方式完成），才可安全 `git checkout --`/`rm` 丟棄，但不
  應由 agent 單方面下此判斷。
