---
status: todo
original_date: 2026-11-09
source: /close-check-rumi 2026-11-09 Intent 2（claude-allow-click 二進位檔損毀修復）
---

# 掃描四個 repo 中被 git-sync-upload-ahead v1.7.0 改壞的二進位檔

## 現象

`synology-agent-script` v1.7.1 之前的 `git-sync-upload-ahead` 會對每個 blob 做 UTF-8 解碼、把 CRLF 轉成 LF，並補上結尾換行。用它上傳過的二進位檔（png、exe、zip、tar.gz、xlsx 等）可能已在上游損毀：檔頭被換成 `efbfbd`，檔案也會膨脹。2026-11-09 已確認 claude-allow-click 的 v8 PNG 與 exe 受害（見已封存的 `todo-git-sync-upload-ahead-binary-safe-and-build-png-preflight-20261109`）。其他 repo、其他二進位檔還沒全面掃過。這項檢查是固定動作：在每個 repo 的 HEAD 上，逐一比對每個二進位副檔名 blob 的前幾個位元組與該格式應有的 magic bytes，不需要 LLM 判斷。

```reverify
manual: 檢查 skill/synology-agent-script 或 project 底下是否已有能掃描 agent-framework、agent-knowledge、agent-workspace、agent-space-rumi 四個 repo HEAD 二進位檔 magic bytes 的腳本，並已跑過一次、留下結果。沒有 → 現象成立。
```

## 為什麼 agent 不在收尾直接處理

收尾只負責記下固定動作；寫掃描腳本並對四個 repo 全面執行屬於新的工作項，要走 `/project-run`。另外，修復發現的損毀檔需要找到完好來源，可能還要人工判斷。

## 建議下一步

1. 寫一支唯讀腳本：對四個 repo 執行 `git ls-tree -r HEAD`，挑出二進位副檔名的 blob，再用 `git cat-file blob` 取前 8 個位元組，比對 magic bytes（PNG `89504e47`、PE `4d5a`、zip/xlsx `504b0304`、gzip `1f8b`）；也列出開頭為 `efbfbd` 的檔案。
2. 掃描結果寫進本 item。發現損毀時，逐檔找完好來源（本機副本、NAS tarball、損毀前的 commit），用 v1.7.1 重新上傳。
3. 走 `/project-run`。

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-scan-binary-blobs-corrupted-by-upload-ahead-v170-20261109.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-scan-binary-blobs-corrupted-by-upload-ahead-v170-20261109-split | `delegate/todo-scan-binary-blobs-corrupted-by-upload-ahead-v170-20261109-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-5／review-7）

# 第 1 段：掃描四個 repo HEAD 上被 upload-ahead v1.7.0 改壞的二進位檔，並修復找得到完好來源的檔案

- 目標：掃描四個 repo HEAD 上被 upload-ahead v1.7.0 改壞的二進位檔，並修復找得到完好來源的檔案。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：依「建議下一步」1–3：寫唯讀 magic-bytes 掃描腳本放進 skill/synology-agent-script，結果寫回本 item；修復用 v1.7.1 以上的 wrapper 重新上傳。
- 本輪授權：使用者 2026-11-27 AskUserQuestion 回答「全部授權本輪改並發布（建議）」（涵蓋 permissions-organize、sgb-spec-callers-alignment、sgb-stale-artifacts、scan-binary-blobs 四項動到共用 skill／設定的修改與發布）。
- 已裁決：
  （無）

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-scan-binary-blobs-corrupted-by-upload-ahead-v170-20261109-split
- 回收前不要自行製作
