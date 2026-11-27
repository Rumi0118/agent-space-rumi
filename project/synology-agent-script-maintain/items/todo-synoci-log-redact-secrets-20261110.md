# SynoCI log 放上 agent-workspace 前遮蔽帳密，每次都手打 sed＋python 反查

- 建立：2026-11-10（/close-check-rumi Intent 2：不需要 LLM 介入的固定動作）
- 類型：固定動作待腳本化
- Priority：中

## 現象

2026-11-10 把 synocam-web-ui-autotest 第 65 列（svs test_0011）的 SynoCI log 存到 `agent-workspace/synocam/synocam-web-ui-autotest/runtime/r65-20261109/` 時，發現原始 log 有明碼帳密：

- key=value 形式：`PassWord': '…'` 24 處、`password': '…'` 15 處、`password: …` 4 處、`password_wrong_ori_pwd: …` 4 處、`pwd=…` 3 處（全量 CI log）。
- 用 sed 遮掉上述欄位後，再從 `lab-info/synocam-release-test/synocam_conf.py` 取出實際密碼值去反查，全量 CI log 仍有 11 處明碼值不是 key=value 形式，要逐值替換才歸零。

當下在 NAS 手打的固定步驟：

1. `sed -i -E "s/((passw[a-z_]*|pwd)['\"]?\s*[:=]\s*['\"]?)[^'\", }]+/\1***/Ig" *.log`
2. python 從 conf 用 regex 取 `passw*|pwd` 的字串值，對每個 log 做 bytes replace 成 `***`
3. 對每個檔重新計次，必須 0；另 grep `Bearer |token=|sid=` 必須 0
4. 全程只印次數，不印值

整串只有「log 路徑、conf 路徑」會變，沒有 LLM 判斷；以後每次把 SynoCI log 存進線上 repo 都要做。

## 為什麼 agent 不能直接處理

做成腳本、放哪個 asset、要不要掛在上傳流程（例如 backend write 前的守門）要使用者裁示；本項只記錄這個固定動作存在。

## 建議下一步

做成腳本（例如 `redact-ci-log`）：輸入一或多個 log 與 conf 路徑，遮蔽 key=value 欄位與 conf 中的實際密碼值，就地改寫，輸出每檔殘留次數（只印次數），殘留非 0 時 exit 非 0。是否動手、放在哪裡由使用者另行裁示。

```reverify
manual: 確認是否已有可用的 SynoCI log 帳密遮蔽腳本
```

## 本地佇列

執行 `/project-run` 前先跑 `/local-item /home/jenkins/agent-space-rumi/project/synology-agent-script-maintain/items/todo-synoci-log-redact-secrets-20261110.md --handoff`。

| task id | 產出路徑 | 狀態 |
|---|---|---|
| todo-synoci-log-redact-secrets-20261110-split | `delegate/todo-synoci-log-redact-secrets-20261110-split/out/` | 待回收 |

## 執行指示

（2026-11-27，/auto-project-run review-7）

# 第 1 段：SynoCI log 上傳前遮蔽帳密有固定 action

- 目標：SynoCI log 上傳前遮蔽帳密有固定 action。
- 核心運作文件：本專案 `TARGET.md`、`Synology-git-backend-SPEC.md`、`USER-PROMPT.md`、`STATE.md`「## 範疇」，以及 `agent-space-rumi/skill/synology-git-backend`、`skill/synology-agent-script` 的 README／SKILL；本 item 舊描述與它們衝突時，以它們為準。
- 附帶規則：改 governed asset 依 `[[asset-set]]`＋`[[execute-division]]`，先寫 Contract 再 TDD；改到 synology-git-backend 要同步 SPEC 並跑 /sgb-spec-gate；發布只走 synology-git-backend／synology-agent-script wrapper；結案前 /gate-qa。
- 做法：在 synology-agent-script 新增 action，依 item 列出的帳密樣式遮蔽並回報遮蔽處數，遮蔽後再掃一次確認沒有殘留；補測試並更新 SKILL。
- 本輪授權：使用者 2026-11-27 AskUserQuestion 回答「全部授權本輪改並發布（建議）」。
- 已裁決：
  - 使用者 2026-11-27 AskUserQuestion 回答「全部做，放進 synology-agent-script（建議）」。

## State Tracker

- 本地佇列：已回收 0、待回收 1、BLOCKED 0、取消 0；下一步：等佇列回收 todo-synoci-log-redact-secrets-20261110-split
- 回收前不要自行製作
