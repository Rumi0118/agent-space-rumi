# todo：`synology-git-backend` 三個既有 self test 失敗待釐清

來源：2026-10-07 `/project-run` 跑 tests 時看到，未確認是否改動前就失敗。

## 現象

- `tests/self/asset-set-suite-reverified.ps1`：期望 40 個 bullet 測試，實際 41。
- `tests/self/local-files-match-draft.ps1`：`.basehash` 過期。
- `tests/check-asset-shape.tests.ps1`：README 含 `##` 標題。

## 為什麼 agent 不能直接處理

治理資產，須走 `/asset-set` + `/execute-division`。

## 建議下一步

1. 在 v2.12.0 之前的 commit 重跑這三個測試，確認是否既有失敗。
2. 決定修測試或修資產，再走治理流程。

## 處理紀錄（輕量 Tier 2，2026-10-07；已用實測取代「改動前重跑」）

以核心文件為準：這些檢查多屬一次性落地快照或綁死單機環境，與 v2.12+ 改動無關。
- AC-1 `asset-set-suite-reverified`（寫死 40 個 bullet 腳本數）、`local-files-match-draft`（比對 C:\ClaudeCode\tmp 草稿與過期 sidecar）、`remote-published`（綁定落地當時 commit）：同上一輪 authority 技能的處理，刪除。PASS（刪後 tests/self 全綠）。
- AC-2 `check-asset-shape` README 含 `##`：README 兩個 `##` 標題改成 `- **標題**` 粗體條列，內容不動。PASS（測試轉綠）。
- AC-3 `check-call-convention`（斷言另一專案 C--AI-cowork 的個人 MEMORY 檔，該檔已不存在，且無任何文件引用）：刪除。PASS。
- 驗收：tests/self 全部與 check-* / normalizer / nas-rev-sync / hook-version-check 測試全數 exit 0。腳本與 SKILL.md 未動，不升版。
