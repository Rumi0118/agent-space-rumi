# agent-framework 本地 clone 有未提交的 local-ai-delegate v0.10.0 改動，NAS 端沒有，framework-verify 長期 DIRTY、framework-install 拒絕執行

## 現象

2026-10-31 13:38 執行 `/close-check-rumi` 步驟 3～4：

- 本地 clone `C:\Users\Synology\.claude\agent-framework` 的 `HEAD=2f241024`，與 NAS `/home/jenkins/agent-framework` 及 `origin/master` 一致，沒有落後也沒有領先。
- 但工作區有 6 個已追蹤檔案被修改（`git diff --stat`：+30／−9，忽略行尾差異後數字相同，所以不是換行雜訊）：
  - `skills/local-ai-delegate/README.md`、`SKILL.md`（`version: v0.9.4` → `v0.10.0`）、`USER-PROMPT.md`（+14）
  - `skills/local-ai-delegate/config/defaults.env`（`DELEGATE_MODELS` 由單一 `opencode/big-pickle` 改成 5 個免費 opencode 模型）
  - `skills/local-ai-delegate/script/setup.sh`（smoke 改用 `runner: ollama`，逾時預設 180 → 420）
  - `skills/local-ai-delegate/tests/lib/setup-offline.sh`（新增 2 條斷言）
- 檔案 mtime 為 2026-10-30 10:13，對應 session `session-20261030-111816-local-ai-delegate-setup-free-quota`（使用者因 opencode 免費額度用完要改用本地模型，並裁示「免費多個在前、本地墊底」）。該 session 已結束，改動從未 commit、也不在 NAS 端。
- NAS 端 `git status` 乾淨，所以這批改動只存在這台電腦的本地 clone。
- `sync-status.ps1` 回 `DIRTY`，`/framework-install` 依規則拒絕執行；`clean-runtime.ps1` 回 `CLEANED: 0`（沒有可清的執行期檔案，髒的是真改動）。
- 已把完整 diff 備份到 `project/close-check-rumi/evidence/fw-local-ai-delegate-dirty-20261031.patch`，本輪沒有改動或還原 clone。

```reverify
check: git -C C:/Users/Synology/.claude/agent-framework status --porcelain
still-true-if: contains skills/local-ai-delegate
```

## 為什麼 agent 不能直接處理

- 本地 clone 是唯讀鏡像，無法直接 push；強制還原會丟掉使用者裁示後做出的改動。
- `local-ai-delegate` 是治理資產（SKILL.md／README.md），依既有規則必須走 `/asset-set` + `/execute-division`，不能由收尾流程直接 commit。
- 改動是否完整、是否已通過 `tests/self`，本 session 無法判定。

## 建議下一步

1. 用 `/asset-set` + `/execute-division`，把 `evidence/fw-local-ai-delegate-dirty-20261031.patch` 的內容在 NAS 端重做：先讓 `tests/self` 跑過，再 commit／push 到 agent-framework 上游。
2. 發布後在本地 clone 做 `git fetch`，備份後 `git checkout -- skills/local-ai-delegate` 還原（此時上游已含相同內容），再跑 `/framework-install` 讓 verify 回 `OK`。
3. 若決定不要這批改動，才可直接還原本地 clone，並封存本 item。
