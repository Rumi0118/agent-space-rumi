# /auto-project-run 步驟 1/2 腳本化（token-saving todo-auto-project-run-step-scripts）只完成一半（2026-10-21 收尾）

## 現象
來源項：agent-workspace `asset-maintain/token-saving/items/todo-auto-project-run-step-scripts.md`。本 session 用 project-run-local 讓本地／免費模型寫出兩支腳本，成品與驗收都在本機，**尚未交付、尚未接進 command、尚未發布**：
- `inventory.py`（步驟 1 盤點，用法 `python3 inventory.py <project-root>`，輸出 `ITEM`／`DANGLING`／`NONSTANDARD`／`SUMMARY` 的 TAB 分隔行）：`opencode/space-bunny-free` 第 3 輪 PASS，prl `verify` 通過；已在 token-saving 實際資料上跑過，DANGLING 與 `check-state-items-consistency.ps1` 一致（均為空）。尚未在 NAS python 3.11 上跑、尚未與 ps1 在 NAS 端比對。
- `archive.py`（步驟 2 封存搬檔，`archive.py <root> <item-path> <date> <note>`）：第一版（含 BROKEN 連結掃描）3 輪 BLOCKED；第二版 1 輪失敗；第三版（全 ASCII 規格、逐字給 regex）`opencode/big-pickle` 第 2 輪 PASS。
- **與他 session 重複**：peer 已發布 `skill/auto-project-run/`，內含 `script/archive_item.py`（`<root> <slug> <basis>`）與測試；其 SKILL.md 寫明「尚未提供盤點腳本與 command 改動」。故 archive.py 大概不該另行交付，需先和 `archive_item.py` 對齊（介面、是否保留 BROKEN 掃描）。
- `commands/auto-project-run.md` 步驟 1、2 仍是原文，未改。NAS 項目 Session Log 未寫；agent-workspace／agent-space-rumi 無任何本項發布。
- 全部成品與 task 目錄已壓縮封存（本機已清空）：`\snoopy.synology.com\homes\rumilu\tmp\ClaudeTmp\prl.zip`，SHA256 `E12F0E5E7A0EB1AFDCBB48201FBDB7410C50372FF08F86E13D642FB27F5DE69A`；內含 `inventory/`（task.md、check.sh、input 假專案、out/inventory.py）、`archive3/`（out/archive.py）、`ref/`（驗 check.sh 用的參考實作，不交付）、各輪 run.log。
- 失敗原因記錄（供 Session Log）：模型把 task.md 裡的中文字元原樣抄進原始碼，導致純 ASCII 檢查失敗；路徑 regex 實作錯（反斜線、`items/todo-<slug>` 比對）；規格過大（含 BROKEN 掃描）連續 3 輪失敗。對策：task.md 全 ASCII、逐字給 regex、拆小規格。重試次數：inventory 3 輪、archive 3 輪 BLOCKED、archive2 1 輪失敗、archive3 第 2 輪 PASS。

## 為什麼 agent 不能直接處理
1. 交付要走 `/asset-set` + `/execute-division`（治理資產不可直接 Edit 後 push），且 peer session 正在改同一個 `skill/auto-project-run/`，該 skill 的歸屬與版本號需先協調。
2. archive.py 與 `archive_item.py` 取捨（保留哪支、是否併入 BROKEN 掃描）屬於需人裁示的設計取捨。
3. project-run-local 規則禁止 Claude 手寫成品代替模型；成品遺失後要重新交付須從 zip 取出走 `prl.sh deliver`（需先解壓回 task 目錄，verify 的雜湊證據才成立）。

## 建議下一步
1. 先確認 peer 對 `skill/auto-project-run` 的作業已結束（`git -C agent-space-rumi log -- skill/auto-project-run`）。
2. 從 zip 解壓 `inventory/` 與 `archive3/`，用 `prl.sh verify` 重驗，再 `prl.sh deliver` 到 `skill/auto-project-run/script/`（inventory.py 必交；archive.py 依 1 的結果決定）。補測試與 SKILL.md 版本（走 `/asset-set` + `/execute-division`）。
3. 在 NAS（python 3.11）跑 `inventory.py` 於 token-saving，與 `check-state-items-consistency.ps1` 比對 DANGLING、列數對 items/ 項目數。
4. 在 agent-space-rumi 源碼改 `commands/auto-project-run.md` 步驟 1、2 呼叫腳本（不改部署副本）。
5. 寫 NAS 項目 Session Log（成品、驗收、上列失敗原因、重試次數、`token-window.py` 量的 Claude 端用量）；發布 agent-workspace 與 agent-space-rumi（synology-git-backend、明確路徑），跑 `/space-verify` 確認 skill 項目 OK。

```reverify
check: nas ls /home/jenkins/agent-space-rumi/skill/auto-project-run/script
still-true-if: not-contains inventory.py
```

## 本地佇列

（2026-10-25 /auto-project-run 加入）

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/close-check-rumi/items/close-check-rumi-item-20261021-170500-7b2e-auto-project-run-step-scripts-unfinished.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| ccr-cls-7b2e | delegate/ccr-cls-7b2e/out/classify.tsv | 待回收 |

## State Tracker

- 2026-10-25：分類 task `ccr-cls-7b2e` 已上本地佇列，回收前不要自行製作。
