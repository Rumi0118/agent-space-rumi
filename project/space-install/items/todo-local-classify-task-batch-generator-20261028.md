---
source: close-check-rumi
original_date: 2026-10-28
status: todo
---

## 2026-10-28 新增待辦（`/close-check-rumi` Intent 2）：批次產生本地 AI 分類 task 並上佇列的固定機械步驟

**現象**：`/auto-project-run` 步驟 4「切」的第 1 步，要對每個待辦 item 上一個本地 AI 分類 task。2026-10-25 close-check-rumi 那一輪，為了 25 個 item 臨時手寫兩支一次性腳本：
- `mkcls.py`：以 token-saving 的 `delegate/ts-cls-*` 為範本，複製 `task.md`（替換 task-id）、`check.sh`、`input/classes.md`，再把 item 原文放進 `input/item.md`，產生 `delegate/ccr-cls-<hex4>/`。
- `addlq.py`：在每個 item 文末追加 `## 本地佇列` 段與 State Tracker。

此外還逐個跑了 `prl.sh lint`，拉回本機後逐個跑 `queue.py add`。全程是固定規則，不需要 LLM 判斷；每個專案、每一輪都要重做一次。各專案也各自重寫過同類腳本：本機 `/tmp` 下有 `wua-p3gen.py`／`wua-p3q.py`／`wua-b2gen.py`／`wua-b2q.py` 等同形腳本。兩支一次性腳本已封存到 `agent-space-rumi/archived/close-check-rumi-apr-20261025-scripts.tar.gz`。

另一個重複出現的固定動作「NAS 專案 tar 回本機跑 consistency」本輪又做了 6 次以上，已有 [[todo-nas-project-consistency-check-wrapper-20261009]]，這裡不重複開項。

**為什麼 agent 不能直接處理**：要新增 local-queue 或 auto-project-run 的腳本，屬於治理資產變更。放在哪個資產（local-queue `queue.py` 新增子命令，或 auto-project-run `script/`），以及範本來源（目前是借用 token-saving 某一個 ts-cls 目錄，沒有正式範本）都需要定案。依 auto-project-run SKILL「Provenance」，腳本的函式要經 `/local-item` 由本地模型產生，不能由 Claude 手寫。

**建議下一步**：
1. 定一份正式的分類 task 範本（task.md、check.sh、classes.md），放在負責的資產裡。
2. 做一個入口，輸入是專案路徑與 task-id 前綴，行為是對每個待辦 item 產生 task 目錄、跑 `prl.sh lint`、`queue.py add`，再追加本地佇列段；已在佇列上的就跳過，重跑不會重複。
3. 驗收：用一個暫存專案（3 個 item）跑兩次，第一次 3 個 `LQ ADD OK`、第二次 0 個；item 的本地佇列段只出現一次；consistency 沒有新增 ORPHANED。

- 2026-10-28 再現（/auto-project-run synocam-web-ui-autotest 第 11 輪）：又手寫 `mk_cls_r11.py`（依 `delegate/wua-cls-ccr-004000` 範本建 3 個 task 目錄，輸入為行號格式 `input/lines.txt`）與 `sec_r11.py`（追加 `## 本地佇列` 段）。範本有兩種輸入格式（`input/item.md` 原文片段版、`input/lines.txt` 行號版），入口需支援或定案擇一。另：`queue.py add` 在 Git Bash + `MSYS_NO_PATHCONV=1` 下須傳 `C:/...` 形式路徑。

## 2026-10-28 /auto-project-run 負責範圍檢查：移出

- 原專案：`agent-space-rumi/project/synology-agent-script-maintain`
- 判定不在範圍的依據：本項要新增 auto-project-run（或 local-queue）的批次產生入口；`synology-agent-script-maintain/TARGET.md`「三個問題、三個 asset」只涵蓋 `synology-git-backend`／`synology-agent-script`／`permission-lifecycle`。
- 使用者裁示（2026-10-28，原文）：「local-queue 到 /home/jenkins/agent-workspace/asset-maintain/token-saving / auto-project-run 到 /home/jenkins/agent-space-rumi/project/space-install」
- 移往：`agent-space-rumi/project/space-install/items/`（檔名不變）；同源的 local-queue 部分（close-check-rumi c18a 每輪手寫 helper）移往 agent-workspace `asset-maintain/token-saving`。
- 2026-10-28 再現（/auto-project-run synology-agent-script-maintain）：本輪又手寫一次性 `apply.py`（封存／合併附註；因 archive_item.py 不認本專案「日期｜摘要｜檔案」已完成表頭，改組它的函式）與 Split task 產生腳本。
