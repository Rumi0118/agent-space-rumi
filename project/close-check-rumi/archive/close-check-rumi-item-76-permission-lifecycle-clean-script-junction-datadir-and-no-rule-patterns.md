# item 76：`permission-lifecycle-clean.ps1` 經 `~/.claude/skills/` junction 執行時，狀態檔寫進 agent-space-rumi clone；`analyze` 找不到腳本；另有 5 個 `[NO RULE]` 高頻 pattern 本輪未加規則

來源：`/close-check-rumi` 2026-10-07 步驟 6（`/permissions-organize`）。與 [[close-check-rumi-item-69-permission-watermark-union-count-mismatch-audit-flag-retrigger]] 相關（同一個稽核旗標，本輪 hook 回報 `delta 2663`，user-wide 規則只有 53 條）。

## 現象

1. **腳本路徑**：`/permissions-organize` 照 SKILL §C-3 呼叫 `~/.claude/skills/permission-lifecycle/script/permission-lifecycle-clean.ps1`。該路徑是 junction，指向 `~/.claude/agent-space-rumi/skill/permission-lifecycle/script/`，腳本用 `$PSScriptRoot` 的上一層當 `DATA_DIR`，所以：
   - `list-stale` 讀到空的 rule-log → 拋 `rule-log is empty`；
   - `analyze` 在 `script/` 下找不到 `analyze-execution-log.ps1`（它在上一層）→ 拋錯；
   - `update-watermark` 把 `watermark.json` 寫進 agent-space-rumi clone 的 `skill/permission-lifecycle/`（變成未追蹤檔，污染 clone；本輪已手動刪掉）；
   - `clear-audit-flag` 回「not present」，真正的 `~/.claude/hooks/permission-lifecycle/pending-audit.json` 沒被清。
   - 實際有資料與旗標的是 `~/.claude/hooks/permission-lifecycle/`，該目錄自帶一份 `permission-lifecycle-clean.ps1`（頂層，沒有 `script/`），從那裡執行才正確。本輪已改用該副本完成稽核。
2. **稽核結果**：user-wide `settings.json` 53 條 allow；`list-stale -Since 20` 為「No stale rules」；`update-watermark` → `{"count":53,"date":"2026-10-07"}`；`pending-audit.json` 已清（hook 報的 2663 delta 來自 user-wide＋專案層級聯集，口徑見 item 69，下個 session 若聯集數仍超過門檻會再次產生旗標）。
3. **未處理的 `[NO RULE]` 高頻 pattern（execution-log 到 2026-09-30，共 19779 筆）**：
   - `powershell.exe -NoProfile -Command '& "C:\Users\Sy…`（177x）
   - `backend="$USERPROFILE/.claude/skills/synology-git-backend/...ps1"` 開頭的多行（177x）
   - `powershell -NoProfile -Command "& 'C:\Users\Synolo…`（174x）
   - `cd "C:\Users\Synology\.claude\claude-skills" && git …`（150x）
   - `export MSYS_NO_PATHCONV=1 MSYS2_ARG_CONV_EXCL='*' …`（148x）
   - 另有 `Bash(which *)`、`Bash(date *)` 等 wildcard 合併建議。

## 為什麼 agent 不能直接處理

- 第 1 點是腳本與部署結構的缺陷，修法會改 permission-lifecycle SKILL／腳本（治理資產，要走 `/asset-set` + `/execute-division`，且需決定是改腳本的 `DATA_DIR` 解析、還是改 SKILL 指向 hook 目錄的副本，還是把兩份副本合一）。
- 第 3 點的五個 pattern 都是動態參數、多行或帶 `cd`／`export` 前綴的命令形狀；SKILL §C-3 規定這類要走 asset-governance 包成腳本，不可在稽核時隨手加寬鬆的萬用規則（`Bash(export *)`、`Bash(cd … && git *)` 會讓許可範圍過寬）。要不要包、包成什麼，是使用者的設計裁示。
- 另外 execution-log 最後一筆是 2026-09-30，之後的命令沒進分析資料（hook 記錄可能中斷），這也需要人看 hook 設定才能判斷。

## 建議下一步

1. 為 permission-lifecycle 開一條治理修復待辦：讓 `permission-lifecycle-clean.ps1` 不論從 junction 或 hook 目錄執行都解析到 `~/.claude/hooks/permission-lifecycle/` 當資料目錄（或移除重複副本），並補 `tests/self`；修好前 SKILL §C-3 的呼叫路徑改寫成 hook 目錄副本。與 item 69 一併設計。
2. 把 synology-git-backend 呼叫（`backend=… powershell … -Action …`）包進現有 `synology-agent-script` 的固定入口，消掉那兩個 177x／174x pattern；`claude-skills` 的 `git show`／`export MSYS_NO_PATHCONV` 兩個 pattern 同理評估。
3. 查 execution-log 為何停在 2026-09-30（hook 是否仍註冊、`execution-log.jsonl` 寫入權限），確認後再重跑 `analyze`。
