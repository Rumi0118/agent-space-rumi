# 確認 `todo-framework-lifecycle-sync-status-hardcoded-remoteurl` 是否已被 commit a6b80f3 解決並正式關閉

## 現象

`agent-workspace/asset-maintain/agent-workspace-maintain` 專案裡有一個既有項目
`todo-framework-lifecycle-sync-status-hardcoded-remoteurl.md`，內容疑似與這次（2026-09-30）從
`agent-space-rumi/project/agent-workspace-maintain` 併入的「現象2：`sync-status.ps1` 預設值過期」
是同一個缺陷，且該缺陷已由 commit `a6b80f3` 解決。但該項目目前仍是開啟狀態，未正式關閉。

## 為什麼 Claude 不能直接關閉

1. 這是**判斷題**，不是機械檢查——需要確認 commit `a6b80f3` 的實際內容是否完整覆蓋該項目描述的
   缺陷範圍（可能只解決部分、或該項目還記錄了其他未解決的子問題），不能只憑標題相似就假設等價。
2. 這個專案（`agent-workspace-maintain`）本身依其 STATE.md 規定，任何落地都要走
   `asset-set` → `/execute-division` → `/execute-item`（Task A 併入時是使用者明確裁示改走
   `asset-set` 直接規範落地的特例，不代表這個治理路徑本身被取消）。
3. 個人 memory `feedback_close_one_shot_ambiguity_ask_before_acting`（雖記錄的是
   claude-skills repo one-shot 的案例，但原則相通）：治理資產的項目標記完成/關閉有正式流程，
   不能因為「看起來像已解決」就自行關閉，要先問清楚。

## 建議下一步

使用者或下個 session 對照 commit `a6b80f3` 的 diff 與該項目的完整描述，確認範圍是否一致；一致的話
依 `agent-workspace-maintain` 自己的治理流程正式關閉（項目移到 `archive/`，STATE.md 索引更新）。

## 2026-10-01 已關閉

對照結果：`a6b80f3` 實際 diff（`skills/framework-lifecycle/SKILL.md` +
`skills/framework-lifecycle/script/sync-status.ps1`，17 insertions/3 deletions）完整對應本項目
描述的方案 (b)（`-RemoteUrl` 改為執行期動態取得 `git remote get-url origin`），非僅標題相似。使用者
明確授權「走正式關閉流程」後執行：`agent-workspace-maintain` 的
`items/todo-framework-lifecycle-sync-status-hardcoded-remoteurl.md` 改名為
`items/done-framework-lifecycle-sync-status-hardcoded-remoteurl.md`（依該專案既有慣例是改名到
`items/done-*.md`，不是搬到獨立 `archive/` 目錄，上方「建議下一步」的 `archive/` 猜測不準確），
STATE.md 索引表同步移至「已完成索引」；commit `e5425be`／`00f0c7d` 已 push。本項目（item-2）本身
狀態同步標記為已關閉，詳見 `close-check-rumi/STATE.md` 對應段落。

