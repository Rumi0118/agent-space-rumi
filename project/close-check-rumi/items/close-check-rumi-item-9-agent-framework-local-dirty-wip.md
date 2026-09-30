# item 9：本機 `agent-framework` clone（`C:\Users\User\.claude\agent-framework`）有 7 個檔案未提交，屬進行中功能開發

## 現象

2026-09-30（同日第五次執行 `/close-check-rumi`）步驟 3 執行 `/framework-verify` 時，本機
`C:\Users\User\.claude\agent-framework`（**這台機器**的 local clone，路徑為 `C:\Users\User\...`，
與 item 5 記載的**另一台機器**、路徑 `C:\Users\Synology\...` 的 clone 落差是兩回事，互不重疊）
`sync-status.ps1` 回報 `DIRTY`：HEAD 與 origin/master 一致（皆為 `73047f4`，訊息
「framework-lifecycle: dedupe sync-status logic, add LOCAL_AHEAD/DIVERGED states」），但工作樹有
7 個已追蹤檔案的未提交修改，未落後/領先 origin，純粹是本機未提交的異動：

- `commands/framework-install.md`
- `commands/framework-verify.md`
- `skills/framework-lifecycle/README.md`
- `skills/asset-set/README.md`
- `skills/project-run/README.md`
- `skills/project-run/SKILL.md`（`version: v2.0.0` -> `v2.1.0`）
- `skills/project-run/tests/self/self-test-asset-set-compliance.ps1`（版本字串同步改為 v2.1.0）

逐檔 diff 後可辨識出兩組各自連貫、看得出完整意圖的功能改動，皆非殘缺/損毀內容：

1. **`framework-lifecycle` 的 `LOCAL_AHEAD`/`DIVERGED` 狀態擴充**（`commands/framework-install.md`
   / `commands/framework-verify.md` / `skills/framework-lifecycle/README.md`）：`framework-verify`
   狀態列舉從 `NOT_INSTALLED`/`UNREACHABLE`/`DIRTY`/`OUT_OF_DATE`/`OK` 擴充為新增
   `LOCAL_AHEAD`/`DIVERGED` 兩種狀態；`framework-install` 對應補上 `DIVERGED` 拒絕邏輯、`LOCAL_AHEAD`
   視為 OK（push 不在 Install 職責內）；README 新增一則說明 `-IgnorePatterns` 讓
   `agent-space-rumi` 這類呼叫端得以退休自己維護的 `sync-status.ps1` 副本、改用共用腳本
   ——這與本 session 稍早在 `/space-install` 階段刪除
   `agent-space-rumi/install/script/sync-status.ps1` 的決定完全吻合，可交叉印證這組改動的
   意圖與本 session 稍早的實作是同一件事的一體兩面。
2. **`project-run` 新增「重量路徑執行過程中持久化進度」規則**（`skills/asset-set/README.md`（未展開
   逐行比對，但屬同一批次）/ `skills/project-run/README.md` / `skills/project-run/SKILL.md`
   / `tests/self/self-test-asset-set-compliance.ps1`）：`SKILL.md` 新增「## 10. Context persistence
   during heavy-path execution」整節，規定 heavy-path 執行到里程碑邊界時要把進度寫進
   `items/todo-<slug>.md` 的 State Tracker/Session Log，對話中只留摘要＋路徑引用，藉此降低對話
   壓縮造成的進度遺失風險；版本號從 `v2.0.0` 同步升到 `v2.1.0`，自測腳本的版本字串斷言也同步更新
   （兩者對得上，不是半套）。

## 為什麼 agent 不能直接處理

- `agent-framework` 是共用治理資產庫，對其內容的 commit/push 屬於治理層決策，依既有安全準則
  （未經使用者明確授權不得對這類 repo 執行 `git commit`/`git push`），agent 不能自行決定「這組
  WIP 已經完整、可以收尾」並代為提交——即使內容看起來連貫且無殘缺，「是否要在此刻定案發布」仍
  需要使用者本人判斷（例如：是否還有其他未寫進這 7 個檔案、但同一功能還需要的後續修改；是否要
  一併处理 `agent-space-rumi` 那邊仍在用舊版重複邏輯的殘留說明等）。
- 這台機器對 `agent-framework` clone 內容的直接 Edit/Write 本身也被 hook 擋下（強制走 git 流程），
  agent 無法繞過去用非 git 方式「悄悄」定案這批修改，只能回報現況、留給使用者決定要 commit 還是
  暫緩。

## 建議下一步

使用者可自行到 `C:\Users\User\.claude\agent-framework` 執行 `git diff` 確認這 7 個檔案的完整
內容後，二選一：

1. 確認這兩組 WIP（`LOCAL_AHEAD`/`DIVERGED` 狀態擴充、`project-run` 進度持久化規則）已完整可用，
   直接 `git add -- <上列 7 個檔案> && git commit && git push`（或指示 agent 代為執行，屆時 agent
   會照辦，但仍需這次明確指示，不可視為本記錄已預先授權）。
2. 若還有其他未完成的部分，先在本機繼續完成，稍後再一併 commit——本記錄僅為追蹤，不預設立場。

與 [[close-check-rumi-item-5-local-clone-drift-needs-review]] 為姊妹發現（同樣是「本機 clone 有
未提交異動需人工判斷」的模式），但物件是不同機器、不同 repo 的不同異動內容，不可合併視為同一項。
