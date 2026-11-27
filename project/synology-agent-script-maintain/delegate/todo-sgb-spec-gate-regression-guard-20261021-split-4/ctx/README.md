---
kind: project
---

# 目標

- `synology-git-backend` 的發布行為以專案根目錄 `Synology-git-backend-SPEC.md`（Synology Git Publish Contract）為準；修改 backend 時須符合該規格（2026-10-20 新增）
- 維護 `synology-agent-script`（本地端 agent CLI；前身依序為 `synology-git-tools`（2026-09-04 改名前）→
  `synology-agent-workspace`（2026-09-04～2026-09-21）→ 現名 `synology-agent-script`（2026-09-21 起））
  及其相關生態系
- 追蹤並協調 `synology-agent-script` 與 `synology-git-backend`（線上端 CLI，遠端讀寫/發布的實際執行者）
  之間的分工邊界、本機安裝／Junction／設定檔遷移
- 追蹤與退役中舊資產（`synology-git-tools`／`script-steward`／`skills-manager`／`todo-sync` 等）的
  交接與併入紀錄
- 進度與待辦透過 `STATE.md` 追蹤（index + `items/*.md` 瘦身結構，依 `[[asset-set]]` 的
  index + items 整理法），逐項完成後於索引表由待辦移至已完成並補上摘要
- 讓「allow 彈跳視窗減少」實際發生在每一台機器上，不用單機規則數字（各機器 settings.json 各自累積、互不同步）當作進度指標——2026-09-08 使用者訂正：過去回報的單機規則數字沒有意義
- 方向一：允許項目整合——找出可合併的 allow rule（wildcard 合併、stale rule 清理），且整併結果要能確實推送到所有機器套用，不是改完一台就算數；需要一個跨機同步機制取代目前逐機手動編輯 settings.json 的做法
- 方向二：免 allow 替代路徑——延續 permission-lifecycle SKILL 既有 PreToolUse hook 硬攔截機制（目前只涵蓋破壞性操作，攔截後要求 Claude 改走替代做法），確認其實際攔截效果並評估是否該擴大涵蓋範圍到更多「原本會跳 allow」的操作
- `synology-git-backend` v2.35.0 新增唯讀 `stash-list`／`stash-show` 與受保護的 `stash-drop`（逐檔比對 stash 是否已在工作樹或上游，全部 `all_present` 才丟）；v2.34.0 新增 `sync-local-clone`（發布後安全對齊本機 clone，失敗寫「git 排隊」表）與 `record-note`（補寫一列 NOTE）；見 `archive/done-sgb-sync-local-clone-and-record-note-20261119/`
- 同一信號類別重複觸發時更新既有記錄而非新增條目
- 不取代 permission-lifecycle-clean.ps1 的實際稽核操作；本專案負責確認上述兩個方向是否真的執行、是否真的跨機生效
- 稽核對象是 `permission-lifecycle` SKILL（allow 彈跳視窗），不是 `synology-agent-script` 本身；併入本專案的理由是目標讓「需要 allow 彈跳視窗」的操作步驟集中到 `synology-agent-script`，使 allow rule 只要允許 `synology-agent-script` 就能涵蓋大部分範圍（2026-09-25 使用者裁示），故在此一併追蹤，而非兩案分開各自維護
