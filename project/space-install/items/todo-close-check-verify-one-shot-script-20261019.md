---
source: close-check-rumi Intent 2
original_date: 2026-10-19
status: todo
---

## 2026-10-19 新增待辦：`/close-check-rumi` 步驟 3／4 的 verify 每次都要臨時組腳本

**現象**：
- `/framework-verify` 與 `/space-verify` 都只描述流程（sync-status → 逐項 `deploy-item.ps1 -Op check` → hook 檢查）。每次執行時 agent 都要重新讀兩份 command 檔，自己組出 sync-status 參數（space-verify 還要帶固定的 `-IgnorePatterns`），再對 manifest 逐 id 迴圈。
- 2026-10-19 這輪是臨時寫了 `C:\ClaudeCode\tmp\close-check\verify.ps1`（約 20 行）才一次跑完。這已經是固定、不需判斷的動作。
- 重驗方式：檢查 `agent-space-rumi/install/script/` 或 framework-lifecycle `script/` 底下，是否已有一支「一次輸出兩邊 sync 狀態＋每項部署狀態＋hook 註冊狀態」的唯讀腳本；沒有就表示現象仍成立。

**為什麼是固定動作（不需 LLM）**：參數固定（ClonePath、ManifestPath、IgnorePatterns 都寫在 command 檔裡），輸出就是逐行狀態。判斷只有「是否全部 OK」，可以用 exit code 表達。

**建議下一步**：
- 新增唯讀腳本，例如 `install/script/verify-all.ps1`。它依序執行 agent-framework 的 verify、agent-space-rumi 的 verify（含固定 `-IgnorePatterns`）和 `ensure-hooks.ps1 -Check`，最後一行輸出 `RESULT: OK` 或 `RESULT: NEEDS_INSTALL <哪一邊>`。
- `/close-check-rumi` 步驟 3、4 改成先跑這支腳本，非 OK 的一邊才接著跑對應的 install。`/framework-verify`、`/space-verify` 本身的定義不動。
- 可以和 [[todo-deployed-copy-orphan-detection-20261019]] 的孤兒掃描合併輸出。

## 2026-10-27 移入紀錄

2026-10-27 `/auto-project-run`（synology-agent-script-maintain 第 13 輪）負責範圍檢查：本 item 修改的範圍屬於 `agent-space-rumi/project/space-install`，依本專案核心文件判定，自 `agent-space-rumi/project/synology-agent-script-maintain/items/` 移入本專案。原文中的相對連結以原專案目錄 `agent-space-rumi/project/synology-agent-script-maintain/` 為基準。
