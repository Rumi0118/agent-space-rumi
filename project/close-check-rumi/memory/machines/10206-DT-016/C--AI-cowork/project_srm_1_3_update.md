---
name: project-srm-1-3-update
description: SRM 1.3 upgrade 測試降 flaky（B/C/D/F 類）專案入口 pointer；實質進度一律以遠端 RESUME.md 為準
metadata: 
  node_type: memory
  type: project
  originSessionId: 65bd4b50-8670-41aa-9479-10d64d910057
  modified: 2026-10-02T04:28:44.190Z
---

**專案位置【⚠️ 2026-10-02 待驗證，不要照抄】**：原記錄於 GitLab `claude-skills` repo（host `rumi725p.synology.me:23231`，root/`~/.ssh/id_ed25519`）下 `02-project/repeatable/srm/srm-1.3-update/`。**claude-skills repo 現已退役**（清空至只剩 `.git`/`.gitignore`），使用者改用新四庫架構（`agent-framework`/`agent-knowledge`/`agent-workspace`/`agent-space-rumi`）。比照 synocam bucket 已確認的搬遷模式（見 [[reference-synocam-test-env]]），推測新路徑**可能**是 `/home/jenkins/agent-workspace/srm/srm-1.3-update/`（拿掉 `02-project/repeatable/` 前綴），但**本專案本身尚未逐一 SSH 核對**，接手前務必先 `ls`/`find` 現查確認，不要假設。

**權威進度文件**：`runtime/RESUME.md`——每輪重跑的結果、根因、修法、待辦都記在這裡，本檔不重複內容。接手/續做前一律先讀那份，不要用這則 pointer 或對話記憶假設現況。

**其他關鍵檔案**（同 program 內）：
- `runtime/mitigation-analysis.md` — flaky 分類 A–F 與 CP 值排序。
- `runtime/evidence/` — 各機種逐輪失敗 ledger。

**Why**：這是一個持續迭代中、進度變化快的技術專案（跑一輪 CI 要 1.5–2.6 小時，根因常常一輪一輪推翻/修正），細節放 MEMORY 會很快過期又跟專案內容重複；因此固定「MEMORY 只留 pointer，實質內容一律進專案」（呼應 [[feedback-project-env-rules-go-to-project-content]]）。

**硬規定（跨輪次持續有效，不因對話重啟而失效）**：
- `SNQ-Auto-1515p.synology.me`（CI agent node）可直接改 code 驗證，**絕對不 `git commit`/`git push`**；commit/push 一律經 `rumi725p.synology.me`。
- Mesh RE 配對狀態管理規則（何時要先清 CAP 配對、何時要物理 Reset RE）——完整規則見 RESUME.md「硬規定：mesh RE 配對狀態管理」一節，不在此複製，避免兩處 drift。

**How to apply**：使用者提到「SRM 1.3」「降 flaky」「B/C/D/F」「pppoe 測試」「mesh RE 配對」等關鍵字時，先讀 RESUME.md 再回應；不要單靠這則 pointer 記憶的摘要下結論。
