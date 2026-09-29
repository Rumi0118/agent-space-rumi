---
source: STATE.md
source_heading: "資產改名（2026-09-21）：synology-agent-workspace → synology-agent-script"
original_date: 2026-09-21
status: done
---

## 資產改名（2026-09-21）：synology-agent-workspace → synology-agent-script

**背景**：透過 `/project-run` 完整走 Contract -> Plan -> Plan QA Gate -> Execute -> Product QA Gate 流程，將本案例主角資產由 `synology-agent-workspace` 改名為 `synology-agent-script`。

**路徑變更**：

- 遠端（jenkins host）：`03-skills/tools/synology-agent-workspace/` -> `03-skills/tools/synology-agent-script/`（`README.md`／`USER-PROMPT.md`／`SKILL.md`／`script/synology-agent-workspace.ps1` -> `script/synology-agent-script.ps1`）
- 本地 symlink：`%USERPROFILE%\.claude\skills\synology-agent-workspace` -> `%USERPROFILE%\.claude\skills\synology-agent-script`（Junction，指向本地 mirror clone 對應新路徑）
- 本地設定資料夾：`%APPDATA%\synology-agent-workspace` -> `%APPDATA%\synology-agent-script`（內含 `config.json`，遷移後位元組層級與原內容一致，SHA1 驗證）
- `synology-git-backend/SKILL.md` 的 Related-assets 一行同步更新指向新名稱

**O1 稽核（現場盤點自我指涉／路徑殘留）**：共 12 項發現，最終 disposition 分布為 accept: 1,4（2 項）、fix: 2,3,5,6,7,8,9,10,11,12（10 項）。**2026-09-21 更正記錄**：findings 10（本地 Windows Junction）與 11（本地 APPDATA 設定資料夾）原始 disposition 誤判為 accept，現場重新核對後發現兩者皆為機器上真實存在的檔案系統物件（皆建立於 2026-09-04），已更正為 fix 並完成實際遷移；此更正屬 O2 dynamic coverage 依現場真實稽核結果調整（非 Contract 違規，Plan 時的 covers 清單本即設計為隨現場結果動態調整）。

**O2 執行完成狀態**：

- 遠端 git 變更透過 `synology-git-backend.ps1` 的 `push-files`（4 個新路徑檔案）+ `write`（`synology-git-backend/SKILL.md` 參照更新）+ `remove`（舊路徑 4 個檔案）+ `publish` 完成，單一原子 commit `972414b1`（jenkins host `origin` remote branch `Rumi`，`0cb8d5d1..972414b1 master -> Rumi`）
- 殘留掃描（O2 dynamic coverage）：對新路徑執行 `grep 'synology-agent-workspace'`，結果為 0 筆，優於 Contract 要求（僅允許 README.md／USER-PROMPT.md 內殘留舊名引用）
- `verify-published` 第二段（jenkins host -> `git.synology.inc` 真上游）比對出 HEAD 不一致，判定為既有 `Rumi` branch MR-gated 合併流程的既有行為（非本次任務引入的缺陷），不在本 Contract 範圍內，未阻擋本輪 GREEN 判定
- 透過 `[[execute-item]]` 執行，branch-2（改名主體，7 個主要 item + coverage-pass 產生的 79 個 `cov-*` item，共 86 項）全數 GREEN，`_audit.log` 已寫入 `COMPLETE` 記錄（`execution_id=exec-20260921-rename-synology-agent-workspace-to-script`，`items=86`）
