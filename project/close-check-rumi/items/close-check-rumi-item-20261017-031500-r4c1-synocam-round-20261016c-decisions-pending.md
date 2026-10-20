# synocam-web-ui-autotest round-20261016c（r4）遺留的 10 項人工裁示事項

## 現象
r4 任務已完成並發布（agent-workspace commit `9a60dbbc`），報告在 `agent-workspace/synocam/synocam-web-ui-autotest/runtime/round-20261016c/REPORT.md` §7，共 10 項需人工判斷事項（0008 code 400 斷言是否足夠、C7 診斷 commit 是否 revert、G6 鎖設計方案 A/B、row 134 空白列、A9/A92 誰改的、row 155 checklist 文字不一致、2535465 是否保留等）。另 REPORT §8 的 publish hash 寫「見最終回覆」，實際為 `9a60dbbc`。
重驗方式：讀取上述 REPORT.md §7，逐項確認是否已有裁示記錄於 `runtime/items/` 或 REPORT 後續更新；`git -C /home/jenkins/agent-workspace log --oneline -3 -- synocam/synocam-web-ui-autotest/runtime/round-20261016c/` 應含 9a60dbbc。

## 為什麼 agent 不能直接處理
全部是價值裁示或規則取捨（放寬/新增鎖程式碼/是否 revert 診斷 commit/checklist 擁有者確認），依鐵則不得自行判斷；且 test repo 禁止 AI commit/push，G6 需新增程式碼並實跑驗證，須使用者授權。

## 建議下一步
使用者讀 REPORT §7 逐項裁示；G6 優先（建議方案 A，見同目錄 G6-DESIGN.md）；其後以 BC500 test_0031 搭配 C7 診斷 log 重跑確認根因。裁示後把結果補進 runtime/items 並更新 REPORT §8 的 hash。

— 2026-10-21 補 reverify block，由本地 AI 轉換（原文未動）

```reverify
manual: command not allowed
```
