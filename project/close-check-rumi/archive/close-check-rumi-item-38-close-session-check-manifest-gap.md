# close-check-rumi item 38：`close-session-check` 本機 symlink 懸空，且未列入 agent-framework 的 install-items.json manifest

## 現象

本機 `~/.claude/skills/close-session-check` 是一個 symlink，指向
`/c/Users/User/.claude/claude-skills/03-skills/execution/close-session-check`——這是
2026-09-29 三 repo 拆分前的舊 monorepo 路徑，該目錄本身已不存在（拆分時被移除），symlink 處於
懸空狀態。

實際正本內容目前確實存在，位於 `agent-framework/skills/close-session-check/SKILL.md`
（本輪已直接讀取確認，`version: v1.0.9`）。但翻查 `agent-framework/skills/framework-lifecycle/
manifest/install-items.json` 全文，裡面**沒有 `close-session-check` 這個項目**——只有同樣原本在
`03-skills/execution/` 底下、後來遷到 `agent-framework` 的另一個 skill `qa-execution-mode` 有列
在 manifest 中。

本輪執行 `/framework-verify` → `/framework-install` 時，`qa-execution-mode` 的懸空 symlink 已
透過 manifest 自動被 `deploy-item.ps1 -Op create` 修好（junction 重建），但 `close-session-check`
完全不在 manifest 掃描範圍內，所以不會被 `/framework-verify`／`/framework-install` 自動偵測或修復
——目前已確認其懸空狀態會持續存在，不會因重跑 framework-verify/install 而自行解決。

## 為什麼 agent 不能直接處理

把 `close-session-check` 加入 `install-items.json` manifest，屬於編輯 agent-framework 這個
governed repo 的部署清單設定——這不只是機械式修 symlink，而是一個治理範疇的決定：
需要人工確認「`close-session-check` 的部署路徑／deploy_target 慣例（command 搭配 skill 兩個
item，比照 `qa-execution-mode-command`/`qa-execution-mode` 的既有寫法）是否就是正確收編方式」，
以及是否有其他原因（例如刻意不收編進自動部署清單）導致它當初被遺漏，agent 不應該自行假設並
逕自改動 manifest 內容。

## 建議下一步

- 人工確認後，若決定收編：在 `install-items.json` 新增對應 `close-session-check`（type: skill,
  source_subpath/deploy_target: `skills/close-session-check`）與其 command 對應項目（若有
  `commands/close-session-check.md` 需要同步部署），仿照既有 `qa-execution-mode`／
  `qa-execution-mode-command` 兩個 manifest 項目的寫法，透過 `synology-git-backend` 正規寫入
  agent-framework repo 並 publish，再跑一次 `/framework-install` 讓 junction 自動修復。
- 與 [[close-check-rumi-item-39-dangling-symlinks-orphan-skills]] 同屬本輪「三 repo 拆分後本機
  symlink 未隨遷移同步更新」這個根因下的不同子案例，建議一併處理、一併檢討是否要補一個機械式
  pre-check（例如 session 啟動時掃描 `~/.claude/skills/*` 是否有懸空 symlink）。

## 補充（2026-10-03，重新執行 `/close-check-rumi` 核對）

重新核對本機 `~/.claude/skills/close-session-check`：該路徑現已完全不存在（不是懸空 symlink，而是
連 symlink 本身都消失了），具體消失原因與經過不明（非本 session 動作）。症狀層面可視為自行消失，
但核對 `agent-framework/skills/framework-lifecycle/manifest/install-items.json` 全文，確認仍然
**沒有** `close-session-check` 這個項目（`grep -c close-session-check` 結果為 0）——本項真正的
根因（manifest 收編與否的治理決策）維持不變、尚未處理。本項維持在 `items/`，待人工裁示是否收編進
manifest；若裁示收編，symlink 消失這件事不影響處理方式（`/framework-install` 執行 `-Op create`
時會依 manifest 重建 junction，不需要先有懸空 symlink 才能觸發）。

## 結案（2026-10-04）

使用者裁示：「修復，並加到 `/home/jenkins/agent-framework/commands/framework-install.md` 和
`/home/jenkins/agent-framework/commands/framework-verify.md`」。透過 `/execute-division` →
`/execute-item`（6-item TDD 計畫，全數 GREEN，execution context
`exec-20261004-fix-close-session-check-manifest-gap` 已於 `_audit.log` 記錄 COMPLETE 並刪除）
完成：

- `install-items.json` 新增 `close-session-check`（type: skill）與
  `close-session-check-command`（type: command）兩個項目，比照 `qa-execution-mode`／
  `qa-execution-mode-command` 既有寫法，manifest 項目數由 19 增為 21。
- `commands/framework-install.md`、`commands/framework-verify.md` 各補一段 blockquote 補充說明
  （比照既有「背景同步 hook」註記風格），記錄本次 manifest 漏登記的根因、修復日期與本項編號，
  並提醒日後任何新遷入的 skill/command 都需要補 manifest 項目，否則 `/framework-verify`／
  `/framework-install` 永遠偵測不到其 junction 懸空。
- `/framework-install` 實際重建 `close-session-check` junction，並順帶修復本 session 開頭
  `/framework-verify` 回報的 3 項既有部署落差（`project-run-command`／`framework-verify`／
  `framework-install` MISMATCH）；重驗 5 個相關 manifest 項目全數 `OK`。
- Publish 過程中發現 NAS HEAD（`e5b9483`，其他 session 無關的併發 commit）已領先本機最後已知的
  同步點，依 close-check-rumi 自己的 DIVERGED 處理原則：確認無檔案層級衝突後，在 NAS 現有 HEAD
  之上原生 commit（`5ab5b2b`，訊息同本機版本 + `Co-Authored-By` trailer）並推送上游成功
  （`git.synology.inc` `e5b9483..5ab5b2b`）；本機 `fetch` 後將本機獨有 commit（`77b13a4`）備份到
  `backup/pre-sync-20261004-184500` 分支，再 `checkout -B master origin/master` 對齊到 NAS 現況。
  已核對備份分支與新 master 間 3 個改動檔案內容完全相同（diff 為空），本機工作區乾淨。
- 本 session 下一輪啟動時 SessionStart hook 獨立證實：`[framework-verify] sync=OK, 21/21 deploy
  items OK`，與上述修復結果一致。

本項正式結案，歸檔至 `archive/`。
